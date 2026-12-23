import catalogAsset from '../catalog/catalog-v1.json';
import {
  DIFFICULTY_BANDS,
  difficultyForId,
  validateCatalog,
  type Difficulty,
} from './catalog_validation';

export { DIFFICULTY_BANDS, difficultyForId, validateCatalog } from './catalog_validation';
export type { Difficulty } from './catalog_validation';

export interface CatalogEntry {
  id: number;
  slug: string;
  name: string;
  label: string;
  spriteUrl: string;
  difficulty: Difficulty;
}

export interface RoundOption extends CatalogEntry {
  isTarget: boolean;
}

export interface RoundSelection {
  difficulty: Difficulty;
  target: CatalogEntry;
  options: RoundOption[];
}

export const CATALOG: CatalogEntry[] = validateCatalog(catalogAsset.entries);

export function chooseRound(
  seed: string,
  round: number,
  requestedDifficulty?: Difficulty,
  catalog: readonly CatalogEntry[] = CATALOG,
): RoundSelection {
  if (!Number.isInteger(round) || round < 0) {
    throw new Error('Round must be a non-negative integer');
  }

  const difficulty = requestedDifficulty ?? difficultyForRound(round);
  const candidates = catalog
    .filter((entry) => entry.difficulty === difficulty)
    .sort((left, right) => left.id - right.id);

  if (candidates.length < 4) {
    throw new Error(`Difficulty band does not contain four catalog entries: ${difficulty}`);
  }

  const random = seededRandom(`${seed}:${round}:${difficulty}`);
  const shuffled = shuffle(candidates, random);
  const selected = shuffled.slice(0, 4);
  const targetIndex = Math.floor(random() * selected.length);
  const target = selected[targetIndex];

  return {
    difficulty,
    target,
    options: shuffle(
      selected.map((entry) => ({ ...entry, isTarget: entry.id === target.id })),
      random,
    ),
  };
}

/**
 * Deterministically selects the daily challenge puzzle for `dateKey` across
 * the FULL catalog sorted by ascending `id` (not filtered by difficulty).
 *
 * Uses seed `pokedata:daily-quiz:${dateKey}` — intentionally distinct from
 * Home's `pokedata:potd:${dateKey}` so the daily quiz never spoils Pokémon of
 * the Day.
 *
 * Algorithm (must match Dart's `daily_challenge_picker.dart` 100%):
 * 1. Hash seed string with FNV-1a 32-bit over UTF-16 code units (`charCodeAt`),
 *    offset basis `2166136261` (`0x811c9dc5`), prime `16777619` (`0x01000193`).
 *    Unsigned 32-bit result; if `0`, replace with `0x9e3779b9`.
 * 2. Mulberry32 PRNG:
 *    - `state = (state + 0x6d2b79f5) | 0` (32-bit wrapping)
 *    - `t = Math.imul(state ^ (state >>> 15), 1 | state)`
 *    - `t = (t ^ (t + Math.imul(t ^ (t >>> 7), 61 | t))) | 0`
 *    - output `((t ^ (t >>> 14)) >>> 0) / 4294967296`
 * 3. Sort catalog entries by `id` ascending.
 * 4. Fisher-Yates shuffle the sorted list with `random` (`i = len-1 .. 1`,
 *    `j = Math.floor(random() * (i + 1))`, swap `i` and `j`).
 * 5. Take the first 4 entries (`selected = shuffled.slice(0, 4)`).
 * 6. Pick target index `Math.floor(random() * 4)`.
 * 7. Map selected entries with `isTarget = (entry.id === target.id)` and
 *    Fisher-Yates shuffle them with the same `random` instance.
 */
export function chooseDailyChallenge(
  dateKey: string,
  catalog: readonly CatalogEntry[] = CATALOG,
): RoundSelection {
  if (!dateKey || dateKey.trim() !== dateKey) {
    throw new Error('Daily challenge dateKey must be non-empty');
  }

  const candidates = [...catalog].sort((left, right) => left.id - right.id);
  if (candidates.length < 4) {
    throw new Error('Catalog must contain at least four entries for daily challenge');
  }

  const random = seededRandom(`pokedata:daily-quiz:${dateKey}`);
  const shuffled = shuffle(candidates, random);
  const selected = shuffled.slice(0, 4);
  const targetIndex = Math.floor(random() * selected.length);
  const target = selected[targetIndex];

  return {
    difficulty: target.difficulty,
    target,
    options: shuffle(
      selected.map((entry) => ({ ...entry, isTarget: entry.id === target.id })),
      random,
    ),
  };
}

function difficultyForRound(round: number): Difficulty {
  return DIFFICULTY_BANDS[Math.min(Math.floor(round / 5), 2)].id;
}

function seededRandom(value: string): () => number {
  let state = hash(value) || 0x9e3779b9;

  return () => {
    state += 0x6d2b79f5;
    let result = Math.imul(state ^ (state >>> 15), 1 | state);
    result ^= result + Math.imul(result ^ (result >>> 7), 61 | result);
    return ((result ^ (result >>> 14)) >>> 0) / 4294967296;
  };
}

function hash(value: string): number {
  let result = 2166136261;
  for (let index = 0; index < value.length; index += 1) {
    result ^= value.charCodeAt(index);
    result = Math.imul(result, 16777619);
  }
  return result >>> 0;
}

function shuffle<T>(items: readonly T[], random: () => number): T[] {
  const result = [...items];
  for (let index = result.length - 1; index > 0; index -= 1) {
    const swapIndex = Math.floor(random() * (index + 1));
    [result[index], result[swapIndex]] = [result[swapIndex], result[index]];
  }
  return result;
}
