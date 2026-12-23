# Deep Links & App Links

PokeData supports external navigation through verified Android App Links, clean web URLs, and a custom URI scheme (`pokedata://`).

Canonical web origin: `https://pokedata.kaique.site`

## Supported Paths

| Path | Internal Destination | Guest Access | Notes |
| --- | --- | --- | --- |
| `/` | `/pokedex` | After onboarding & terms | Root web/App Link entry |
| `/pokedex` | `/pokedex` | Yes | National Pokédex tab |
| `/pokemon/:id` | `/pokemon/:id` | Yes | Positive integer IDs only; invalid IDs (e.g. `abc`, `0`, `-1`) redirect to `/pokedex` |
| `/regions` | `/regions` | Yes | Regions list tab |
| `/regions/:name` | `/regions/:name` | Yes | Regional Pokédex page |
| `/game` | `/game` | Yes | Guess the Pokémon tab |
| `/leaderboard` | `/leaderboard` | Yes | Ranking screen |
| `/favorites` | `/favorites` | Yes (tab shows sign-in CTA) | Favorites tab |
| `/profile` | `/profile` | Yes | Profile tab |
| `/profile/about` | `/profile/about` | Yes | About & support screen |
| `/profile/help` | `/profile/help` | Yes | Help screen |
| `/profile/terms` | `/legal/terms` | Yes | Alias redirect |
| `/profile/privacy` | `/legal/privacy` | Yes | Alias redirect |
| `/support` | `/profile/about` | Yes | Alias redirect |
| `/donate` | `/profile/about` | Yes | Alias redirect |
| `/legal/terms` | `/legal/terms` | Always (bypasses onboarding) | Legal document |
| `/legal/privacy` | `/legal/privacy` | Always (bypasses onboarding) | Legal document |
| `/legal/account-deletion` | `/legal/account-deletion` | Always (bypasses onboarding) | Legal document |
| `/profile/account` | `/profile/account` | Authenticated only | Diverts guests to `/welcome`, resumes after sign-in |

## Custom Scheme (`pokedata://`)

Both host-style and triple-slash URIs are normalized by `AppDeepLinks.normalizeExternalUri`:

- `pokedata://pokemon/25` → `/pokemon/25`
- `pokedata:///pokemon/25` → `/pokemon/25`
- `pokedata://game` → `/game`
- `pokedata://pokedex` → `/pokedex`
- `pokedata://regions/kanto` → `/regions/kanto`
- `pokedata://favorites` → `/favorites`
- `pokedata://profile` → `/profile`
- `pokedata://leaderboard` → `/leaderboard`
- `pokedata://support` → `/profile/about`
- `pokedata://donate` → `/profile/about`

## Cold-Start Onboarding & Pending Deep Links

When a user opens a deep link before completing onboarding or accepting legal terms (or before signing in for auth-only routes like `/profile/account`), `pendingDeepLinkProvider` captures the normalized target path while `resolveAuthRedirect` routes them through `/onboarding` or `/welcome`. Once onboarding/terms/sign-in are satisfied, the router redirects to the captured destination and clears it.

Detail and secondary routes use `popOrGoHome(context)` so tapping Back after a cold-start deep link (when `canPop()` is `false`) navigates cleanly to `/pokedex` instead of closing the app.

## Clean Web URLs & Legacy Hash Redirect

- Flutter Web uses `usePathUrlStrategy()` via conditional exports in `lib/core/router/url_strategy.dart` (`dart.library.js_interop` for Wasm compatibility).
- `web/index.html` includes an inline script in `<head>` that rewrites legacy hash URLs (`#/...`, e.g. `https://pokedata.kaique.site/#/legal/account-deletion`) to clean path URLs with `window.history.replaceState` before Flutter boots.
- `web/_redirects` serves `index.html` for all paths so direct visits and refreshes resolve inside `go_router`.

## Android App Links Verification

Digital Asset Links are published at:
`https://pokedata.kaique.site/.well-known/assetlinks.json`

`web/_headers` explicitly sets `Content-Type: application/json` and `Cache-Control: public, max-age=3600` for `/.well-known/assetlinks.json` while keeping COOP/COEP headers for `/*`.

Verify on a connected Android device with `adb`:

```bash
# Inspect verification status
adb shell pm get-app-links com.kaiquesimao.pokedex

# Force re-verification if needed
adb shell pm verify-app-links --re-verify com.kaiquesimao.pokedex

# Test an App Link intent
adb shell am start -a android.intent.action.VIEW \
  -c android.intent.category.BROWSABLE \
  -d "https://pokedata.kaique.site/pokemon/25" \
  com.kaiquesimao.pokedex

# Test the custom scheme
adb shell am start -a android.intent.action.VIEW \
  -c android.intent.category.BROWSABLE \
  -d "pokedata://pokemon/25" \
  com.kaiquesimao.pokedex
```

## iOS Universal Links (Deferred)

iOS Universal Links (`apple-app-site-association`, Associated Domains entitlement, and custom URL scheme in `Info.plist`) are deferred to **POK-43**.
