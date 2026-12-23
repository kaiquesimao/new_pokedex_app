# Web SEO & Shareable Pokémon Pages

PokeData serves shareable, preview-friendly web pages on `https://pokedata.kaique.site` using **Cloudflare Pages Functions** (`HTMLRewriter` edge metadata injection) plus static discovery files (`sitemap.xml` and `robots.txt`).

## Architecture

```
Request: GET /pokemon/25
  │
  ▼
Cloudflare Pages Function: functions/pokemon/[id].ts
  ├─ Validates numeric positive integer ID (invalid IDs → SPA index.html fallback)
  ├─ Looks up species in bundled functions/_data/pokemon_meta.json (1,025 base species)
  │    └─ Alternate forms (> 1025 / missing): 1.5s-timeout fetch to PokéAPI
  │         └─ Failure/timeout fallback: "Pokémon #<id>"
  ├─ Fetches SPA shell (/index.html, following any Pages 308 redirect to /)
  ├─ Transforms HTML via HTMLRewriter:
  │    ├─ <title>: "Pikachu (#0025) — PokeData"
  │    ├─ <meta name="description"> & <link rel="canonical">
  │    ├─ Open Graph (og:type, og:site_name, og:title, og:description, og:url, og:image, og:image:alt)
  │    ├─ Twitter Card (twitter:card, twitter:title, twitter:description, twitter:image)
  │    ├─ JSON-LD <script type="application/ld+json"> (schema.org WebPage)
  │    └─ <noscript> rich fallback inside <body> with name, number, artwork, Pokédex & Google Play links
  └─ Preserves COOP/COEP headers for multi-thread Flutter Wasm:
       Cross-Origin-Opener-Policy: same-origin
       Cross-Origin-Embedder-Policy: credentialless
```

### Static Assets & Defaults

- **`web/index.html`**: default Open Graph, Twitter Card, description, and canonical meta tags for root and non-Pokémon routes, using `https://pokedata.kaique.site/icons/Icon-512.png`. Preserves the `legacy-hash-url-redirect` script so old `#/...` links rewrite cleanly before Flutter boots.
- **`web/sitemap.xml`**: static routes (`/`, `/pokedex`, `/regions`, `/game`, `/leaderboard`, `/profile/about`, `/legal/terms`, `/legal/privacy`) plus all 1,025 `https://pokedata.kaique.site/pokemon/:id` URLs.
- **`web/robots.txt`**: allows crawling and declares `Sitemap: https://pokedata.kaique.site/sitemap.xml`.
- **`functions/.well-known/assetlinks.json.ts`**: serves Android Digital Asset Links with `Content-Type: application/json; charset=utf-8` and `Cache-Control: public, max-age=3600` even if `flutter build web` skips dotfiles. CI also copies `web/.well-known/assetlinks.json` into `build/web/.well-known/assetlinks.json` if missing.

## Regenerating SEO Assets

Whenever `assets/game/catalog-v1.json` is updated (e.g., a new generation of Pokémon is added), regenerate and commit the derived files:

```bash
node scripts/generate_seo_assets.mjs
```

This deterministically rewrites:

1. `functions/_data/pokemon_meta.json`
2. `web/sitemap.xml`
3. `web/robots.txt`

## Local Verification (Functions)

```bash
cd functions
npm ci
npm run ci   # runs tsc --noEmit and vitest run
```

CI runs this in the `pages-functions` job on every PR and push to `master`, and both `deploy-web` and `deploy-preview` depend on it.

## Alignment with Deep Links & Sharing

- **Android App Links (`POK-44`)**: documented in [DEEP_LINKS.md](DEEP_LINKS.md). Both `web/.well-known/assetlinks.json` and `functions/.well-known/assetlinks.json.ts` expose the exact same four SHA-256 certificate fingerprints for `com.kaiquesimao.pokedex`. The `functions/tests/pokemon_og.test.ts` suite asserts they stay in sync.
- **Share Links (`POK-45`)**: sharing a Pokémon from the app generates `https://pokedata.kaique.site/pokemon/:id`. On Android with verified App Links it opens directly in the app; in browsers and social crawlers it hits the edge Function for instant rich link previews and boots the clean Flutter Web route via `usePathUrlStrategy()`.
- **Wasm multi-threading**: Cloudflare Pages `_headers` rules do not apply to responses returned by Pages Functions, so `functions/pokemon/[id].ts` explicitly sets `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: credentialless` on every `/pokemon/:id` response (including invalid-ID fallbacks).

## Flutter Web SPA Limitations

Flutter Web renders its UI into a `<canvas>` (CanvasKit / Skwasm) after downloading and initializing the Dart/Wasm runtime. This carries inherent SEO trade-offs:

- **Client-side rendering**: full interactive UI content (stats tables, move lists, evolution chains, localized UI strings) is not present in the initial HTML payload.
- **JS/Wasm boot cost for crawlers**: social link scrapers (WhatsApp, Discord, X/Twitter, Slack, Telegram, LinkedIn) do **not** execute JS or Wasm at all, and search engine crawlers budget limited rendering time for heavy SPAs.
- **Why full SSR is out of scope**: Flutter has no native server-side HTML rendering pipeline. Maintaining a parallel server-rendered web frontend (e.g., Astro/Next.js) solely for detail pages would duplicate UI, theming, and data logic.
- **What this setup covers**: edge `HTMLRewriter` injection ensures every `/pokemon/:id` URL produces accurate social previews, canonical URLs, JSON-LD metadata, and a meaningful `<noscript>` fallback, while `sitemap.xml` and `robots.txt` handle crawl discovery with zero runtime cost for the app itself.
