import { CATALOG, chooseDailyChallenge, type CatalogEntry } from './catalog';
import { canonicalUtcTimestamp, type Clock, type D1Binding } from './db';
import { HttpError } from './http';

const DATE_KEY_PATTERN = /^\d{4}-\d{2}-\d{2}$/;
const DAY_MS = 86_400_000;

export interface DailyChallengeServiceOptions {
  catalog?: readonly CatalogEntry[];
  clock?: Clock;
}

export interface DailyChallengeOptionDto {
  id: number;
  slug: string;
  name: string;
  label: string;
  spriteUrl: string;
  difficulty: CatalogEntry['difficulty'];
}

export interface DailyAttemptDto {
  selectedOptionId: number;
  correct: boolean;
  correctPokemonId: number;
  correctPokemonName: string;
  correctSpriteUrl: string;
  answeredAt: string;
}

export interface DailyStreakDto {
  currentStreak: number;
  bestStreak: number;
  totalWins: number;
  lastCompletedDate: string | null;
}

export interface DailyChallengeStatusDto {
  dateKey: string;
  puzzle: {
    silhouetteUrl: string;
    options: DailyChallengeOptionDto[];
  };
  alreadyPlayed: boolean;
  attempt: DailyAttemptDto | null;
  streak: DailyStreakDto;
}

interface DailyAttemptRow {
  pokemon_id: number;
  selected_option_id: number;
  correct: number;
  answered_at: string;
}

interface DailyStreakRow {
  current_streak: number;
  best_streak: number;
  total_wins: number;
  last_completed_date: string | null;
}

export function utcDateKey(date: Date): string {
  return date.toISOString().slice(0, 10);
}

export function previousDateKey(dateKey: string): string {
  const millis = parseCalendarDateUtcMillis(dateKey);
  if (millis === null) {
    throw new HttpError('DAILY_INVALID_DATE', 'Invalid daily challenge date', 400);
  }
  return new Date(millis - DAY_MS).toISOString().slice(0, 10);
}

/**
 * Validates `dateKey` as a real `YYYY-MM-DD` calendar date within ±1 calendar
 * day of the server UTC date so timezone offsets work without allowing
 * future-date cheating or arbitrary history farming.
 */
export function validateDailyDateKey(dateKey: string, now: Date): string {
  const targetMillis = parseCalendarDateUtcMillis(dateKey);
  if (targetMillis === null) {
    throw new HttpError('DAILY_INVALID_DATE', 'Invalid daily challenge date', 400);
  }
  const serverTodayMillis = parseCalendarDateUtcMillis(utcDateKey(now))!;
  const dayDiff = Math.round((targetMillis - serverTodayMillis) / DAY_MS);
  if (Math.abs(dayDiff) > 1) {
    throw new HttpError('DAILY_INVALID_DATE', 'Invalid daily challenge date', 400);
  }
  return dateKey;
}

function parseCalendarDateUtcMillis(dateKey: string): number | null {
  if (!DATE_KEY_PATTERN.test(dateKey)) return null;
  const year = Number(dateKey.slice(0, 4));
  const month = Number(dateKey.slice(5, 7));
  const day = Number(dateKey.slice(8, 10));
  const millis = Date.UTC(year, month - 1, day);
  if (Number.isNaN(millis)) return null;
  const roundTrip = new Date(millis).toISOString().slice(0, 10);
  return roundTrip === dateKey ? millis : null;
}

function computeEffectiveStreak(
  row: DailyStreakRow | null,
  dateKey: string,
): DailyStreakDto {
  if (!row) {
    return {
      currentStreak: 0,
      bestStreak: 0,
      totalWins: 0,
      lastCompletedDate: null,
    };
  }
  const prevKey = previousDateKey(dateKey);
  const isAlive = row.last_completed_date === dateKey
    || row.last_completed_date === prevKey;
  return {
    currentStreak: isAlive ? row.current_streak : 0,
    bestStreak: row.best_streak,
    totalWins: row.total_wins,
    lastCompletedDate: row.last_completed_date,
  };
}

function toPuzzleDto(selection: ReturnType<typeof chooseDailyChallenge>) {
  return {
    silhouetteUrl: selection.target.spriteUrl,
    options: selection.options.map(({ isTarget: _, ...option }) => option),
  };
}

function toAttemptDto(
  row: DailyAttemptRow,
  catalog: readonly CatalogEntry[],
  fallbackTarget: CatalogEntry,
): DailyAttemptDto {
  const target = catalog.find((entry) => entry.id === row.pokemon_id) ?? fallbackTarget;
  return {
    selectedOptionId: row.selected_option_id,
    correct: Boolean(row.correct),
    correctPokemonId: target.id,
    correctPokemonName: target.label,
    correctSpriteUrl: target.spriteUrl,
    answeredAt: row.answered_at,
  };
}

export async function getDailyChallengeStatus(
  db: D1Binding,
  userId: string | undefined,
  dateKey: string,
  options: DailyChallengeServiceOptions = {},
): Promise<DailyChallengeStatusDto> {
  const now = (options.clock ?? (() => new Date()))();
  const validDate = validateDailyDateKey(dateKey, now);
  const catalog = options.catalog ?? CATALOG;
  const selection = chooseDailyChallenge(validDate, catalog);

  if (!userId) {
    return {
      dateKey: validDate,
      puzzle: toPuzzleDto(selection),
      alreadyPlayed: false,
      attempt: null,
      streak: computeEffectiveStreak(null, validDate),
    };
  }

  const attemptRow = await db.prepare(`
    SELECT pokemon_id, selected_option_id, correct, answered_at
    FROM daily_attempts
    WHERE user_id = ?1 AND date_key = ?2
  `).bind(userId, validDate).first<DailyAttemptRow>();

  const streakRow = await db.prepare(`
    SELECT current_streak, best_streak, total_wins, last_completed_date
    FROM daily_streaks
    WHERE user_id = ?1
  `).bind(userId).first<DailyStreakRow>();

  return {
    dateKey: validDate,
    puzzle: toPuzzleDto(selection),
    alreadyPlayed: Boolean(attemptRow),
    attempt: attemptRow ? toAttemptDto(attemptRow, catalog, selection.target) : null,
    streak: computeEffectiveStreak(streakRow, validDate),
  };
}

export async function submitDailyChallengeAnswer(
  db: D1Binding,
  userId: string,
  dateKey: string,
  optionId: number,
  options: DailyChallengeServiceOptions = {},
): Promise<DailyChallengeStatusDto> {
  const now = (options.clock ?? (() => new Date()))();
  const validDate = validateDailyDateKey(dateKey, now);
  const catalog = options.catalog ?? CATALOG;
  const selection = chooseDailyChallenge(validDate, catalog);

  if (!Number.isSafeInteger(optionId) || !selection.options.some((entry) => entry.id === optionId)) {
    throw new HttpError('GAME_INVALID_INPUT', 'Invalid game input', 400);
  }

  const answeredAt = canonicalUtcTimestamp(now);
  const existing = await db.prepare(`
    SELECT pokemon_id, selected_option_id, correct, answered_at
    FROM daily_attempts
    WHERE user_id = ?1 AND date_key = ?2
  `).bind(userId, validDate).first<DailyAttemptRow>();

  if (existing) {
    const streakRow = await db.prepare(`
      SELECT current_streak, best_streak, total_wins, last_completed_date
      FROM daily_streaks
      WHERE user_id = ?1
    `).bind(userId).first<DailyStreakRow>();
    return {
      dateKey: validDate,
      puzzle: toPuzzleDto(selection),
      alreadyPlayed: true,
      attempt: toAttemptDto(existing, catalog, selection.target),
      streak: computeEffectiveStreak(streakRow, validDate),
    };
  }

  const isCorrect = optionId === selection.target.id;
  const prevKey = previousDateKey(validDate);

  const ensurePlayerStmt = db.prepare(`
    INSERT INTO public_players (user_id, is_anonymous, created_at, updated_at)
    VALUES (?1, 1, ?2, ?2)
    ON CONFLICT (user_id) DO NOTHING
  `).bind(userId, answeredAt);

  const insertAttemptStmt = db.prepare(`
    INSERT INTO daily_attempts (
      user_id, date_key, pokemon_id, selected_option_id, correct, answered_at
    )
    VALUES (?1, ?2, ?3, ?4, ?5, ?6)
    ON CONFLICT (user_id, date_key) DO NOTHING
  `).bind(userId, validDate, selection.target.id, optionId, isCorrect ? 1 : 0, answeredAt);

  // Guard the streak mutation with both the newly recorded attempt timestamp and
  // `last_completed_date IS NOT ?2` so concurrent duplicate submissions cannot
  // double-increment current_streak or total_wins.
  const upsertStreakStmt = isCorrect
    ? db.prepare(`
      INSERT INTO daily_streaks (
        user_id, current_streak, best_streak, total_wins, last_completed_date, updated_at
      )
      SELECT ?1, 1, 1, 1, ?2, ?3
      WHERE EXISTS (
        SELECT 1 FROM daily_attempts
        WHERE user_id = ?1 AND date_key = ?2 AND answered_at = ?3
      )
      ON CONFLICT (user_id) DO UPDATE SET
        current_streak = CASE
          WHEN daily_streaks.last_completed_date = ?4 THEN daily_streaks.current_streak + 1
          ELSE 1
        END,
        best_streak = MAX(
          daily_streaks.best_streak,
          CASE
            WHEN daily_streaks.last_completed_date = ?4 THEN daily_streaks.current_streak + 1
            ELSE 1
          END
        ),
        total_wins = daily_streaks.total_wins + 1,
        last_completed_date = ?2,
        updated_at = ?3
      WHERE daily_streaks.last_completed_date IS NOT ?2
    `).bind(userId, validDate, answeredAt, prevKey)
    : db.prepare(`
      INSERT INTO daily_streaks (
        user_id, current_streak, best_streak, total_wins, last_completed_date, updated_at
      )
      SELECT ?1, 0, 0, 0, ?2, ?3
      WHERE EXISTS (
        SELECT 1 FROM daily_attempts
        WHERE user_id = ?1 AND date_key = ?2 AND answered_at = ?3
      )
      ON CONFLICT (user_id) DO UPDATE SET
        current_streak = 0,
        last_completed_date = ?2,
        updated_at = ?3
      WHERE daily_streaks.last_completed_date IS NOT ?2
    `).bind(userId, validDate, answeredAt);

  await db.batch([ensurePlayerStmt, insertAttemptStmt, upsertStreakStmt]);

  const savedAttempt = await db.prepare(`
    SELECT pokemon_id, selected_option_id, correct, answered_at
    FROM daily_attempts
    WHERE user_id = ?1 AND date_key = ?2
  `).bind(userId, validDate).first<DailyAttemptRow>();

  const streakRow = await db.prepare(`
    SELECT current_streak, best_streak, total_wins, last_completed_date
    FROM daily_streaks
    WHERE user_id = ?1
  `).bind(userId).first<DailyStreakRow>();

  return {
    dateKey: validDate,
    puzzle: toPuzzleDto(selection),
    alreadyPlayed: true,
    attempt: savedAttempt
      ? toAttemptDto(savedAttempt, catalog, selection.target)
      : toAttemptDto(
        {
          pokemon_id: selection.target.id,
          selected_option_id: optionId,
          correct: isCorrect ? 1 : 0,
          answered_at: answeredAt,
        },
        catalog,
        selection.target,
      ),
    streak: computeEffectiveStreak(streakRow, validDate),
  };
}
