import { Hono } from 'hono';
import { v4 as uuid } from 'uuid';
import { Env, AuthContext } from '../types/env';
import { authMiddleware } from '../middleware/auth';
import { createDb } from '../services/db';
import { AblyService } from '../services/ably';
import { PointsService } from '../services/points';

const help = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

help.use('*', authMiddleware);

// List help requests
help.get('/', async (c) => {
  const cursor = c.req.query('cursor');
  const category = c.req.query('category');
  const status = c.req.query('status') || 'aberto';
  const limit = Math.min(Number(c.req.query('limit') || 20), 50);
  const db = createDb(c.env);

  let sql = `
    SELECT hr.*, u.name as author_name, u.avatar_key as author_avatar,
           u.is_premium as author_is_premium
    FROM help_requests hr
    JOIN users u ON hr.user_id = u.id
    WHERE hr.status = ?
  `;
  const params: unknown[] = [status];

  if (category) {
    sql += ' AND hr.category = ?';
    params.push(category);
  }

  if (cursor) {
    sql += ' AND hr.created_at < ?';
    params.push(cursor);
  }

  sql += ' ORDER BY hr.urgency DESC, hr.created_at DESC LIMIT ?';
  params.push(limit + 1);

  const result = await db.execute(sql, params);
  const hasMore = result.rows.length > limit;
  const items = hasMore ? result.rows.slice(0, limit) : result.rows;
  const nextCursor = hasMore ? (items[items.length - 1] as { created_at: string }).created_at : null;

  return c.json({ items, next_cursor: nextCursor, has_more: hasMore });
});

// Create help request
help.post('/', async (c) => {
  const { userId, isPremium } = c.get('auth');
  const body = await c.req.json();
  const { title, description, category, urgency, media_keys } = body;

  if (!title || !description || !category) {
    return c.json({ message: 'Título, descrição e categoria são obrigatórios.' }, 400);
  }

  const db = createDb(c.env);

  // Check free user daily limit
  if (!isPremium) {
    const todayCount = await db.execute(
      `SELECT COUNT(*) as count FROM help_requests
       WHERE user_id = ? AND created_at >= CURDATE()`,
      [userId],
    );
    const count = Number((todayCount.rows[0] as { count: number }).count);
    if (count >= 1) {
      return c.json({
        message: 'Limite de 1 pedido de ajuda por dia atingido. Seja Premium para ilimitado!',
      }, 429);
    }
  }

  const id = uuid();
  await db.execute(
    `INSERT INTO help_requests (id, user_id, title, description, category, urgency, media_keys)
     VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [id, userId, title, description, category, urgency || 'media', media_keys ? JSON.stringify(media_keys) : null],
  );

  // Publish to Ably
  try {
    const ably = new AblyService(c.env.ABLY_API_KEY);
    await ably.publish('telecomchat:help', 'new_request', { id, title, urgency });
  } catch {
    // Non-critical
  }

  return c.json({ id, message: 'Pedido de ajuda criado.' }, 201);
});

// Get help request detail
help.get('/:id', async (c) => {
  const requestId = c.req.param('id');
  const db = createDb(c.env);

  const result = await db.execute(
    `SELECT hr.*, u.name as author_name, u.avatar_key as author_avatar,
            u.is_premium as author_is_premium
     FROM help_requests hr
     JOIN users u ON hr.user_id = u.id
     WHERE hr.id = ?`,
    [requestId],
  );

  if (result.rows.length === 0) {
    return c.json({ message: 'Pedido não encontrado.' }, 404);
  }

  return c.json(result.rows[0]);
});

// Get responses for a help request
help.get('/:id/responses', async (c) => {
  const requestId = c.req.param('id');
  const db = createDb(c.env);

  const result = await db.execute(
    `SELECT hr.*, u.name as author_name, u.avatar_key as author_avatar,
            u.is_premium as author_is_premium
     FROM help_responses hr
     JOIN users u ON hr.user_id = u.id
     WHERE hr.help_request_id = ?
     ORDER BY hr.is_accepted DESC, hr.created_at ASC`,
    [requestId],
  );

  return c.json({ responses: result.rows });
});

// Add response to help request
help.post('/:id/responses', async (c) => {
  const requestId = c.req.param('id');
  const { userId } = c.get('auth');
  const body = await c.req.json();
  const { text_content } = body;

  if (!text_content || text_content.trim().length === 0) {
    return c.json({ message: 'Resposta não pode ser vazia.' }, 400);
  }

  const db = createDb(c.env);
  const id = uuid();

  await db.execute(
    'INSERT INTO help_responses (id, help_request_id, user_id, text_content) VALUES (?, ?, ?, ?)',
    [id, requestId, userId, text_content.trim()],
  );

  await db.execute(
    'UPDATE help_requests SET response_count = response_count + 1, status = ? WHERE id = ?',
    ['em_andamento', requestId],
  );

  // Award points
  const pointsService = new PointsService(db);
  await pointsService.awardPoints(userId, 'help_response', id);

  return c.json({ id, message: 'Resposta adicionada.' }, 201);
});

export default help;
