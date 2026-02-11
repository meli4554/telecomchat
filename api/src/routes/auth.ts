import { Hono } from 'hono';
import { Env, AuthContext } from '../types/env';
import { AuthService } from '../services/auth-service';
import { createDb } from '../services/db';

const auth = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

auth.post('/register', async (c) => {
  const body = await c.req.json();
  const { name, email, phone, password, city, state, specialty, company } = body;

  if (!name || !email || !phone || !password || !city || !state || !specialty) {
    return c.json({ message: 'Todos os campos obrigatórios devem ser preenchidos.' }, 400);
  }

  if (password.length < 6) {
    return c.json({ message: 'A senha deve ter pelo menos 6 caracteres.' }, 400);
  }

  try {
    const db = createDb(c.env);
    const authService = new AuthService(db, c.env.JWT_SECRET);
    const result = await authService.register({
      name, email, phone, password, city, state, specialty, company,
    });
    return c.json(result, 201);
  } catch (e: unknown) {
    const message = e instanceof Error ? e.message : 'Erro ao criar conta.';
    return c.json({ message }, 400);
  }
});

auth.post('/login', async (c) => {
  const body = await c.req.json();
  const { email, password } = body;

  if (!email || !password) {
    return c.json({ message: 'E-mail e senha são obrigatórios.' }, 400);
  }

  try {
    const db = createDb(c.env);
    const authService = new AuthService(db, c.env.JWT_SECRET);
    const result = await authService.login(email, password);
    return c.json(result);
  } catch (e: unknown) {
    const message = e instanceof Error ? e.message : 'Erro ao fazer login.';
    return c.json({ message }, 401);
  }
});

auth.post('/refresh', async (c) => {
  const body = await c.req.json();
  const { refresh_token } = body;

  if (!refresh_token) {
    return c.json({ message: 'Refresh token é obrigatório.' }, 400);
  }

  try {
    const db = createDb(c.env);
    const authService = new AuthService(db, c.env.JWT_SECRET);
    const result = await authService.refreshToken(refresh_token);
    return c.json(result);
  } catch (e: unknown) {
    const message = e instanceof Error ? e.message : 'Token inválido.';
    return c.json({ message }, 401);
  }
});

export default auth;
