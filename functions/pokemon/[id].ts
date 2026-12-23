import pokemonMetaData from '../_data/pokemon_meta.json';

export const SITE_ORIGIN = 'https://pokedata.kaique.site';
export const SITE_NAME = 'PokeData';
export const PLAY_STORE_URL =
  'https://play.google.com/store/apps/details?id=com.kaiquesimao.pokedex';
export const POKEAPI_TIMEOUT_MS = 1500;

export const COOP_COEP_HEADERS: Record<string, string> = {
  'Cross-Origin-Opener-Policy': 'same-origin',
  'Cross-Origin-Embedder-Policy': 'credentialless',
};

export interface PokemonMetaEntry {
  name: string;
  slug: string;
  types?: string[];
}

export const TYPE_LABELS_PT: Record<string, string> = {
  normal: 'Normal',
  fighting: 'Lutador',
  flying: 'Voador',
  poison: 'Veneno',
  ground: 'Terra',
  rock: 'Pedra',
  bug: 'Inseto',
  ghost: 'Fantasma',
  steel: 'Aço',
  fire: 'Fogo',
  water: 'Água',
  grass: 'Grama',
  electric: 'Elétrico',
  psychic: 'Psíquico',
  ice: 'Gelo',
  dragon: 'Dragão',
  dark: 'Sombrio',
  fairy: 'Fada',
};

export function formatPokemonTypesPt(types?: string[]): string | null {
  if (!types || types.length === 0) return null;
  const labels = types
    .map((raw) => TYPE_LABELS_PT[raw.toLowerCase()] ?? formatDisplayNameFromSlug(raw))
    .filter(Boolean);
  if (labels.length === 0) return null;
  const prefix = labels.length === 1 ? 'Tipo' : 'Tipos';
  return `${prefix} ${labels.join(' / ')}`;
}

export interface PokemonSeoData {
  id: number;
  name: string;
  slug: string;
  formattedId: string;
  title: string;
  description: string;
  canonicalUrl: string;
  imageUrl: string;
  imageAlt: string;
}

export interface PagesEnv {
  ASSETS: {
    fetch(input: Request | URL | string): Promise<Response>;
  };
}

export interface PagesContext<E = PagesEnv> {
  request: Request;
  env: E;
  params: Record<string, string | string[] | undefined>;
}

const POKEMON_META_MAP = pokemonMetaData as Record<string, PokemonMetaEntry>;

export function parsePokemonId(rawParam: string | string[] | undefined): number | null {
  const raw = Array.isArray(rawParam) ? rawParam[0] : rawParam;
  if (typeof raw !== 'string') return null;
  const trimmed = raw.trim();
  if (!/^\d+$/.test(trimmed)) return null;
  const id = Number(trimmed);
  if (!Number.isSafeInteger(id) || id <= 0) return null;
  return id;
}

export function formatPokemonId(id: number): string {
  return id < 10000 ? `#${String(id).padStart(4, '0')}` : `#${id}`;
}

export function formatDisplayNameFromSlug(slug: string): string {
  return slug
    .split(/[-_\s]+/)
    .filter(Boolean)
    .map((part) => part.charAt(0).toUpperCase() + part.slice(1))
    .join(' ');
}

export function escapeHtml(value: string): string {
  return value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}

export function escapeJsonLd(value: unknown): string {
  return JSON.stringify(value)
    .replaceAll('<', '\\u003c')
    .replaceAll('>', '\\u003e')
    .replaceAll('&', '\\u0026');
}

export async function resolvePokemonMeta(
  id: number,
  fetchImpl: typeof fetch = fetch,
  timeoutMs: number = POKEAPI_TIMEOUT_MS,
): Promise<PokemonMetaEntry> {
  const key = String(id);
  const local = POKEMON_META_MAP[key];
  if (local && local.name) {
    return local;
  }

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);

  try {
    const response = await fetchImpl(`https://pokeapi.co/api/v2/pokemon/${id}`, {
      headers: {
        Accept: 'application/json',
        'User-Agent': 'PokeData-Web-SEO/1.0',
      },
      signal: controller.signal,
    });

    if (!response.ok) {
      return { name: `Pokémon #${id}`, slug: `pokemon-${id}` };
    }

    const payload = (await response.json()) as {
      name?: unknown;
      types?: Array<{ slot?: unknown; type?: { name?: unknown } }>;
    };
    if (typeof payload?.name === 'string' && payload.name.trim().length > 0) {
      const slug = payload.name.trim().toLowerCase();
      const types = Array.isArray(payload.types)
        ? [...payload.types]
            .sort((a, b) => Number(a.slot ?? 99) - Number(b.slot ?? 99))
            .map((item) => (typeof item?.type?.name === 'string' ? item.type.name.trim().toLowerCase() : ''))
            .filter(Boolean)
        : undefined;
      return {
        name: formatDisplayNameFromSlug(slug),
        slug,
        ...(types && types.length > 0 ? { types } : {}),
      };
    }
  } catch {
    // Graceful fallback on network error, invalid JSON, or timeout.
  } finally {
    clearTimeout(timer);
  }

  return { name: `Pokémon #${id}`, slug: `pokemon-${id}` };
}

export function buildPokemonSeoData(id: number, meta: PokemonMetaEntry): PokemonSeoData {
  const formattedId = formatPokemonId(id);
  const title = `${meta.name} (${formattedId}) — ${SITE_NAME}`;
  const typesLabel = formatPokemonTypesPt(meta.types);
  const description = typesLabel
    ? `${meta.name} (${formattedId}) · ${typesLabel} — Veja stats, fraquezas, evoluções e muito mais no ${SITE_NAME}.`
    : `Veja estatísticas, tipos, habilidades, evoluções e muito mais sobre ${meta.name} (${formattedId}) na Pokédex do ${SITE_NAME}.`;
  const canonicalUrl = `${SITE_ORIGIN}/pokemon/${id}`;
  const imageUrl = `https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/${id}.png`;
  const imageAlt = `Arte oficial de ${meta.name} (${formattedId})`;

  return {
    id,
    name: meta.name,
    slug: meta.slug,
    formattedId,
    title,
    description,
    canonicalUrl,
    imageUrl,
    imageAlt,
  };
}

export function buildJsonLd(seo: PokemonSeoData): Record<string, unknown> {
  return {
    '@context': 'https://schema.org',
    '@type': 'WebPage',
    name: seo.title,
    description: seo.description,
    url: seo.canonicalUrl,
    image: seo.imageUrl,
    isPartOf: {
      '@type': 'WebSite',
      name: SITE_NAME,
      url: SITE_ORIGIN,
    },
  };
}

export function buildSeoHeadTagsHtml(seo: PokemonSeoData): string {
  const desc = escapeHtml(seo.description);
  const title = escapeHtml(seo.title);
  const canonical = escapeHtml(seo.canonicalUrl);
  const image = escapeHtml(seo.imageUrl);
  const imageAlt = escapeHtml(seo.imageAlt);
  const jsonLd = escapeJsonLd(buildJsonLd(seo));

  return [
    `<meta name="description" content="${desc}">`,
    `<link rel="canonical" href="${canonical}">`,
    `<meta property="og:type" content="website">`,
    `<meta property="og:site_name" content="${SITE_NAME}">`,
    `<meta property="og:title" content="${title}">`,
    `<meta property="og:description" content="${desc}">`,
    `<meta property="og:url" content="${canonical}">`,
    `<meta property="og:image" content="${image}">`,
    `<meta property="og:image:alt" content="${imageAlt}">`,
    `<meta name="twitter:card" content="summary_large_image">`,
    `<meta name="twitter:title" content="${title}">`,
    `<meta name="twitter:description" content="${desc}">`,
    `<meta name="twitter:image" content="${image}">`,
    `<script id="pokemon-seo-jsonld" type="application/ld+json">${jsonLd}</script>`,
  ].join('\n  ');
}

export function buildNoscriptFallbackHtml(seo: PokemonSeoData): string {
  const name = escapeHtml(seo.name);
  const formattedId = escapeHtml(seo.formattedId);
  const desc = escapeHtml(seo.description);
  const image = escapeHtml(seo.imageUrl);
  const imageAlt = escapeHtml(seo.imageAlt);

  return (
    `<noscript id="pokemon-seo-noscript">` +
    `<main style="font-family:system-ui,sans-serif;max-width:640px;margin:0 auto;padding:24px;color:#fff;background:#0D1B2A;">` +
    `<h1>${name} (${formattedId})</h1>` +
    `<img src="${image}" alt="${imageAlt}" width="256" height="256">` +
    `<p>${desc}</p>` +
    `<p><a href="${SITE_ORIGIN}/pokedex" style="color:#64B5F6;">Explorar a Pokédex no ${SITE_NAME}</a></p>` +
    `<p><a href="${PLAY_STORE_URL}" style="color:#64B5F6;">Baixar ${SITE_NAME} no Google Play</a></p>` +
    `</main>` +
    `</noscript>`
  );
}

/**
 * Pure HTML transform fallback for non-Workers environments (e.g., Node/Vitest).
 * Emits the exact same tags and markup as the HTMLRewriter transform path.
 */
export function injectPokemonSeoHtml(html: string, seo: PokemonSeoData): string {
  const titleEscaped = escapeHtml(seo.title);
  const headTags = buildSeoHeadTagsHtml(seo);
  const noscriptHtml = buildNoscriptFallbackHtml(seo);

  let output = html;

  // Replace or inject <title>.
  if (/<title\b[^>]*>[\s\S]*?<\/title>/i.test(output)) {
    output = output.replace(
      /<title\b[^>]*>[\s\S]*?<\/title>/i,
      `<title>${titleEscaped}</title>`,
    );
  }

  // Strip existing SEO tags that will be replaced for this Pokémon route.
  output = output
    .replace(/<meta\b[^>]*\bname=["']description["'][^>]*>\s*/gi, '')
    .replace(/<link\b[^>]*\brel=["']canonical["'][^>]*>\s*/gi, '')
    .replace(/<meta\b[^>]*\bproperty=["']og:[^"']+["'][^>]*>\s*/gi, '')
    .replace(/<meta\b[^>]*\bname=["']twitter:[^"']+["'][^>]*>\s*/gi, '')
    .replace(
      /<script\b[^>]*\bid=["']pokemon-seo-jsonld["'][^>]*>[\s\S]*?<\/script>\s*/gi,
      '',
    )
    .replace(
      /<noscript\b[^>]*\bid=["']pokemon-seo-noscript["'][^>]*>[\s\S]*?<\/noscript>\s*/gi,
      '',
    );

  // Inject new head tags right before </head>.
  output = output.replace(/<\/head>/i, `  ${headTags}\n</head>`);

  // Inject noscript fallback right before </body>.
  output = output.replace(/<\/body>/i, `  ${noscriptHtml}\n</body>`);

  return output;
}

export function applyCoopCoepHeaders(sourceHeaders?: HeadersInit): Headers {
  const headers = new Headers(sourceHeaders);
  headers.set('Content-Type', 'text/html; charset=utf-8');
  headers.set('Cross-Origin-Opener-Policy', COOP_COEP_HEADERS['Cross-Origin-Opener-Policy']);
  headers.set('Cross-Origin-Embedder-Policy', COOP_COEP_HEADERS['Cross-Origin-Embedder-Policy']);
  return headers;
}

export async function transformPokemonHtmlResponse(
  baseResponse: Response,
  seo: PokemonSeoData,
  useHtmlRewriter: boolean = typeof HTMLRewriter !== 'undefined',
): Promise<Response> {
  const headers = applyCoopCoepHeaders(baseResponse.headers);
  // HTML length changes after injection.
  headers.delete('content-length');
  headers.delete('content-encoding');
  headers.delete('etag');

  if (useHtmlRewriter && typeof HTMLRewriter !== 'undefined') {
    const headTags = buildSeoHeadTagsHtml(seo);
    const noscriptHtml = buildNoscriptFallbackHtml(seo);

    const rewriter = new HTMLRewriter()
      .on('title', {
        element(el) {
          el.setInnerContent(seo.title);
        },
      })
      .on('meta[name="description"]', {
        element(el) {
          el.remove();
        },
      })
      .on('link[rel="canonical"]', {
        element(el) {
          el.remove();
        },
      })
      .on('meta[property^="og:"]', {
        element(el) {
          el.remove();
        },
      })
      .on('meta[name^="twitter:"]', {
        element(el) {
          el.remove();
        },
      })
      .on('script#pokemon-seo-jsonld', {
        element(el) {
          el.remove();
        },
      })
      .on('noscript#pokemon-seo-noscript', {
        element(el) {
          el.remove();
        },
      })
      .on('head', {
        element(el) {
          el.append(`\n  ${headTags}\n`, { html: true });
        },
      })
      .on('body', {
        element(el) {
          el.append(`\n  ${noscriptHtml}\n`, { html: true });
        },
      });

    const transformed = rewriter.transform(baseResponse);
    return new Response(transformed.body, {
      status: baseResponse.status,
      statusText: baseResponse.statusText,
      headers,
    });
  }

  const rawHtml = await baseResponse.text();
  const injectedHtml = injectPokemonSeoHtml(rawHtml, seo);
  return new Response(injectedHtml, {
    status: baseResponse.status,
    statusText: baseResponse.statusText,
    headers,
  });
}

async function fetchSpaIndexResponse(context: PagesContext): Promise<Response> {
  const indexUrl = new URL('/index.html', context.request.url);
  let response = await context.env.ASSETS.fetch(new Request(indexUrl.toString()));

  // Cloudflare Pages may issue a 308 redirect from /index.html to / due to HTML handling.
  if (response.status >= 300 && response.status < 400) {
    const location = response.headers.get('location');
    if (location) {
      const redirectedUrl = new URL(location, context.request.url);
      response = await context.env.ASSETS.fetch(new Request(redirectedUrl.toString()));
    }
  }

  return response;
}

export async function handlePokemonRequest(
  context: PagesContext,
  options?: { fetchImpl?: typeof fetch; timeoutMs?: number; isHead?: boolean },
): Promise<Response> {
  const indexResponse = await fetchSpaIndexResponse(context);

  const id = parsePokemonId(context.params.id);
  if (id === null) {
    const fallbackHeaders = applyCoopCoepHeaders(indexResponse.headers);
    return new Response(options?.isHead ? null : indexResponse.body, {
      status: indexResponse.status,
      statusText: indexResponse.statusText,
      headers: fallbackHeaders,
    });
  }

  const meta = await resolvePokemonMeta(id, options?.fetchImpl, options?.timeoutMs);
  const seo = buildPokemonSeoData(id, meta);
  const response = await transformPokemonHtmlResponse(indexResponse, seo);

  if (options?.isHead) {
    return new Response(null, {
      status: response.status,
      statusText: response.statusText,
      headers: response.headers,
    });
  }

  return response;
}

export const onRequestGet = (context: PagesContext): Promise<Response> =>
  handlePokemonRequest(context);

export const onRequestHead = (context: PagesContext): Promise<Response> =>
  handlePokemonRequest(context, { isHead: true });
