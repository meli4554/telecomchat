import { Hono } from 'hono';
import { Env, AuthContext } from '../types/env';
import { authMiddleware } from '../middleware/auth';
import { createDb } from '../services/db';

const ranking = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

ranking.use('*', authMiddleware);

// Get ranking
ranking.get('/', async (c) => {
  const period = c.req.query('period') || 'all'; // weekly, monthly, all
  const limit = Math.min(Number(c.req.query('limit') || 50), 100);
  const { isPremium } = c.get('auth');
  const db = createDb(c.env);

  let dateFilter = '';
  if (period === 'weekly') {
    dateFilter = 'AND pe.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)';
  } else if (period === 'monthly') {
    dateFilter = 'AND pe.created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)';
  }

  // Free users see top 10 only
  const effectiveLimit = isPremium ? limit : 10;

  const sql = period === 'all'
    ? `SELECT u.id, u.name, u.avatar_key, u.city, u.state, u.specialty,
              u.is_premium, u.total_points as points
       FROM users u
       ORDER BY u.total_points DESC
       LIMIT ?`
    : `SELECT u.id, u.name, u.avatar_key, u.city, u.state, u.specialty,
              u.is_premium, COALESCE(SUM(pe.points), 0) as points
       FROM users u
       LEFT JOIN point_events pe ON u.id = pe.user_id ${dateFilter}
       GROUP BY u.id
       ORDER BY points DESC
       LIMIT ?`;

  const result = await db.execute(sql, [effectiveLimit]);

  return c.json({
    period,
    items: result.rows.map((row, index) => ({
      ...row,
      rank: index + 1,
    })),
  });
});

// Get my ranking
ranking.get('/me', async (c) => {
  const { userId } = c.get('auth');
  const period = c.req.query('period') || 'all';
  const db = createDb(c.env);

  let sql: string;
  if (period === 'all') {
    sql = `
      SELECT rank_position FROM (
        SELECT id, RANK() OVER (ORDER BY total_points DESC) as rank_position
        FROM users
      ) ranked WHERE id = ?
    `;
  } else {
    const dateFilter = period === 'weekly'
      ? 'AND pe.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)'
      : 'AND pe.created_at >= DATE_SUB(NOW(), INTERVAL 30 DAY)';

    sql = `
      SELECT rank_position FROM (
        SELECT u.id, RANK() OVER (ORDER BY COALESCE(SUM(pe.points), 0) DESC) as rank_position
        FROM users u
        LEFT JOIN point_events pe ON u.id = pe.user_id ${dateFilter}
        GROUP BY u.id
      ) ranked WHERE id = ?
    `;
  }

  const result = await db.execute(sql, [userId]);
  const userResult = await db.execute(
    'SELECT total_points FROM users WHERE id = ?',
    [userId],
  );

  return c.json({
    rank: result.rows.length > 0 ? (result.rows[0] as { rank_position: number }).rank_position : null,
    total_points: userResult.rows.length > 0 ? (userResult.rows[0] as { total_points: number }).total_points : 0,
    period,
  });
});

export default ranking;
