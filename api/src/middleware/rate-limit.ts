import { Context, Next } from 'hono';

const rateLimitMap = new Map<string, { count: number; resetAt: number }>();

export function rateLimit(maxRequests: number = 60, windowMs: number = 60000) {
  return async (c: Context, next: Next) => {
    const ip = c.req.header('CF-Connecting-IP') || 'unknown';
    const now = Date.now();

    const entry = rateLimitMap.get(ip);

    if (!entry || now > entry.resetAt) {
      rateLimitMap.set(ip, { count: 1, resetAt: now + windowMs });
      await next();
      return;
    }

    if (entry.count >= maxRequests) {
      return c.json(
        { message: 'Muitas requisições. Tente novamente em breve.' },
        429,
      );
    }

    entry.count++;
    await next();
  };
}
