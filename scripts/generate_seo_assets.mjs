import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);
const ROOT = resolve(__dirname, '..');

const ORIGIN = 'https://pokedata.kaique.site';
const CATALOG_PATH = resolve(ROOT, 'assets/game/catalog-v1.json');
const META_OUT_PATH = resolve(ROOT, 'functions/_data/pokemon_meta.json');
const SITEMAP_OUT_PATH = resolve(ROOT, 'web/sitemap.xml');
const ROBOTS_OUT_PATH = resolve(ROOT, 'web/robots.txt');

const STATIC_ROUTES = [
  { path: '/', changefreq: 'weekly', priority: '1.0' },
  { path: '/pokedex', changefreq: 'weekly', priority: '0.9' },
  { path: '/regions', changefreq: 'monthly', priority: '0.8' },
  { path: '/game', changefreq: 'weekly', priority: '0.8' },
  { path: '/leaderboard', changefreq: 'daily', priority: '0.7' },
  { path: '/profile/about', changefreq: 'monthly', priority: '0.5' },
  { path: '/legal/terms', changefreq: 'yearly', priority: '0.3' },
  { path: '/legal/privacy', changefreq: 'yearly', priority: '0.3' },
];

function escapeXml(value) {
  return String(value)
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');
}

function formatFallbackName(raw) {
  return String(raw)
    .split(/[-_\s]+/)
    .filter(Boolean)
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(' ');
}

function main() {
  const catalogRaw = readFileSync(CATALOG_PATH, 'utf8');
  const catalog = JSON.parse(catalogRaw);

  if (!catalog || !Array.isArray(catalog.entries) || catalog.entries.length === 0) {
    throw new Error(`Invalid catalog format in ${CATALOG_PATH}`);
  }

  const entries = [...catalog.entries].sort((a, b) => Number(a.id) - Number(b.id));
  const pokemonMeta = {};
  const seenIds = new Set();

  for (const entry of entries) {
    const id = Number(entry.id);
    if (!Number.isInteger(id) || id <= 0) {
      throw new Error(`Invalid Pokémon ID in catalog: ${JSON.stringify(entry)}`);
    }
    if (seenIds.has(id)) {
      throw new Error(`Duplicate Pokémon ID in catalog: ${id}`);
    }
    seenIds.add(id);

    const slug = String(entry.slug ?? entry.name ?? '').trim();
    if (!slug) {
      throw new Error(`Missing slug/name for Pokémon ID ${id}`);
    }

    const label = String(entry.label ?? '').trim();
    const name = label || formatFallbackName(entry.name ?? slug);

    pokemonMeta[String(id)] = { name, slug };
  }

  // 1. Compact metadata map for Cloudflare Pages Functions.
  mkdirSync(dirname(META_OUT_PATH), { recursive: true });
  writeFileSync(META_OUT_PATH, `${JSON.stringify(pokemonMeta)}\n`, 'utf8');

  // 2. XML sitemap (static routes + all base species URLs).
  const urlEntries = [
    ...STATIC_ROUTES.map((route) => ({
      loc: `${ORIGIN}${route.path}`,
      changefreq: route.changefreq,
      priority: route.priority,
    })),
    ...entries.map((entry) => ({
      loc: `${ORIGIN}/pokemon/${Number(entry.id)}`,
      changefreq: 'monthly',
      priority: '0.7',
    })),
  ];

  const sitemapLines = [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
    ...urlEntries.map(
      (u) =>
        `  <url>\n    <loc>${escapeXml(u.loc)}</loc>\n    <changefreq>${escapeXml(u.changefreq)}</changefreq>\n    <priority>${escapeXml(u.priority)}</priority>\n  </url>`,
    ),
    '</urlset>',
    '',
  ];
  mkdirSync(dirname(SITEMAP_OUT_PATH), { recursive: true });
  writeFileSync(SITEMAP_OUT_PATH, sitemapLines.join('\n'), 'utf8');

  // 3. robots.txt pointing to the canonical sitemap.
  const robotsTxt = [
    'User-agent: *',
    'Allow: /',
    '',
    `Sitemap: ${ORIGIN}/sitemap.xml`,
    '',
  ].join('\n');
  writeFileSync(ROBOTS_OUT_PATH, robotsTxt, 'utf8');

  console.log(
    `Generated SEO assets for ${entries.length} Pokémon species:\n` +
      `  - ${META_OUT_PATH} (${Object.keys(pokemonMeta).length} entries)\n` +
      `  - ${SITEMAP_OUT_PATH} (${urlEntries.length} URLs)\n` +
      `  - ${ROBOTS_OUT_PATH}`,
  );
}

main();
