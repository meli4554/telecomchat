import { Hono } from 'hono';
import { Env, AuthContext } from '../types/env';
import { authMiddleware } from '../middleware/auth';
import { R2Service } from '../services/r2';

const upload = new Hono<{ Bindings: Env; Variables: { auth: AuthContext } }>();

upload.use('*', authMiddleware);

// Get presigned upload URL
upload.post('/presign', async (c) => {
  const { userId } = c.get('auth');
  const body = await c.req.json();
  const { content_type, folder } = body;

  if (!content_type) {
    return c.json({ message: 'content_type é obrigatório.' }, 400);
  }

  const allowedTypes = [
    'image/jpeg', 'image/png', 'image/webp',
    'video/mp4', 'video/quicktime',
  ];

  if (!allowedTypes.includes(content_type)) {
    return c.json({ message: 'Tipo de arquivo não suportado.' }, 400);
  }

  const r2 = new R2Service(c.env.MEDIA_BUCKET);
  const { key, uploadUrl } = await r2.generatePresignedUpload(
    userId,
    content_type,
    folder || 'uploads',
  );

  return c.json({
    key,
    upload_url: uploadUrl,
    public_url: r2.getPublicUrl(key),
  });
});

// Direct upload to R2 via Worker
upload.put('/:key{.+}', async (c) => {
  const key = c.req.param('key');
  const contentType = c.req.header('Content-Type') || 'application/octet-stream';
  const body = c.req.raw.body;

  if (!body) {
    return c.json({ message: 'Body é obrigatório.' }, 400);
  }

  const r2 = new R2Service(c.env.MEDIA_BUCKET);
  await r2.put(key, body, contentType);

  return c.json({
    key,
    public_url: r2.getPublicUrl(key),
  });
});

export default upload;
