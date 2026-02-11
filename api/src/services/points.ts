import { v4 as uuid } from 'uuid';
import { DbConnection } from './db';
import { POINTS } from '../types/models';

export class PointsService {
  constructor(private db: DbConnection) {}

  async awardPoints(
    userId: string,
    eventType: keyof typeof POINTS,
    referenceId?: string,
  ): Promise<number> {
    const points = POINTS[eventType];
    const id = uuid();

    await this.db.execute(
      `INSERT INTO point_events (id, user_id, event_type, points, reference_id)
       VALUES (?, ?, ?, ?, ?)`,
      [id, userId, eventType, points, referenceId || null],
    );

    await this.db.execute(
      'UPDATE users SET total_points = total_points + ? WHERE id = ?',
      [points, userId],
    );

    return points;
  }

  async getUserPoints(userId: string): Promise<{
    total: number;
    breakdown: Record<string, number>;
  }> {
    const result = await this.db.execute(
      `SELECT event_type, SUM(points) as total
       FROM point_events
       WHERE user_id = ?
       GROUP BY event_type`,
      [userId],
    );

    const breakdown: Record<string, number> = {};
    let total = 0;

    for (const row of result.rows) {
      const type = row.event_type as string;
      const pts = Number(row.total);
      breakdown[type] = pts;
      total += pts;
    }

    return { total, breakdown };
  }
}
