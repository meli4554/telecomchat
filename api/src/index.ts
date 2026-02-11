import { Hono } from 'hono';
import { Env, AuthContext } from './types/env';
import { corsMiddleware } from './middleware/cors';
import { rateLimit } from './middleware/rate-limit';

// Routes
import auth from './routes/auth';
import users from './routes/users';
import posts from './routes/posts';
import ranking from './routes/ranking';
import chat from './routes/chat';
import help from './routes/help';
import upload from './routes/upload';
import subscription from './routes/subscription';

const app = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

// Global middleware
app.use('*', corsMiddleware);
app.use('*', rateLimit(120, 60000)); // 120 requests per minute

// Health check
app.get('/', (c) => {
  return c.json({
    name: 'TelecomChat API',
    version: '1.0.0',
    status: 'ok',
    timestamp: new Date().toISOString(),
  });
});

// Mount routes
app.route('/auth', auth);
app.route('/users', users);
app.route('/posts', posts);
app.route('/ranking', ranking);
app.route('/chat', chat);
app.route('/help', help);
app.route('/upload', upload);
app.route('/subscription', subscription);

// 404 handler
app.notFound((c) => {
  return c.json({ message: 'Rota não encontrada.' }, 404);
});

// Global error handler
app.onError((err, c) => {
  console.error('Unhandled error:', err);
  return c.json(
    { message: 'Erro interno do servidor.' },
    500,
  );
});

export default app;
