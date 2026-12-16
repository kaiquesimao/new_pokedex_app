# Internal setup

Operational notes for local development, secrets, CI/CD, signing, and deploy.
This file is intentionally **not** linked from the public README.

---

## Prerequisites

- Flutter SDK **3.50+** (stable, Dart 3.14)
- Firebase project with Authentication and Cloud Firestore
- Local secret files (not in git):
  - `dart_defines.json` — copy from [`dart_defines.example.json`](../dart_defines.example.json)
  - `android/app/google-services.json` — copy from [`android/app/google-services.example.json`](../android/app/google-services.example.json)

See [`lib/core/firebase/README.md`](../lib/core/firebase/README.md) for Firebase setup details.

`GAME_API_BASE_URL` configures the optional competitive game Worker API. It is
empty in the example configuration, which intentionally keeps competitive
remote calls disabled and lets the game run in local mode. Supply the Worker
base URL through `dart_defines.json` to enable authenticated competitive play.

## Run locally

Configs in [`.vscode/launch.json`](../.vscode/launch.json) pass
`--dart-define-from-file=dart_defines.json`. Prefer the named launch configs
over ad-hoc CLI when debugging in VS Code / Cursor.

| Launch config | Target | Notes |
|---------------|--------|--------|
| **pokedex_app** | device selecionado | Debug genérico (Android / web) |
| **Chrome JS :5000** | Chrome (JS) | Debug + hot reload; compile mais rápido |
| **Chrome Wasm debug :5000** | Chrome (Wasm) | Debug + Inspector + hot reload + multi-thread |
| **Chrome Wasm profile :5000** | Chrome (Wasm) | Performance (sem hot reload) |

```bash
flutter pub get
flutter run --dart-define-from-file=dart_defines.json
```

Web JS (port 5000):

```bash
flutter run -d chrome --web-port=5000 \
  --dart-define-from-file=dart_defines.json
```

Web Wasm (debug local; Chrome 119+):

```bash
flutter run -d chrome --web-port=5000 \
  --dart-define-from-file=dart_defines.json \
  --wasm
```

Guest browsing: on the welcome screen tap **Explorar sem conta** to use the Pokédex without logging in.

Widget Previews (Flutter 3.50, isolated UI without a full app run):

```bash
flutter widget-preview start
```

## Production builds

Always pass Firebase compile-time defines:

```bash
# Android (Play Store)
flutter build appbundle --release --dart-define-from-file=dart_defines.json

# Web (Wasm + JS fallback) — production: source maps for private symbolication
flutter build web --release --wasm --source-maps \
  --dart-define-from-file=dart_defines.json
# Do not upload *.map to public hosting (strip before Cloudflare Pages deploy).

# Web (Wasm) — staging / PR preview: readable Wasm stack traces (~47% larger)
flutter build web --release --wasm --no-strip-wasm \
  --dart-define-from-file=dart_defines.json
```

### Google Play — account deletion URL

`https://pokedata.kaique.site/#/legal/account-deletion`

Data Safety → account deletion link. Optional “delete data without deleting
account”: No.

Android release builds (CI) always use:

- Dart: `--obfuscate --split-debug-info=build/debug-info` (symbols uploaded as a
  private Actions artifact, **not** attached to the public GitHub Release)
- Android R8: `minifyEnabled` + `shrinkResources` with
  [`android/app/proguard-rules.pro`](../android/app/proguard-rules.pro)

Local equivalent:

```bash
flutter build appbundle --release \
  --dart-define-from-file=dart_defines.json \
  --obfuscate --split-debug-info=build/debug-info
```

### Android signing

1. Generate an upload keystore (keep a secure backup — never commit it):

   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Copy [`android/key.properties.example`](../android/key.properties.example) to
   `android/key.properties` (gitignored) and fill passwords / alias / `storeFile`.
3. Add **SHA-1** and **SHA-256** in Firebase Console for:
   - Play **app signing** key (Play Console → App signing)
   - **Upload** key (`./gradlew signingReport` or after first AAB upload)
4. Re-download `google-services.json`.

```bash
cd android && ./gradlew signingReport
```

**Application ID:** `com.kaiquesimao.pokedex`

Play Console uses **Play App Signing** (Google holds the distribution key). Your
local/CI `.jks` is only the **upload** key.

### Web auth

Web supports **email/password** Firebase Auth. Google Sign-In is **mobile only**
— Wasm multi-thread (COOP: same-origin + COEP: credentialless in
[web/_headers](../web/_headers)) is incompatible with Firebase Google Auth helpers.

| Setup | Wasm | Email/password | Google |
|-------|------|----------------|--------|
| Production (COOP/COEP) | ✅ multi-thread | ✅ | ❌ web / ✅ mobile |
| Local **Chrome Wasm debug/profile** (`--wasm`) | ✅ multi-thread | ✅ | ❌ web / ✅ mobile |

Mobile still uses google_sign_in + GoogleSignIn.authenticate.

FIREBASE_GOOGLE_WEB_CLIENT_ID remains required in dart_defines.json as
Android serverClientId.

### Crash reporting (Sentry)

Org/project: **kaique-projects** / **pokedata**
Dashboard: https://kaique-projects.sentry.io/projects/pokedata/

1. Put `SENTRY_DSN` in local `dart_defines.json` (gitignored) and in GitHub
   secret `DART_DEFINES_JSON` so production builds send events.
2. Optional upload of symbols/source maps: organization token with `org:ci`
   (GitHub secret `SENTRY_AUTH_TOKEN`; export locally before
   `dart run sentry_dart_plugin`).
3. Filter Issues by tags `app.platform` (`android` / `web`), `app.runtime`,
   `auth.session`, `app.locale`, `network.online`.
4. SDK is **off when `SENTRY_DSN` is empty** (quota-friendly). Debug builds
   with a DSN still enable Sentry so Help → bug report can be tested locally.
5. Rich capture (when enabled): Dio + Drift spans/breadcrumbs, GoRouter
   observer, masked screenshots (mobile), user feedback from Help, structured
   logs. Session Replay remains disabled.

### WebAssembly (multi-thread)

- `web/index.html` uses modern `flutter_bootstrap.js` (Flutter 3.22+).
- App/deps use `package:web` / `dart:js_interop` (no `dart:html` / `package:js`).
- CI builds with `--wasm` (JS fallback when WasmGC is missing).
- Production headers in [`web/_headers`](../web/_headers) enable
  `SharedArrayBuffer` (COOP + COEP) for multi-thread skwasm.
- `flutter run --wasm` enables cross-origin isolation locally by default.
- **Production CI:** `flutter build web --wasm --source-maps`, then upload
  `*.map` as a private Actions artifact (`web-source-maps-production-*`,
  30-day retention) and **delete maps before** Cloudflare Pages deploy
  (Flutter warning: public source maps expose symbols/paths).
- **PR preview CI:** `flutter build web --wasm --no-strip-wasm` so browser
  console stack traces keep Wasm function names (QA only; larger binary).
- Debug web: console log `flutter.web` reports `dart2wasm` vs `dart2js`
  via `bool.fromEnvironment('dart.tool.dart2wasm')`.
- Wasm dry-run warnings also appear on plain `flutter build web` (no
  `--wasm`) when deps import unsupported libraries (`dart:html`, etc.).

### Cloudflare zone (required for custom domain)

pokedata.kaique.site is served through your **kaique.site** zone. Keep
**Rocket Loader** and **Bot Fight Mode** off for this host — both break Flutter
on the custom domain (not on *.pages.dev).

## CI / CD

Dependabot: [`.github/dependabot.yml`](../.github/dependabot.yml).

### Web → Cloudflare Pages

[`.github/workflows/ci.yml`](../.github/workflows/ci.yml) (**CI Web**):

| Trigger | What runs |
|---------|-------------|
| Every push / PR | `flutter analyze` + `flutter test` |
| Every push / PR | Worker job: catalog/migrations validate + typecheck + vitest + dry-run |
| Push to `master` | `flutter build web --wasm --source-maps` → private map artifact → strip maps → deploy **production** → smoke checks |
| Push to `master` | Apply D1 migrations → deploy **guess-the-pokemon** Worker → API smoke |
| PR (same repo) | `flutter build web --wasm --no-strip-wasm` → Cloudflare **preview** (`pr-<number>`) → comment URL on the PR |

Production URLs:

- Web: **https://pokedata.kaique.site**
- Worker API: **https://guess-the-pokemon.kaique-workspace.workers.dev**

SPA deep links use [`web/_redirects`](../web/_redirects). Headers: [`web/_headers`](../web/_headers).
Web build artifacts are uploaded (7-day retention) for failed-deploy debugging.
Production source maps are a separate private artifact (30-day retention); they
are never deployed to Pages.

### Free-tier monitor

[`.github/workflows/free-tier-monitor.yml`](../.github/workflows/free-tier-monitor.yml):

| Trigger | What runs |
|---------|-------------|
| Every 6 hours + manual | GraphQL usage for Workers requests and D1 rows read/written |

Warns at ≥70% and fails the job at ≥85% of the Workers Free daily ceilings
(100k requests, 5M D1 rows read, 100k D1 rows written). Limits reset at 00:00 UTC.

### Android → Play Store (internal + open testing / beta)

[`.github/workflows/release-android.yml`](../.github/workflows/release-android.yml):

| Trigger | What runs |
|---------|-------------|
| Push to `master` that changes `version:` in `pubspec.yaml` | analyze → test → signed AAB + APK → upload AAB to **internal** and **beta** → attach APK/AAB on GitHub Release |
| Manual (`workflow_dispatch`) from `master` | Same; choose track(s) (`internal,beta` / `beta` / `internal` / `alpha`) and whether to upload |

**Do not tag from a PR branch.** GitHub Releases appear only after merge to
`master`: **Release Android** creates `vX.Y.Z` (if needed), publishes the
Release, attaches APK/AAB, and uploads the AAB to Play.
[`.github/workflows/github-release.yml`](../.github/workflows/github-release.yml)
refuses tags that are not yet on `master`.

**Preferred:** on the PR branch, add Play changelogs, then run the release
script (clean tree; bumps `pubspec.yaml`, commits, pushes — **no tag**), then
merge to `master`:

```powershell
# Working tree must be clean. Build number (+N) always increments.
.\scripts\release.ps1 patch   # 1.0.0+4 → 1.0.1+5
.\scripts\release.ps1 minor
.\scripts\release.ps1 major
.\scripts\release.ps1 patch -DryRun
```

```bash
# Git Bash / WSL / macOS / Linux
./scripts/release.sh patch
./scripts/release.sh minor --dry-run
```

The workflow reads `version:` from `pubspec.yaml` and builds with
`--build-name` / `--build-number` (`versionCode` must keep increasing on
every Play upload; current Play is `+4`).

**Release notes (required for upload):** add localized “what's new” text under
`store/google_play/<locale>/changelogs/<versionCode>.txt` (e.g.
`store/google_play/pt-BR/changelogs/15.txt` for `1.6.0+15`). The release
workflow stages these into the format expected by
`r0adkll/upload-google-play` and attaches them to the Play release. Upload
fails if no changelog exists for that `versionCode`.

Or: Actions → **Release Android** → Run workflow (upload optional for build-only).

### Android → Play Store (production promotion)

[`.github/workflows/promote-play-production.yml`](../.github/workflows/promote-play-production.yml) (**Promote Android to Play Production**) promotes an already-uploaded build (typically uploaded to `internal,beta` by **Release Android**) to the **`production`** track via [`scripts/promote_play_production.mjs`](../scripts/promote_play_production.mjs) without re-uploading a duplicate `versionCode`.

1. Wait for **Release Android** on `master` to finish uploading the target `versionCode`.
2. Go to Actions → **Promote Android to Play Production** → **Run workflow** (from `master`):
   - `version_code` (optional; defaults to the build number in `pubspec.yaml`)
   - `status`: `completed` (full rollout), `draft`, or `inProgress` (staged rollout with `user_fraction` between `0` and `1`)
3. The script validates and attaches localized `releaseNotes` from `store/google_play/<locale>/changelogs/<versionCode>.txt` (max 500 chars per locale) and commits the Play edit.

To (re)publish only the GitHub Releases entry for an existing tag: Actions →
**GitHub Release** → Run workflow (optional tag input; defaults to latest `v*`).

### GitHub Secrets

**Web (required):**

| Secret | Purpose |
|--------|---------|
| `DART_DEFINES_JSON` | Full contents of `dart_defines.json` (same shape as [`dart_defines.example.json`](../dart_defines.example.json)). Include `GAME_API_BASE_URL` = `https://guess-the-pokemon.kaique-workspace.workers.dev` for competitive mode. |
| `CLOUDFLARE_API_TOKEN` | Cloudflare API token with **Account → Cloudflare Pages → Edit**, **Account → Workers Scripts → Edit**, **Account → D1 → Edit**, and **Account → Account Analytics → Read** |
| `CLOUDFLARE_ACCOUNT_ID` | Cloudflare account ID |

**Android release (required for `release-android.yml`):**

| Secret | Purpose |
|--------|---------|
| `DART_DEFINES_JSON` | Same as web |
| `GOOGLE_SERVICES_JSON` | Full contents of `android/app/google-services.json` |
| `KEYSTORE_BASE64` | Base64 of `android/upload-keystore.jks` |
| `KEYSTORE_PASSWORD` | Keystore store password |
| `KEY_PASSWORD` | Key password (often same as store) |
| `KEY_ALIAS` | Key alias (e.g. `upload`) |
| `PLAY_SERVICE_ACCOUNT_JSON` | Play Console API service account JSON |
| `SENTRY_AUTH_TOKEN` (optional) | Organization token (`org:ci`) for `sentry_dart_plugin` symbol/source-map uploads |

Encode the keystore (PowerShell):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\upload-keystore.jks")) |
  Set-Clipboard
```

Optional:

| Secret | Purpose |
|--------|---------|
| `CLOUDFLARE_PROJECT_NAME` | Pages project name (default: `pokedata`) |

Do **not** commit `dart_defines.json`, `google-services.json`, keystores, or API keys.

### One-time setup (manual)

**Web**

1. **Cloudflare Pages:** create a project (name `pokedata` unless you set
   `CLOUDFLARE_PROJECT_NAME`). Direct Upload / Wrangler is enough — GitHub
   Actions owns the build; you do not need a second Pages Git integration.
2. **Custom domain:** attach `pokedata.kaique.site` to that Pages project
   (Cloudflare Dashboard → Pages → Custom domains). DNS: CNAME `pokedata` →
   `pokedata-5fq.pages.dev` (proxied). This is **Pages**, not a Worker route
   (Workers are for apps like a portfolio Worker — Flutter web stays on Pages).
3. **GitHub Secrets:** add the web secrets above
   (Settings → Secrets and variables → Actions).
4. **GitHub Environment:** create Environment `production`
   (Settings → Environments). Optional: add required reviewers for deploy.
   Repo secrets still work; moving secrets into the environment is optional.
5. **Firebase Auth:** add `pokedata.kaique.site` under
   Authentication → Settings → Authorized domains.
   PR preview URLs (`*.pages.dev`) also need the Pages domain(s) if you test
   Google Sign-In on previews — add those hostnames as needed.

**Android / Play**

1. Upload at least one AAB manually (Internal testing) so the package exists
   and Play App Signing is active.
2. Google Cloud → enable **Google Play Android Developer API** → create a
   **service account** (no GCP roles) → JSON key → invite that email in
   Play Console → Users and permissions (release access to this app).
3. Add the Android secrets above in GitHub.
4. Firebase: SHA-1/SHA-256 of app signing + upload keys (see Android signing).

## Verify

```bash
flutter analyze
flutter test
```

## Version

App version lives in [`pubspec.yaml`](../pubspec.yaml) (`version: x.y.z+build`) and is
shown in Profile via `package_info_plus`. For releases, prefer
[`scripts/release.ps1`](../scripts/release.ps1) or [`scripts/release.sh`](../scripts/release.sh)
instead of editing by hand.
