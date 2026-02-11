export interface Env {
  // Hyperdrive
  DB: Hyperdrive;

  // R2
  MEDIA_BUCKET: R2Bucket;

  // Secrets
  JWT_SECRET: string;
  ABLY_API_KEY: string;
  DATABASE_URL: string;

  // Vars
  ENVIRONMENT: string;
}

export interface JwtPayload {
  sub: string; // user id
  email: string;
  is_premium: boolean;
  iat: number;
  exp: number;
}

export interface AuthContext {
  userId: string;
  email: string;
  isPremium: boolean;
}
