import { Hono } from 'hono';
import { Env, AuthContext } from '../types/env';
import { authMiddleware } from '../middleware/auth';
import { createDb } from '../services/db';

const subscription = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

subscription.use('*', authMiddleware);

// Verify subscription (called by client after RevenueCat purchase)
subscription.post('/verify', async (c) => {
  const { userId } = c.get('auth');
  const body = await c.req.json();
  const { platform, transaction_id, period_start, period_end } = body;

  const db = createDb(c.env);

  // Upsert subscription
  await db.execute(
    `INSERT INTO subscriptions (id, user_id, platform, store_transaction_id, status, period_start, period_end)
     VALUES (UUID(), ?, ?, ?, 'active', ?, ?)
     ON DUPLICATE KEY UPDATE
       platform = VALUES(platform),
       store_transaction_id = VALUES(store_transaction_id),
       status = 'active',
       period_start = VALUES(period_start),
       period_end = VALUES(period_end),
       updated_at = NOW()`,
    [userId, platform, transaction_id, period_start, period_end],
  );

  // Update user premium status
  await db.execute(
    'UPDATE users SET is_premium = TRUE WHERE id = ?',
    [userId],
  );

  return c.json({ message: 'Assinatura ativada!', is_premium: true });
});

// Get subscription status
subscription.get('/status', async (c) => {
  const { userId } = c.get('auth');
  const db = createDb(c.env);

  const result = await db.execute(
    `SELECT * FROM subscriptions WHERE user_id = ? ORDER BY updated_at DESC LIMIT 1`,
    [userId],
  );

  if (result.rows.length === 0) {
    return c.json({ is_premium: false, subscription: null });
  }

  const sub = result.rows[0] as { status: string; period_end: string };
  const isActive = sub.status === 'active' && new Date(sub.period_end) > new Date();

  return c.json({
    is_premium: isActive,
    subscription: result.rows[0],
  });
});

export default subscription;
