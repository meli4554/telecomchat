import { v4 as uuid } from 'uuid';

export class R2Service {
  constructor(private bucket: R2Bucket) {}

  async generatePresignedUpload(
    userId: string,
    contentType: string,
    folder: string = 'uploads',
  ): Promise<{ key: string; uploadUrl: string }> {
    const ext = contentType.split('/')[1] || 'bin';
    const key = `${folder}/${userId}/${uuid()}.${ext}`;

    // For R2 with Workers, we use direct put via the binding
    // The client will upload to our Worker endpoint which proxies to R2
    return {
      key,
      uploadUrl: `/upload/${key}`,
    };
  }

  async put(key: string, body: ReadableStream | ArrayBuffer, contentType: string): Promise<void> {
    await this.bucket.put(key, body, {
      httpMetadata: { contentType },
    });
  }

  async get(key: string): Promise<R2ObjectBody | null> {
    return this.bucket.get(key);
  }

  async delete(key: string): Promise<void> {
    await this.bucket.delete(key);
  }

  getPublicUrl(key: string): string {
    // Configure your R2 custom domain or public bucket URL
    return `https://media.telecomchat.com.br/${key}`;
  }
}
