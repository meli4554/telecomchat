import { Hono } from 'hono';
import { v4 as uuid } from 'uuid';
import { Env, AuthContext } from '../types/env';
import { authMiddleware } from '../middleware/auth';
import { createDb } from '../services/db';
import { AblyService } from '../services/ably';
import { PointsService } from '../services/points';

const posts = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

posts.use('*', authMiddleware);

// Get feed (cursor pagination)
posts.get('/', async (c) => {
  const cursor = c.req.query('cursor');
  const limit = Math.min(Number(c.req.query('limit') || 20), 50);
  const db = createDb(c.env);
  const { userId } = c.get('auth');

  let sql = `
    SELECT p.*, u.name as author_name, u.avatar_key as author_avatar,
           u.is_premium as author_is_premium,
           EXISTS(SELECT 1 FROM likes WHERE post_id = p.id AND user_id = ?) as is_liked
    FROM posts p
    JOIN users u ON p.user_id = u.id
  `;
  const params: unknown[] = [userId];

  if (cursor) {
    sql += ' WHERE p.created_at < ?';
    params.push(cursor);
  }

  sql += ' ORDER BY p.created_at DESC LIMIT ?';
  params.push(limit + 1);

  const result = await db.execute(sql, params);
  const hasMore = result.rows.length > limit;
  const items = hasMore ? result.rows.slice(0, limit) : result.rows;
  const nextCursor = hasMore ? (items[items.length - 1] as { created_at: string }).created_at : null;

  return c.json({ items, next_cursor: nextCursor, has_more: hasMore });
});

// Create post
posts.post('/', async (c) => {
  const { userId } = c.get('auth');
  const body = await c.req.json();
  const { text_content, media_type, media_keys } = body;

  if (!text_content && (!media_keys || media_keys.length === 0)) {
    return c.json({ message: 'Post precisa ter texto ou mídia.' }, 400);
  }

  const db = createDb(c.env);
  const id = uuid();

  await db.execute(
    `INSERT INTO posts (id, user_id, text_content, media_type, media_keys)
     VALUES (?, ?, ?, ?, ?)`,
    [id, userId, text_content || null, media_type || 'none', media_keys ? JSON.stringify(media_keys) : null],
  );

  // Award points
  const pointsService = new PointsService(db);
  await pointsService.awardPoints(userId, 'post', id);

  // Publish to Ably
  try {
    const ably = new AblyService(c.env.ABLY_API_KEY);
    await ably.publish('telecomchat:feed', 'new_post', { id, user_id: userId });
  } catch {
    // Non-critical, don't fail the request
  }

  return c.json({ id, message: 'Post criado com sucesso.' }, 201);
});

// Get single post
posts.get('/:id', async (c) => {
  const postId = c.req.param('id');
  const { userId } = c.get('auth');
  const db = createDb(c.env);

  const result = await db.execute(
    `SELECT p.*, u.name as author_name, u.avatar_key as author_avatar,
            u.is_premium as author_is_premium,
            EXISTS(SELECT 1 FROM likes WHERE post_id = p.id AND user_id = ?) as is_liked
     FROM posts p
     JOIN users u ON p.user_id = u.id
     WHERE p.id = ?`,
    [userId, postId],
  );

  if (result.rows.length === 0) {
    return c.json({ message: 'Post não encontrado.' }, 404);
  }

  return c.json(result.rows[0]);
});

// Delete post
posts.delete('/:id', async (c) => {
  const postId = c.req.param('id');
  const { userId } = c.get('auth');
  const db = createDb(c.env);

  const result = await db.execute(
    'DELETE FROM posts WHERE id = ? AND user_id = ?',
    [postId, userId],
  );

  if (result.affectedRows === 0) {
    return c.json({ message: 'Post não encontrado ou sem permissão.' }, 404);
  }

  return c.json({ message: 'Post deletado.' });
});

// Like post
posts.post('/:id/like', async (c) => {
  const postId = c.req.param('id');
  const { userId } = c.get('auth');
  const db = createDb(c.env);

  try {
    const id = uuid();
    await db.execute(
      'INSERT INTO likes (id, post_id, user_id) VALUES (?, ?, ?)',
      [id, postId, userId],
    );

    await db.execute(
      'UPDATE posts SET like_count = like_count + 1 WHERE id = ?',
      [postId],
    );

    // Get post author for points
    const post = await db.execute('SELECT user_id FROM posts WHERE id = ?', [postId]);
    if (post.rows.length > 0 && (post.rows[0] as { user_id: string }).user_id !== userId) {
      const pointsService = new PointsService(db);
      await pointsService.awardPoints(
        (post.rows[0] as { user_id: string }).user_id,
        'like_received',
        postId,
      );
    }

    // Publish to Ably
    try {
      const ably = new AblyService(c.env.ABLY_API_KEY);
      await ably.publish(`telecomchat:post:${postId}`, 'like', { user_id: userId });
    } catch {
      // Non-critical
    }

    return c.json({ message: 'Curtido!' });
  } catch {
    return c.json({ message: 'Já curtiu este post.' }, 409);
  }
});

// Unlike post
posts.delete('/:id/like', async (c) => {
  const postId = c.req.param('id');
  const { userId } = c.get('auth');
  const db = createDb(c.env);

  const result = await db.execute(
    'DELETE FROM likes WHERE post_id = ? AND user_id = ?',
    [postId, userId],
  );

  if (result.affectedRows && result.affectedRows > 0) {
    await db.execute(
      'UPDATE posts SET like_count = GREATEST(like_count - 1, 0) WHERE id = ?',
      [postId],
    );
  }

  return c.json({ message: 'Like removido.' });
});

// Get comments
posts.get('/:id/comments', async (c) => {
  const postId = c.req.param('id');
  const cursor = c.req.query('cursor');
  const limit = Math.min(Number(c.req.query('limit') || 20), 50);
  const db = createDb(c.env);

  let sql = `
    SELECT c.*, u.name as author_name, u.avatar_key as author_avatar,
           u.is_premium as author_is_premium
    FROM comments c
    JOIN users u ON c.user_id = u.id
    WHERE c.post_id = ?
  `;
  const params: unknown[] = [postId];

  if (cursor) {
    sql += ' AND c.created_at > ?';
    params.push(cursor);
  }

  sql += ' ORDER BY c.created_at ASC LIMIT ?';
  params.push(limit + 1);

  const result = await db.execute(sql, params);
  const hasMore = result.rows.length > limit;
  const items = hasMore ? result.rows.slice(0, limit) : result.rows;
  const nextCursor = hasMore ? (items[items.length - 1] as { created_at: string }).created_at : null;

  return c.json({ items, next_cursor: nextCursor, has_more: hasMore });
});

// Create comment
posts.post('/:id/comments', async (c) => {
  const postId = c.req.param('id');
  const { userId } = c.get('auth');
  const body = await c.req.json();
  const { text_content } = body;

  if (!text_content || text_content.trim().length === 0) {
    return c.json({ message: 'Comentário não pode ser vazio.' }, 400);
  }

  const db = createDb(c.env);
  const id = uuid();

  await db.execute(
    'INSERT INTO comments (id, post_id, user_id, text_content) VALUES (?, ?, ?, ?)',
    [id, postId, userId, text_content.trim()],
  );

  await db.execute(
    'UPDATE posts SET comment_count = comment_count + 1 WHERE id = ?',
    [postId],
  );

  // Award points
  const pointsService = new PointsService(db);
  await pointsService.awardPoints(userId, 'comment', id);

  // Publish to Ably
  try {
    const ably = new AblyService(c.env.ABLY_API_KEY);
    await ably.publish(`telecomchat:post:${postId}`, 'comment', {
      id,
      user_id: userId,
      text_content,
    });
  } catch {
    // Non-critical
  }

  return c.json({ id, message: 'Comentário adicionado.' }, 201);
});

export default posts;
