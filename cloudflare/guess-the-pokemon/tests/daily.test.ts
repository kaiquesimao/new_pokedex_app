import { applyD1Migrations } from 'cloudflare:test';
import { env } from 'cloudflare:workers';
import { beforeAll, beforeEach, describe, expect, it } from 'vitest';

import { CATALOG, chooseDailyChallenge } from '../src/catalog';
import {
  getDailyChallengeStatus,
  previousDateKey,
  submitDailyChallengeAnswer,
  validateDailyDateKey,
} from '../src/daily_service';
import { upsertPublicProfile } from '../src/db';
import worker from '../src/index';
import { createDailyRouter } from '../src/routes/daily';
import { createLeaderboardRouter } from '../src/routes/leaderboards';

const testEnv = env as typeof env & {
  DB: D1Database;
  TEST_MIGRATIONS: Parameters<typeof applyD1Migrations>[1];
  FIREBASE_PROJECT_ID: string;
  CURSOR_ENCRYPTION_KEY: string;
  CORS_ALLOWED_ORIGINS: string;
};

const cursorKey = btoa(String.fromCharCode(...new Uint8Array(32).fill(9)))
  .replaceAll('+', '-').replaceAll('/', '_').replace(/=+$/, '');

const verify = async (token: string) => ({
  iss: 'test',
  aud: 'test',
  sub: token,
  iat: 1,
  exp: Number.MAX_SAFE_INTEGER,
});

let currentTime = new Date('2026-10-10T12:00:00.000Z');
const clock = () => currentTime;

const dailyRouter = createDailyRouter({ verifyToken: verify, clock });
const leaderboardRouter = createLeaderboardRouter({ verifyToken: verify, clock });

beforeAll(async () => {
  testEnv.CURSOR_ENCRYPTION_KEY = cursorKey;
  testEnv.CORS_ALLOWED_ORIGINS = 'https://app.example.test';
  await applyD1Migrations(testEnv.DB, testEnv.TEST_MIGRATIONS);
});

beforeEach(async () => {
  currentTime = new Date('2026-10-10T12:00:00.000Z');
  await testEnv.DB.exec(`
    DELETE FROM rate_limit_buckets;
    DELETE FROM daily_attempts;
    DELETE FROM daily_streaks;
    DELETE FROM active_session_slots;
    DELETE FROM global_records;
    DELETE FROM weekly_records;
    DELETE FROM accepted_results;
    DELETE FROM game_sessions;
    DELETE FROM public_players;
  `);
});

describe('chooseDailyChallenge', () => {
  it('is deterministic for a given dateKey and produces 4 distinct options including the target', () => {
    const first = chooseDailyChallenge('2026-10-10', CATALOG);
    const second = chooseDailyChallenge('2026-10-10', CATALOG);
    expect(first).toEqual(second);
    expect(first.options).toHaveLength(4);
    expect(new Set(first.options.map((o) => o.id)).size).toBe(4);
    expect(first.options.filter((o) => o.isTarget)).toHaveLength(1);
    expect(first.options.find((o) => o.isTarget)?.id).toBe(first.target.id);
  });

  it('produces distinct puzzles across different dates', () => {
    const day1 = chooseDailyChallenge('2026-10-10', CATALOG);
    const day2 = chooseDailyChallenge('2026-10-11', CATALOG);
    const day3 = chooseDailyChallenge('2026-10-12', CATALOG);
    const targets = new Set([day1.target.id, day2.target.id, day3.target.id]);
    expect(targets.size).toBeGreaterThan(1);
  });
});

describe('date validation', () => {
  it('accepts dates within ±1 day of server UTC date and rejects invalid/out-of-range dates', () => {
    const now = new Date('2026-10-10T12:00:00.000Z');
    expect(validateDailyDateKey('2026-10-09', now)).toBe('2026-10-09');
    expect(validateDailyDateKey('2026-10-10', now)).toBe('2026-10-10');
    expect(validateDailyDateKey('2026-10-11', now)).toBe('2026-10-11');
    expect(previousDateKey('2026-10-01')).toBe('2026-09-30');
    expect(() => validateDailyDateKey('2026-10-08', now)).toThrow('Invalid daily challenge date');
    expect(() => validateDailyDateKey('2026-10-12', now)).toThrow('Invalid daily challenge date');
    expect(() => validateDailyDateKey('2026-02-30', now)).toThrow('Invalid daily challenge date');
    expect(() => validateDailyDateKey('not-a-date', now)).toThrow('Invalid daily challenge date');
  });
});

describe('daily challenge API and streak rules', () => {
  it('GET before playing does NOT leak isTarget or the answer', async () => {
    const res = await dailyRouter(new Request('https://test/v1/game/daily?date=2026-10-10'), testEnv);
    expect(res.status).toBe(200);
    const body = await res.json() as {
      dateKey: string;
      puzzle: { silhouetteUrl: string; options: Array<Record<string, unknown>> };
      alreadyPlayed: boolean;
      attempt: unknown;
      streak: { currentStreak: number; bestStreak: number; totalWins: number; lastCompletedDate: string | null };
    };
    expect(body.dateKey).toBe('2026-10-10');
    expect(body.alreadyPlayed).toBe(false);
    expect(body.attempt).toBeNull();
    expect(body.puzzle.options).toHaveLength(4);
    for (const option of body.puzzle.options) {
      expect(option).not.toHaveProperty('isTarget');
    }
    expect(body.streak).toEqual({
      currentStreak: 0,
      bestStreak: 0,
      totalWins: 0,
      lastCompletedDate: null,
    });
  });

  it('allows guest GET through top-level worker and requires auth on POST', async () => {
    const getRes = await worker.fetch(new Request('https://test/v1/game/daily', {
      headers: { origin: 'https://app.example.test' },
    }), testEnv);
    expect(getRes.status).toBe(200);
    expect(getRes.headers.get('access-control-allow-origin')).toBe('https://app.example.test');

    const postRes = await worker.fetch(new Request('https://test/v1/game/daily/answer', {
      method: 'POST',
      headers: {
        origin: 'https://app.example.test',
        'content-type': 'application/json',
      },
      body: JSON.stringify({ dateKey: '2026-10-10', optionId: 1 }),
    }), testEnv);
    expect(postRes.status).toBe(401);
    await expect(postRes.json()).resolves.toMatchObject({ error: { code: 'AUTH_REQUIRED' } });
  });

  it('returns 400 DAILY_INVALID_DATE for invalid, future, or too-old dateKey', async () => {
    for (const badDate of ['2026-02-30', '2026-10-12', '2026-10-08', 'bad']) {
      const getRes = await dailyRouter(new Request(`https://test/v1/game/daily?date=${badDate}`), testEnv);
      expect(getRes.status).toBe(400);
      await expect(getRes.json()).resolves.toMatchObject({ error: { code: 'DAILY_INVALID_DATE' } });

      const postRes = await dailyRouter(new Request('https://test/v1/game/daily/answer', {
        method: 'POST',
        headers: { authorization: 'Bearer user-a', 'content-type': 'application/json' },
        body: JSON.stringify({ dateKey: badDate, optionId: 1 }),
      }), testEnv);
      expect(postRes.status).toBe(400);
      await expect(postRes.json()).resolves.toMatchObject({ error: { code: 'DAILY_INVALID_DATE' } });
    }
  });

  it('increments streak across consecutive days and stays idempotent on duplicate POST', async () => {
    // Day 1 win
    currentTime = new Date('2026-10-10T12:00:00.000Z');
    const day1Target = chooseDailyChallenge('2026-10-10', CATALOG).target;
    const res1 = await dailyRouter(new Request('https://test/v1/game/daily/answer', {
      method: 'POST',
      headers: { authorization: 'Bearer user-a', 'content-type': 'application/json' },
      body: JSON.stringify({ dateKey: '2026-10-10', optionId: day1Target.id }),
    }), testEnv);
    expect(res1.status).toBe(200);
    const body1 = await res1.json() as {
      alreadyPlayed: boolean;
      attempt: { correct: boolean; selectedOptionId: number; correctPokemonId: number; answeredAt: string };
      streak: { currentStreak: number; bestStreak: number; totalWins: number; lastCompletedDate: string };
    };
    expect(body1.alreadyPlayed).toBe(true);
    expect(body1.attempt.correct).toBe(true);
    expect(body1.attempt.correctPokemonId).toBe(day1Target.id);
    expect(body1.streak).toEqual({
      currentStreak: 1,
      bestStreak: 1,
      totalWins: 1,
      lastCompletedDate: '2026-10-10',
    });

    // Duplicate POST with wrong option stays idempotent and does NOT mutate attempt or streak
    const wrongOption1 = chooseDailyChallenge('2026-10-10', CATALOG).options.find((o) => !o.isTarget)!;
    const dupRes = await dailyRouter(new Request('https://test/v1/game/daily/answer', {
      method: 'POST',
      headers: { authorization: 'Bearer user-a', 'content-type': 'application/json' },
      body: JSON.stringify({ dateKey: '2026-10-10', optionId: wrongOption1.id }),
    }), testEnv);
    expect(dupRes.status).toBe(200);
    const dupBody = await dupRes.json() as typeof body1;
    expect(dupBody.attempt).toEqual(body1.attempt);
    expect(dupBody.streak).toEqual(body1.streak);

    // Day 2 consecutive win
    currentTime = new Date('2026-10-11T12:00:00.000Z');
    const day2Target = chooseDailyChallenge('2026-10-11', CATALOG).target;
    const res2 = await submitDailyChallengeAnswer(testEnv.DB, 'user-a', '2026-10-11', day2Target.id, { clock });
    expect(res2.streak).toEqual({
      currentStreak: 2,
      bestStreak: 2,
      totalWins: 2,
      lastCompletedDate: '2026-10-11',
    });

    // Day 3 consecutive win
    currentTime = new Date('2026-10-12T12:00:00.000Z');
    const day3Target = chooseDailyChallenge('2026-10-12', CATALOG).target;
    const res3 = await submitDailyChallengeAnswer(testEnv.DB, 'user-a', '2026-10-12', day3Target.id, { clock });
    expect(res3.streak).toEqual({
      currentStreak: 3,
      bestStreak: 3,
      totalWins: 3,
      lastCompletedDate: '2026-10-12',
    });

    // Missed day (skip 2026-10-13): on 2026-10-14 GET reports effective currentStreak = 0
    currentTime = new Date('2026-10-14T12:00:00.000Z');
    const staleStatus = await getDailyChallengeStatus(testEnv.DB, 'user-a', '2026-10-14', { clock });
    expect(staleStatus.streak).toEqual({
      currentStreak: 0,
      bestStreak: 3,
      totalWins: 3,
      lastCompletedDate: '2026-10-12',
    });

    // Win on 2026-10-14 starts a fresh streak of 1 while preserving bestStreak=3 & totalWins=4
    const day5Target = chooseDailyChallenge('2026-10-14', CATALOG).target;
    const res5 = await submitDailyChallengeAnswer(testEnv.DB, 'user-a', '2026-10-14', day5Target.id, { clock });
    expect(res5.streak).toEqual({
      currentStreak: 1,
      bestStreak: 3,
      totalWins: 4,
      lastCompletedDate: '2026-10-14',
    });
  });

  it('resets currentStreak to 0 on wrong answer while preserving bestStreak and totalWins', async () => {
    currentTime = new Date('2026-10-10T12:00:00.000Z');
    await submitDailyChallengeAnswer(testEnv.DB, 'user-a', '2026-10-10', chooseDailyChallenge('2026-10-10', CATALOG).target.id, { clock });

    currentTime = new Date('2026-10-11T12:00:00.000Z');
    await submitDailyChallengeAnswer(testEnv.DB, 'user-a', '2026-10-11', chooseDailyChallenge('2026-10-11', CATALOG).target.id, { clock });

    currentTime = new Date('2026-10-12T12:00:00.000Z');
    const wrongOpt = chooseDailyChallenge('2026-10-12', CATALOG).options.find((o) => !o.isTarget)!;
    const lossRes = await submitDailyChallengeAnswer(testEnv.DB, 'user-a', '2026-10-12', wrongOpt.id, { clock });
    expect(lossRes.attempt?.correct).toBe(false);
    expect(lossRes.streak).toEqual({
      currentStreak: 0,
      bestStreak: 2,
      totalWins: 2,
      lastCompletedDate: '2026-10-12',
    });

    // Next day win starts back at 1
    currentTime = new Date('2026-10-13T12:00:00.000Z');
    const rebound = await submitDailyChallengeAnswer(testEnv.DB, 'user-a', '2026-10-13', chooseDailyChallenge('2026-10-13', CATALOG).target.id, { clock });
    expect(rebound.streak).toEqual({
      currentStreak: 1,
      bestStreak: 2,
      totalWins: 3,
      lastCompletedDate: '2026-10-13',
    });
  });

  it('rejects optionId not belonging to the daily puzzle', async () => {
    const options = new Set(chooseDailyChallenge('2026-10-10', CATALOG).options.map((o) => o.id));
    const outsider = CATALOG.find((c) => !options.has(c.id))!;
    const res = await dailyRouter(new Request('https://test/v1/game/daily/answer', {
      method: 'POST',
      headers: { authorization: 'Bearer user-a', 'content-type': 'application/json' },
      body: JSON.stringify({ dateKey: '2026-10-10', optionId: outsider.id }),
    }), testEnv);
    expect(res.status).toBe(400);
    await expect(res.json()).resolves.toMatchObject({ error: { code: 'GAME_INVALID_INPUT' } });
  });
});

describe('daily_streak leaderboard', () => {
  it('ranks active streaks by current_streak DESC, best_streak DESC, updated_at ASC, excludes 0-streak, and supports cursor pagination', async () => {
    await upsertPublicProfile(testEnv.DB, { userId: 'u1', displayName: 'Ash', avatarUrl: null, anonymous: false });
    await upsertPublicProfile(testEnv.DB, { userId: 'u2', displayName: 'Misty', avatarUrl: null, anonymous: false });
    await upsertPublicProfile(testEnv.DB, { userId: 'u3', displayName: 'Brock', avatarUrl: null, anonymous: false });
    await upsertPublicProfile(testEnv.DB, { userId: 'u4', displayName: 'Tracey', avatarUrl: null, anonymous: false });

    await testEnv.DB.batch([
      testEnv.DB.prepare(`INSERT INTO daily_streaks (user_id, current_streak, best_streak, total_wins, last_completed_date, updated_at) VALUES ('u1', 5, 5, 5, '2026-10-10', '2026-10-10T10:00:00.000Z')`),
      testEnv.DB.prepare(`INSERT INTO daily_streaks (user_id, current_streak, best_streak, total_wins, last_completed_date, updated_at) VALUES ('u2', 5, 8, 12, '2026-10-10', '2026-10-10T11:00:00.000Z')`),
      testEnv.DB.prepare(`INSERT INTO daily_streaks (user_id, current_streak, best_streak, total_wins, last_completed_date, updated_at) VALUES ('u3', 3, 4, 4, '2026-10-10', '2026-10-10T09:00:00.000Z')`),
      testEnv.DB.prepare(`INSERT INTO daily_streaks (user_id, current_streak, best_streak, total_wins, last_completed_date, updated_at) VALUES ('u4', 0, 7, 7, '2026-10-08', '2026-10-08T09:00:00.000Z')`),
    ]);

    const page1Res = await leaderboardRouter(
      new Request('https://test/v1/leaderboards?scope=daily_streak&limit=2', {
        headers: { authorization: 'Bearer u1' },
      }),
      testEnv,
    );
    expect(page1Res.status).toBe(200);
    const page1 = await page1Res.json() as {
      entries: Array<{ rank: number; score: number; best_streak: number; player_name: string; is_current_user: boolean }>;
      next_cursor: string | null;
    };
    expect(page1.entries).toEqual([
      { rank: 1, score: 5, best_streak: 8, player_name: 'Misty', completed_at: '2026-10-10T11:00:00.000Z', is_anonymous: false, is_current_user: false },
      { rank: 2, score: 5, best_streak: 5, player_name: 'Ash', completed_at: '2026-10-10T10:00:00.000Z', is_anonymous: false, is_current_user: true },
    ]);
    expect(page1.next_cursor).toEqual(expect.any(String));

    const page2Res = await leaderboardRouter(
      new Request(`https://test/v1/leaderboards?scope=daily_streak&limit=2&cursor=${page1.next_cursor}`),
      testEnv,
    );
    expect(page2Res.status).toBe(200);
    const page2 = await page2Res.json() as typeof page1;
    expect(page2.entries).toEqual([
      { rank: 3, score: 3, best_streak: 4, player_name: 'Brock', completed_at: '2026-10-10T09:00:00.000Z', is_anonymous: false, is_current_user: false },
    ]);
    expect(page2.next_cursor).toBeNull();
  });
});
