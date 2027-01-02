import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);
const ROOT = resolve(__dirname, '..');

const GRAPHQL_ENDPOINT = 'https://graphql.pokeapi.co/v1beta2';
const OUT_PATH = resolve(ROOT, 'assets/pokedex/catalog_index.json');

// Official Ultra Beast species IDs (Alola, Gen 7).
const ULTRA_BEAST_SPECIES_IDS = new Set([
  793, 794, 795, 796, 797, 798, 799, 803, 804, 805, 806,
]);

const STAT_ORDER = [
  'hp',
  'attack',
  'defense',
  'special-attack',
  'special-defense',
  'speed',
];

const QUERY = `
query PokedexCatalogIndex {
  pokemon(order_by: { id: asc }) {
    id
    name
    height
    weight
    is_default
    pokemontypes(order_by: { slot: asc }) {
      type { name }
    }
    pokemonstats {
      base_stat
      stat { name }
    }
    pokemonabilities(order_by: { slot: asc }) {
      ability { name }
    }
    pokemonforms(order_by: { id: asc }) {
      is_mega
    }
    pokemonspecy {
      id
      generation_id
      is_legendary
      is_mythical
      pokemonegggroups {
        egggroup { name }
      }
    }
  }
}
`;

async function fetchCatalog() {
  const response = await fetch(GRAPHQL_ENDPOINT, {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Accept: 'application/json',
      'User-Agent': 'PokeData-Index-Gen/1.0',
    },
    body: JSON.stringify({ query: QUERY }),
  });
  if (!response.ok) {
    throw new Error(`GraphQL HTTP ${response.status}: ${await response.text()}`);
  }
  const json = await response.json();
  if (Array.isArray(json.errors) && json.errors.length > 0) {
    throw new Error(`GraphQL errors: ${JSON.stringify(json.errors)}`);
  }
  const rows = json?.data?.pokemon;
  if (!Array.isArray(rows) || rows.length === 0) {
    throw new Error('Unexpected GraphQL response: missing data.pokemon');
  }
  return rows;
}

function intern(list, map, value) {
  let idx = map.get(value);
  if (idx === undefined) {
    idx = list.length;
    list.push(value);
    map.set(value, idx);
  }
  return idx;
}

async function main() {
  const rows = await fetchCatalog();

  const types = [];
  const typeMap = new Map();
  const eggGroups = [];
  const eggGroupMap = new Map();
  const abilities = [];
  const abilityMap = new Map();

  const entries = [];
  for (const row of rows) {
    const species = row.pokemonspecy;
    const speciesId = Number(species?.id ?? row.id);
    const generationId = Number(species?.generation_id ?? 0);

    const t = [];
    for (const slot of row.pokemontypes ?? []) {
      const name = slot?.type?.name;
      if (name) t.push(intern(types, typeMap, name));
    }

    const statByName = new Map();
    for (const s of row.pokemonstats ?? []) {
      const name = s?.stat?.name;
      if (name) statByName.set(name, Number(s.base_stat ?? 0));
    }
    const st = STAT_ORDER.map((name) => statByName.get(name) ?? 0);

    const eg = [];
    const seenEg = new Set();
    for (const g of species?.pokemonegggroups ?? []) {
      const name = g?.egggroup?.name;
      if (name && !seenEg.has(name)) {
        seenEg.add(name);
        eg.push(intern(eggGroups, eggGroupMap, name));
      }
    }

    const ab = [];
    const seenAb = new Set();
    for (const a of row.pokemonabilities ?? []) {
      const name = a?.ability?.name;
      if (name && !seenAb.has(name)) {
        seenAb.add(name);
        ab.push(intern(abilities, abilityMap, name));
      }
    }

    const isLegendary = Boolean(species?.is_legendary);
    const isMythical = Boolean(species?.is_mythical);
    const isUltraBeast = ULTRA_BEAST_SPECIES_IDS.has(speciesId);
    const flags =
      (isLegendary ? 1 : 0) | (isMythical ? 2 : 0) | (isUltraBeast ? 4 : 0);

    const isMega =
      Array.isArray(row.pokemonforms) &&
      row.pokemonforms.some((f) => Boolean(f?.is_mega));

    entries.push({
      id: Number(row.id),
      sp: speciesId,
      s: String(row.name ?? ''),
      t,
      g: generationId,
      st,
      h: Number(row.height ?? 0),
      w: Number(row.weight ?? 0),
      eg,
      ab,
      c: flags,
      d: row.is_default ? 1 : 0,
      m: isMega ? 1 : 0,
    });
  }

  // Sort deterministically by ID.
  entries.sort((a, b) => a.id - b.id);

  const payload = {
    version: 1,
    types,
    eggGroups,
    abilities,
    entries,
  };

  mkdirSync(dirname(OUT_PATH), { recursive: true });
  const serialized = JSON.stringify(payload);
  writeFileSync(OUT_PATH, serialized, 'utf8');

  const bytes = Buffer.byteLength(serialized, 'utf8');
  const defaultCount = entries.filter((e) => e.d === 1).length;
  const legendaryCount = entries.filter((e) => (e.c & 1) !== 0).length;
  const mythicalCount = entries.filter((e) => (e.c & 2) !== 0).length;
  const ubCount = entries.filter((e) => (e.c & 4) !== 0).length;
  const megaCount = entries.filter((e) => e.m === 1).length;

  console.log(`Generated ${OUT_PATH}`);
  console.log(
    `Size: ${(bytes / 1024).toFixed(1)} KB | Total: ${entries.length} | Default: ${defaultCount} | Megas: ${megaCount}`,
  );
  console.log(
    `Types: ${types.length} | Egg groups: ${eggGroups.length} | Abilities: ${abilities.length}`,
  );
  console.log(
    `Legendary: ${legendaryCount} | Mythical: ${mythicalCount} | Ultra Beasts: ${ubCount}`,
  );
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
