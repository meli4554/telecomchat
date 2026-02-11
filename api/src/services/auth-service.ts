import { v4 as uuid } from 'uuid';
import { DbConnection } from './db';
import { generateJwt } from '../middleware/auth';
import { User } from '../types/models';

// Simple password hashing using Web Crypto API (PBKDF2)
async function hashPassword(password: string): Promise<string> {
  const encoder = new TextEncoder();
  const salt = crypto.getRandomValues(new Uint8Array(16));
  const keyMaterial = await crypto.subtle.importKey(
    'raw',
    encoder.encode(password),
    'PBKDF2',
    false,
    ['deriveBits'],
  );

  const hash = await crypto.subtle.deriveBits(
    {
      name: 'PBKDF2',
      salt,
      iterations: 100000,
      hash: 'SHA-256',
    },
    keyMaterial,
    256,
  );

  const saltHex = Array.from(salt).map(b => b.toString(16).padStart(2, '0')).join('');
  const hashHex = Array.from(new Uint8Array(hash)).map(b => b.toString(16).padStart(2, '0')).join('');

  return `${saltHex}:${hashHex}`;
}

async function verifyPassword(password: string, stored: string): Promise<boolean> {
  const [saltHex, _hashHex] = stored.split(':');
  const salt = new Uint8Array(saltHex.match(/.{2}/g)!.map(byte => parseInt(byte, 16)));

  const encoder = new TextEncoder();
  const keyMaterial = await crypto.subtle.importKey(
    'raw',
    encoder.encode(password),
    'PBKDF2',
    false,
    ['deriveBits'],
  );

  const hash = await crypto.subtle.deriveBits(
    {
      name: 'PBKDF2',
      salt,
      iterations: 100000,
      hash: 'SHA-256',
    },
    keyMaterial,
    256,
  );

  const hashHex = Array.from(new Uint8Array(hash)).map(b => b.toString(16).padStart(2, '0')).join('');

  return hashHex === _hashHex;
}

export class AuthService {
  constructor(
    private db: DbConnection,
    private jwtSecret: string,
  ) {}

  async register(data: {
    name: string;
    email: string;
    phone: string;
    password: string;
    city: string;
    state: string;
    specialty: string;
    company?: string;
  }) {
    // Check if email already exists
    const existing = await this.db.execute(
      'SELECT id FROM users WHERE email = ?',
      [data.email],
    );

    if (existing.rows.length > 0) {
      throw new Error('Este e-mail já está cadastrado.');
    }

    const id = uuid();
    const passwordHash = await hashPassword(data.password);

    await this.db.execute(
      `INSERT INTO users (id, email, phone, password_hash, name, city, state, specialty, company)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        id,
        data.email,
        data.phone,
        passwordHash,
        data.name,
        data.city,
        data.state,
        data.specialty,
        data.company || null,
      ],
    );

    const tokens = await this.generateTokens(id, data.email, false);

    return {
      user: {
        id,
        name: data.name,
        email: data.email,
        city: data.city,
        state: data.state,
        specialty: data.specialty,
        is_premium: false,
        total_points: 0,
      },
      ...tokens,
    };
  }

  async login(email: string, password: string) {
    const result = await this.db.execute(
      'SELECT * FROM users WHERE email = ?',
      [email],
    );

    if (result.rows.length === 0) {
      throw new Error('E-mail ou senha incorretos.');
    }

    const user = result.rows[0] as unknown as User;
    const valid = await verifyPassword(password, user.password_hash);

    if (!valid) {
      throw new Error('E-mail ou senha incorretos.');
    }

    const tokens = await this.generateTokens(
      user.id,
      user.email,
      user.is_premium,
    );

    return {
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        avatar_key: user.avatar_key,
        city: user.city,
        state: user.state,
        specialty: user.specialty,
        company: user.company,
        bio: user.bio,
        is_premium: user.is_premium,
        total_points: user.total_points,
      },
      ...tokens,
    };
  }

  async refreshToken(refreshToken: string) {
    // In a production app, you'd store refresh tokens in the DB
    // For now, we use the JWT itself as a refresh token with longer expiry
    const { verifyJwt } = await import('../middleware/auth');
    const payload = await verifyJwt(refreshToken, this.jwtSecret);

    const result = await this.db.execute(
      'SELECT id, email, is_premium FROM users WHERE id = ?',
      [payload.sub],
    );

    if (result.rows.length === 0) {
      throw new Error('Usuário não encontrado.');
    }

    const user = result.rows[0] as { id: string; email: string; is_premium: boolean };
    return this.generateTokens(user.id, user.email, user.is_premium);
  }

  private async generateTokens(userId: string, email: string, isPremium: boolean) {
    const accessToken = await generateJwt(
      { sub: userId, email, is_premium: isPremium },
      this.jwtSecret,
      3600, // 1 hour
    );

    const refreshToken = await generateJwt(
      { sub: userId, email, is_premium: isPremium },
      this.jwtSecret,
      604800, // 7 days
    );

    return { access_token: accessToken, refresh_token: refreshToken };
  }
}
