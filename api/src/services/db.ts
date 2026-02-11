import { Env } from '../types/env';

export interface DbConnection {
  execute(sql: string, params?: unknown[]): Promise<DbResult>;
}

export interface DbResult {
  rows: Record<string, unknown>[];
  insertId?: string;
  affectedRows?: number;
}

// Simple query executor using fetch to MySQL-compatible HTTP proxy
// In production, use Hyperdrive binding or mysql2-compatible adapter
export function createDb(env: Env): DbConnection {
  const connectionString = env.DATABASE_URL;

  return {
    async execute(sql: string, params: unknown[] = []): Promise<DbResult> {
      // For Cloudflare Workers with Hyperdrive, use the TCP connection
      // This is a placeholder that will be replaced with actual mysql2 connection
      // when deployed with Hyperdrive

      // In development, you can use a REST-based MySQL proxy
      // or connect directly via the database URL
      const response = await fetch(`${connectionString}/query`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ sql, params }),
      });

      if (!response.ok) {
        const error = await response.text();
        throw new Error(`Database error: ${error}`);
      }

      return response.json();
    },
  };
}
