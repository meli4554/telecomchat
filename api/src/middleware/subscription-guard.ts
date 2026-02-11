import { Context, Next } from 'hono';
import { Env, AuthContext } from '../types/env';

export function premiumRequired() {
  return async (
    c: Context<{ Bindings: Env; Variables: { auth: AuthContext } }>,
    next: Next,
  ) => {
    const auth = c.get('auth');

    if (!auth.isPremium) {
      return c.json(
        { message: 'Recurso exclusivo para assinantes Premium.' },
        403,
      );
    }

    await next();
  };
}
