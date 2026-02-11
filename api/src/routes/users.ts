import { Hono } from 'hono';
import { Env, AuthContext } from '../types/env';
import { authMiddleware } from '../middleware/auth';
import { createDb } from '../services/db';

const users = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

users.use('*', authMiddleware);

users.get('/me', async (c) => {
  const { userId } = c.get('auth');
  const db = createDb(c.env);

  const result = await db.execute(
    `SELECT id, email, phone, name, avatar_key, company, city, state,
            specialty, bio, is_premium, total_points, created_at
     FROM users WHERE id = ?`,
    [userId],
  );

  if (result.rows.length === 0) {
    return c.json({ message: 'Usuário não encontrado.' }, 404);
  }

  return c.json(result.rows[0]);
});

users.put('/me', async (c) => {
  const { userId } = c.get('auth');
  const body = await c.req.json();
  const db = createDb(c.env);

  const allowedFields = ['name', 'phone', 'company', 'city', 'state', 'specialty', 'bio', 'avatar_key'];
  const updates: string[] = [];
  const values: unknown[] = [];

  for (const field of allowedFields) {
    if (body[field] !== undefined) {
      updates.push(`${field} = ?`);
      values.push(body[field]);
    }
  }

  if (updates.length === 0) {
    return c.json({ message: 'Nenhum campo para atualizar.' }, 400);
  }

  values.push(userId);
  await db.execute(
    `UPDATE users SET ${updates.join(', ')} WHERE id = ?`,
    values,
  );

  return c.json({ message: 'Perfil atualizado.' });
});

users.get('/:id', async (c) => {
  const id = c.req.param('id');
  const db = createDb(c.env);

  const result = await db.execute(
    `SELECT id, name, avatar_key, company, city, state,
            specialty, bio, is_premium, total_points, created_at
     FROM users WHERE id = ?`,
    [id],
  );

  if (result.rows.length === 0) {
    return c.json({ message: 'Usuário não encontrado.' }, 404);
  }

  return c.json(result.rows[0]);
});

export default users;
