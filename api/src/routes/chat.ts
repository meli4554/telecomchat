import { Hono } from 'hono';
import { v4 as uuid } from 'uuid';
import { Env, AuthContext } from '../types/env';
import { authMiddleware } from '../middleware/auth';
import { createDb } from '../services/db';
import { AblyService } from '../services/ably';

const chat = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

chat.use('*', authMiddleware);

// Get available chat rooms (cities with active users)
chat.get('/rooms', async (c) => {
  const db = createDb(c.env);

  const result = await db.execute(`
    SELECT city_normalized as city,
           COUNT(DISTINCT user_id) as member_count,
           MAX(created_at) as last_message_at
    FROM chat_messages
    GROUP BY city_normalized
    ORDER BY last_message_at DESC
    LIMIT 50
  `);

  return c.json({ rooms: result.rows });
});

// Get messages for a city
chat.get('/rooms/:city/messages', async (c) => {
  const city = decodeURIComponent(c.req.param('city'));
  const cursor = c.req.query('cursor');
  const limit = Math.min(Number(c.req.query('limit') || 50), 100);
  const db = createDb(c.env);

  let sql = `
    SELECT cm.*, u.name as author_name, u.avatar_key as author_avatar,
           u.is_premium as author_is_premium
    FROM chat_messages cm
    JOIN users u ON cm.user_id = u.id
    WHERE cm.city_normalized = ?
  `;
  const params: unknown[] = [city.toLowerCase()];

  if (cursor) {
    sql += ' AND cm.created_at < ?';
    params.push(cursor);
  }

  sql += ' ORDER BY cm.created_at DESC LIMIT ?';
  params.push(limit + 1);

  const result = await db.execute(sql, params);
  const hasMore = result.rows.length > limit;
  const items = hasMore ? result.rows.slice(0, limit) : result.rows;
  const nextCursor = hasMore ? (items[items.length - 1] as { created_at: string }).created_at : null;

  return c.json({
    items: items.reverse(), // Oldest first for display
    next_cursor: nextCursor,
    has_more: hasMore,
  });
});

// Send message
chat.post('/rooms/:city/messages', async (c) => {
  const city = decodeURIComponent(c.req.param('city'));
  const { userId, isPremium } = c.get('auth');
  const body = await c.req.json();
  const { text_content, media_key } = body;

  if (!text_content && !media_key) {
    return c.json({ message: 'Mensagem precisa ter texto ou mídia.' }, 400);
  }

  const db = createDb(c.env);

  // Check free user daily limit
  if (!isPremium) {
    const todayCount = await db.execute(
      `SELECT COUNT(*) as count FROM chat_messages
       WHERE user_id = ? AND city_normalized = ?
       AND created_at >= CURDATE()`,
      [userId, city.toLowerCase()],
    );
    const count = Number((todayCount.rows[0] as { count: number }).count);
    if (count >= 10) {
      return c.json({
        message: 'Limite de 10 mensagens diárias atingido. Seja Premium para mensagens ilimitadas!',
      }, 429);
    }
  }

  const id = uuid();
  await db.execute(
    `INSERT INTO chat_messages (id, city_normalized, user_id, text_content, media_key)
     VALUES (?, ?, ?, ?, ?)`,
    [id, city.toLowerCase(), userId, text_content || null, media_key || null],
  );

  // Publish to Ably
  try {
    const ably = new AblyService(c.env.ABLY_API_KEY);
    await ably.publish(`telecomchat:chat:${city.toLowerCase()}`, 'message', {
      id,
      user_id: userId,
      text_content,
    });
  } catch {
    // Non-critical
  }

  return c.json({ id, message: 'Mensagem enviada.' }, 201);
});

// Get Ably token for real-time
chat.post('/ably-token', async (c) => {
  const { userId } = c.get('auth');

  try {
    const ably = new AblyService(c.env.ABLY_API_KEY);
    const tokenRequest = await ably.createTokenRequest(userId);
    return c.json(tokenRequest);
  } catch {
    return c.json({ message: 'Erro ao gerar token de chat.' }, 500);
  }
});

export default chat;
