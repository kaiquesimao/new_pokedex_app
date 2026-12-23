import { readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { describe, expect, it, vi } from 'vitest';
import {
  ASSETLINKS_PAYLOAD,
  onRequestGet as getAssetLinks,
} from '../.well-known/assetlinks.json';
import {
  COOP_COEP_HEADERS,
  PLAY_STORE_URL,
  SITE_ORIGIN,
  buildPokemonSeoData,
  handlePokemonRequest,
  injectPokemonSeoHtml,
  parsePokemonId,
  resolvePokemonMeta,
  transformPokemonHtmlResponse,
} from '../pokemon/[id]';

const __dirname = dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = resolve(__dirname, '../..');

const BASE_INDEX_HTML = readFileSync(resolve(REPO_ROOT, 'web/index.html'), 'utf8');

function createMockContext(rawId: string, assetsHtml: string = BASE_INDEX_HTML) {
  return {
    request: new Request(`${SITE_ORIGIN}/pokemon/${encodeURIComponent(rawId)}`),
    params: { id: rawId },
    env: {
      ASSETS: {
        fetch: vi.fn(async (input: Request | URL | string) => {
          const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
          if (url.endsWith('/index.html') || url === `${SITE_ORIGIN}/`) {
            return new Response(assetsHtml, {
              status: 200,
              headers: { 'Content-Type': 'text/html; charset=utf-8' },
            });
          }
          return new Response('Not Found', { status: 404 });
        }),
      },
    },
  };
}

describe('parsePokemonId', () => {
  it('accepts positive integers', () => {
    expect(parsePokemonId('1')).toBe(1);
    expect(parsePokemonId('25')).toBe(25);
    expect(parsePokemonId('10034')).toBe(10034);
  });

  it('rejects non-numeric, zero, negative, and empty IDs', () => {
    expect(parsePokemonId('abc')).toBeNull();
    expect(parsePokemonId('0')).toBeNull();
    expect(parsePokemonId('-1')).toBeNull();
    expect(parsePokemonId('25abc')).toBeNull();
    expect(parsePokemonId('')).toBeNull();
    expect(parsePokemonId(undefined)).toBeNull();
  });
});

describe('functions/pokemon/[id]', () => {
  it('injects complete SEO metadata, JSON-LD, noscript, and COOP/COEP headers for base species #25 (Pikachu)', async () => {
    const context = createMockContext('25');
    const fetchMock = vi.fn();

    const response = await handlePokemonRequest(context, { fetchImpl: fetchMock });

    expect(response.status).toBe(200);
    expect(fetchMock).not.toHaveBeenCalled();

    // Multi-thread Flutter Wasm headers preserved
    expect(response.headers.get('Cross-Origin-Opener-Policy')).toBe(
      COOP_COEP_HEADERS['Cross-Origin-Opener-Policy'],
    );
    expect(response.headers.get('Cross-Origin-Embedder-Policy')).toBe(
      COOP_COEP_HEADERS['Cross-Origin-Embedder-Policy'],
    );
    expect(response.headers.get('Content-Type')).toContain('text/html');

    const html = await response.text();
    const expectedImage =
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/25.png';
    const expectedCanonical = `${SITE_ORIGIN}/pokemon/25`;

    expect(html).toContain('<title>Pikachu (#0025) — PokeData</title>');
    expect(html).toContain('Tipo Elétrico');
    expect(html).toContain(`<link rel="canonical" href="${expectedCanonical}">`);
    expect(html).toContain('<meta property="og:type" content="website">');
    expect(html).toContain('<meta property="og:site_name" content="PokeData">');
    expect(html).toContain('<meta property="og:title" content="Pikachu (#0025) — PokeData">');
    expect(html).toContain(`<meta property="og:url" content="${expectedCanonical}">`);
    expect(html).toContain(`<meta property="og:image" content="${expectedImage}">`);
    expect(html).toContain('<meta property="og:image:alt" content="Arte oficial de Pikachu (#0025)">');
    expect(html).toContain('<meta name="twitter:card" content="summary_large_image">');
    expect(html).toContain('<meta name="twitter:title" content="Pikachu (#0025) — PokeData">');
    expect(html).toContain(`<meta name="twitter:image" content="${expectedImage}">`);

    // Legacy hash redirect script stays intact
    expect(html).toContain('id="legacy-hash-url-redirect"');

    // No duplicate og:title or canonical tags from base web/index.html
    expect(html.match(/property="og:title"/g)).toHaveLength(1);
    expect(html.match(/rel="canonical"/g)).toHaveLength(1);
    expect(html.match(/name="description"/g)).toHaveLength(1);

    // JSON-LD WebPage schema
    const jsonLdMatch = html.match(
      /<script id="pokemon-seo-jsonld" type="application\/ld\+json">([\s\S]*?)<\/script>/,
    );
    expect(jsonLdMatch).not.toBeNull();
    const jsonLd = JSON.parse(jsonLdMatch![1]);
    expect(jsonLd['@context']).toBe('https://schema.org');
    expect(jsonLd['@type']).toBe('WebPage');
    expect(jsonLd.url).toBe(expectedCanonical);
    expect(jsonLd.image).toBe(expectedImage);
    expect(jsonLd.name).toBe('Pikachu (#0025) — PokeData');

    // Rich <noscript> fallback
    expect(html).toContain('<noscript id="pokemon-seo-noscript">');
    expect(html).toContain('<h1>Pikachu (#0025)</h1>');
    expect(html).toContain(`src="${expectedImage}"`);
    expect(html).toContain(`href="${SITE_ORIGIN}/pokedex"`);
    expect(html).toContain(`href="${PLAY_STORE_URL}"`);
  });

  it('formats dual-type descriptions for Bulbasaur (#1)', async () => {
    const response = await handlePokemonRequest(createMockContext('1'));
    const html = await response.text();
    expect(html).toContain('Tipos Grama / Veneno');
  });

  it('fetches alternate form metadata and types from PokéAPI when ID is outside base catalog', async () => {
    const fetchMock = vi.fn(async () =>
      new Response(
        JSON.stringify({
          id: 10034,
          name: 'charizard-mega-x',
          types: [
            { slot: 2, type: { name: 'dragon' } },
            { slot: 1, type: { name: 'fire' } },
          ],
        }),
        {
          status: 200,
          headers: { 'Content-Type': 'application/json' },
        },
      ),
    );

    const meta = await resolvePokemonMeta(10034, fetchMock, 1500);
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(meta).toEqual({
      name: 'Charizard Mega X',
      slug: 'charizard-mega-x',
      types: ['fire', 'dragon'],
    });

    const seo = buildPokemonSeoData(10034, meta);
    expect(seo.title).toBe('Charizard Mega X (#10034) — PokeData');
    expect(seo.description).toContain('Tipos Fogo / Dragão');
    expect(seo.imageUrl).toContain('/official-artwork/10034.png');
  });

  it('falls back gracefully to Pokémon #<id> when PokéAPI fails or times out', async () => {
    const timeoutFetch = vi.fn(
      (_url: string | URL | Request, init?: RequestInit) =>
        new Promise<Response>((_resolve, reject) => {
          init?.signal?.addEventListener('abort', () => {
            reject(new DOMException('The operation was aborted.', 'AbortError'));
          });
        }),
    );

    const timedOutMeta = await resolvePokemonMeta(10999, timeoutFetch, 25);
    expect(timedOutMeta).toEqual({
      name: 'Pokémon #10999',
      slug: 'pokemon-10999',
    });

    const errorFetch = vi.fn(async () => new Response('Server Error', { status: 500 }));
    const failedMeta = await resolvePokemonMeta(10998, errorFetch, 100);
    expect(failedMeta).toEqual({
      name: 'Pokémon #10998',
      slug: 'pokemon-10998',
    });
  });

  it.each(['abc', '0', '-1'])(
    'returns SPA index.html cleanly with COOP/COEP headers for invalid ID "%s"',
    async (invalidId) => {
      const context = createMockContext(invalidId);
      const response = await handlePokemonRequest(context);

      expect(response.status).toBe(200);
      expect(response.headers.get('Cross-Origin-Opener-Policy')).toBe('same-origin');
      expect(response.headers.get('Cross-Origin-Embedder-Policy')).toBe('credentialless');

      const html = await response.text();
      expect(html).toContain('<title>PokeData</title>');
      expect(html).not.toContain('id="pokemon-seo-jsonld"');
    },
  );

  it('follows a 308 Pages HTML normalization redirect when fetching /index.html', async () => {
    const context = {
      request: new Request(`${SITE_ORIGIN}/pokemon/25`),
      params: { id: '25' },
      env: {
        ASSETS: {
          fetch: vi.fn(async (input: Request | URL | string) => {
            const url = typeof input === 'string' ? input : input instanceof URL ? input.toString() : input.url;
            if (url.endsWith('/index.html')) {
              return new Response(null, { status: 308, headers: { Location: '/' } });
            }
            return new Response(BASE_INDEX_HTML, {
              status: 200,
              headers: { 'Content-Type': 'text/html; charset=utf-8' },
            });
          }),
        },
      },
    };

    const response = await handlePokemonRequest(context);
    expect(response.status).toBe(200);
    expect(await response.text()).toContain('<title>Pikachu (#0025) — PokeData</title>');
    expect(context.env.ASSETS.fetch).toHaveBeenCalledTimes(2);
  });

  it('escapes HTML and JSON-LD special characters safely', () => {
    const seo = buildPokemonSeoData(99999, {
      name: 'Test "</script><img src=x>',
      slug: 'test-xss',
    });
    const html = injectPokemonSeoHtml(BASE_INDEX_HTML, seo);
    expect(html).not.toContain('<img src=x>');
    expect(html).not.toContain('</script><img');
    expect(html).toContain('\\u003c/script\\u003e');
  });

  it('uses HTMLRewriter when available in the Workers runtime and preserves HEAD semantics', async () => {
    const registeredSelectors: string[] = [];
    const mockTransform = vi.fn((res: Response) => res);
    class MockHTMLRewriter {
      on(selector: string) {
        registeredSelectors.push(selector);
        return this;
      }
      transform(res: Response) {
        return mockTransform(res);
      }
    }

    const original = (globalThis as { HTMLRewriter?: unknown }).HTMLRewriter;
    (globalThis as { HTMLRewriter?: unknown }).HTMLRewriter = MockHTMLRewriter;
    try {
      const seo = buildPokemonSeoData(25, { name: 'Pikachu', slug: 'pikachu' });
      const baseRes = new Response(BASE_INDEX_HTML, {
        status: 200,
        headers: { 'Content-Type': 'text/html; charset=utf-8' },
      });
      const res = await transformPokemonHtmlResponse(baseRes, seo, true);
      expect(mockTransform).toHaveBeenCalledTimes(1);
      expect(registeredSelectors).toEqual(
        expect.arrayContaining([
          'title',
          'meta[name="description"]',
          'link[rel="canonical"]',
          'meta[property^="og:"]',
          'meta[name^="twitter:"]',
          'head',
          'body',
        ]),
      );
      expect(res.headers.get('Cross-Origin-Opener-Policy')).toBe('same-origin');
      expect(res.headers.get('Cross-Origin-Embedder-Policy')).toBe('credentialless');
    } finally {
      if (original === undefined) {
        delete (globalThis as { HTMLRewriter?: unknown }).HTMLRewriter;
      } else {
        (globalThis as { HTMLRewriter?: unknown }).HTMLRewriter = original;
      }
    }

    const headRes = await handlePokemonRequest(createMockContext('25'), { isHead: true });
    expect(headRes.status).toBe(200);
    expect(headRes.headers.get('Cross-Origin-Opener-Policy')).toBe('same-origin');
    expect(headRes.headers.get('Cross-Origin-Embedder-Policy')).toBe('credentialless');
    expect(await headRes.text()).toBe('');
  });
});

describe('functions/.well-known/assetlinks.json', () => {
  it('returns valid Digital Asset Links JSON matching web/.well-known/assetlinks.json', async () => {
    const response = getAssetLinks();
    expect(response.status).toBe(200);
    expect(response.headers.get('Content-Type')).toBe('application/json; charset=utf-8');
    expect(response.headers.get('Cache-Control')).toBe('public, max-age=3600');

    const body = (await response.json()) as Array<{
      relation: string[];
      target: {
        namespace: string;
        package_name: string;
        sha256_cert_fingerprints: string[];
      };
    }>;
    expect(Array.isArray(body)).toBe(true);
    expect(body[0]?.target?.package_name).toBe('com.kaiquesimao.pokedex');
    expect(body[0]?.target?.sha256_cert_fingerprints).toHaveLength(4);

    const staticFile = JSON.parse(
      readFileSync(resolve(REPO_ROOT, 'web/.well-known/assetlinks.json'), 'utf8'),
    );
    expect(body).toEqual(staticFile);
    expect(ASSETLINKS_PAYLOAD).toEqual(staticFile);
  });
});

describe('generated SEO assets', () => {
  it('web/sitemap.xml is well-formed XML with static routes and all 1,025 Pokémon URLs', () => {
    const xml = readFileSync(resolve(REPO_ROOT, 'web/sitemap.xml'), 'utf8');
    expect(xml.startsWith('<?xml version="1.0" encoding="UTF-8"?>')).toBe(true);
    expect(xml).toContain('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">');
    expect(xml.trim().endsWith('</urlset>')).toBe(true);

    const locMatches = [...xml.matchAll(/<loc>([^<]+)<\/loc>/g)].map((m) => m[1]);
    const locs = new Set(locMatches);

    for (const staticPath of [
      '/',
      '/pokedex',
      '/regions',
      '/game',
      '/leaderboard',
      '/profile/about',
      '/legal/terms',
      '/legal/privacy',
    ]) {
      expect(locs.has(`${SITE_ORIGIN}${staticPath}`)).toBe(true);
    }

    for (let id = 1; id <= 1025; id++) {
      expect(locs.has(`${SITE_ORIGIN}/pokemon/${id}`)).toBe(true);
    }

    expect(locMatches).toHaveLength(8 + 1025);
    expect(locs.size).toBe(locMatches.length);
  });

  it('web/robots.txt allows crawling and references the canonical sitemap', () => {
    const robots = readFileSync(resolve(REPO_ROOT, 'web/robots.txt'), 'utf8');
    expect(robots).toContain('User-agent: *');
    expect(robots).toContain('Allow: /');
    expect(robots).toContain(`Sitemap: ${SITE_ORIGIN}/sitemap.xml`);
  });

  it('web/icons/og-banner.png is a valid 1200x630 PNG image', () => {
    const buf = readFileSync(resolve(REPO_ROOT, 'web/icons/og-banner.png'));
    expect(buf.subarray(0, 8)).toEqual(Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]));
    expect(buf.readUInt32BE(16)).toBe(1200);
    expect(buf.readUInt32BE(20)).toBe(630);
    expect(BASE_INDEX_HTML).toContain('https://pokedata.kaique.site/icons/og-banner.png');
  });
});
