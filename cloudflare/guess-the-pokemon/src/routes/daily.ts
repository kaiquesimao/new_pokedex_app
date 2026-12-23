import { Hono } from 'hono';

import { verifyFirebaseIdToken, type FirebaseAuthEnv } from '../auth';
import {
  getDailyChallengeStatus,
  submitDailyChallengeAnswer,
  utcDateKey,
  type DailyChallengeServiceOptions,
} from '../daily_service';
import type { D1Binding } from '../db';
import { abuseLimits, type GameServiceOptions } from '../game_service';
import { HttpError, parseJsonBody } from '../http';
import {
  optionalAuth,
  requireAuth,
  type AuthVerifier,
  type OptionalAuthVariables,
} from '../middleware/auth';
import { handleError, handleNotFound } from '../middleware/errors';
import { enforceRateLimit } from '../rate_limit';

export interface DailyRouteOptions extends DailyChallengeServiceOptions, Pick<GameServiceOptions, 'limits'> {
  verifyToken?: AuthVerifier;
}

type DailyBindings = FirebaseAuthEnv & { DB: D1Binding };
type DailyEnv = { Bindings: DailyBindings; Variables: OptionalAuthVariables };

/** Daily challenge routes mounted at `/v1/game/daily`. */
export function createDailyApp(options: DailyRouteOptions = {}) {
  const verifyToken = options.verifyToken ?? verifyFirebaseIdToken;
  const app = new Hono<DailyEnv>();

  app.onError(handleError);
  app.notFound(handleNotFound);

  app.get('/', optionalAuth(verifyToken), async (c) => {
    const url = new URL(c.req.url);
    const dateValues = url.searchParams.getAll('date');
    if (dateValues.length > 1) {
      throw new HttpError('DAILY_INVALID_DATE', 'Invalid daily challenge date', 400);
    }
    const clock = options.clock ?? (() => new Date());
    const dateKey = dateValues[0] ?? utcDateKey(clock());
    const claims = c.get('claims');
    const status = await getDailyChallengeStatus(c.env.DB, claims?.sub, dateKey, {
      catalog: options.catalog,
      clock,
    });
    return c.json(status);
  });

  app.post('/answer', requireAuth(verifyToken), async (c) => {
    const userId = c.get('userId')!;
    const clock = options.clock ?? (() => new Date());
    await enforceRateLimit(
      c.env.DB,
      'answer',
      userId,
      requestIp(c.req.raw),
      abuseLimits(options),
      clock,
    );
    const body = await parseJsonBody(c.req.raw);
    const dateKey = typeof body.dateKey === 'string' ? body.dateKey : '';
    const optionId = parsePositiveOptionId(body.optionId);
    const status = await submitDailyChallengeAnswer(
      c.env.DB,
      userId,
      dateKey,
      optionId,
      { catalog: options.catalog, clock },
    );
    return c.json(status);
  });

  app.all('/', () => {
    throw new HttpError('METHOD_NOT_ALLOWED', 'Method is not allowed', 405);
  });

  app.all('/answer', () => {
    throw new HttpError('METHOD_NOT_ALLOWED', 'Method is not allowed', 405);
  });

  return app;
}

/** Fetch-compatible adapter for unit tests that call `(request, env)`. */
export function createDailyRouter(options: DailyRouteOptions = {}) {
  const app = new Hono<{ Bindings: DailyBindings }>();
  app.onError(handleError);
  app.notFound(handleNotFound);
  app.route('/v1/game/daily', createDailyApp(options));
  return async (request: Request, env: DailyBindings): Promise<Response> =>
    app.fetch(request, env);
}

function parsePositiveOptionId(value: unknown): number {
  if (!Number.isSafeInteger(value) || (value as number) < 1) {
    throw new HttpError('GAME_INVALID_INPUT', 'Invalid game input', 400);
  }
  return value as number;
}

function requestIp(request: Request): string {
  const value = request.headers.get('cf-connecting-ip')?.trim();
  return value && value.length <= 64 ? value : 'unknown';
}

export const dailyRouter = createDailyRouter();
