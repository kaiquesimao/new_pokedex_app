---
name: release-pokedex-pr
description: Step-by-step release, changelog, version bump, commit, and English PR workflow for PokeData using assets/changelogs/releases.json and scripts/sync_play_changelogs.dart.
---

# Releasing and Opening a PokeData PR

Use this runbook whenever shipping user-facing or production changes (features, fixes, observability, or CI changes that affect releases). Skip only for pure docs/chore PRs that must not trigger a store build (ask if unclear).

- Use **`patch`** for regular feature/fix PRs.
- Use **`minor`** for Play production consolidation releases (ask if unclear).
- **Never create or push a `v*` tag from a PR branch.** Tagging, GitHub Release creation (APK/AAB), and Play Store upload run automatically on `master` after merge via `Release Android`.

## Step 1 — Add the new release entry to `assets/changelogs/releases.json`

Prepend the next release as the **first** object in `releases` (sorted strictly descending by unique `versionCode`), matching the next `version` and `versionCode` (`+N`) from `pubspec.yaml`:

```json
{
  "version": "1.7.6",
  "versionCode": 39,
  "date": "2026-12-24",
  "notes": {
    "pt": [
      "Descrição amigável da novidade ou correção para o usuário final"
    ],
    "en": [
      "User-friendly description of the feature or fix for end users"
    ]
  }
}
```

Rules for changelog copy:
- Write **strictly for end users** — **never** include internal or sensitive details (no Sentry, Firebase/Firestore, Drift/SQLite, Flutter/AGP/JDK versions, CI, CORS, AD_ID, obfuscation, or secrets).
- Both `pt` and `en` must be non-empty arrays of non-empty strings.
- Each locale's formatted bullet list (`• line1\n• line2`) must be **≤ 500 characters** (Google Play listing limit).
- Do not hardcode the latest version string in unit tests (`test/features/whats_new/data/whats_new_changelog_loader_test.dart` validates format and `versionCode` ordering instead).
- Always write UTF-8 **without BOM** so Portuguese accents and `•` bullets stay intact.

## Step 2 — Verify locally

Run these before committing:

```powershell
# Only if lib/l10n/*.arb changed
flutter gen-l10n

flutter analyze
flutter test
```

Both `flutter analyze` (`No issues found!`) and `flutter test` (0 failures) must pass.

## Step 3 — Commit feature changes in English

Make sure you are on a feature/fix branch created from `master` (never commit directly to `master`). Keep commit messages in English per `.cursor/rules/pr-in-english.mdc`:

```powershell
git add -A
git commit -m "feat(scope): short English summary"
```

The working tree must be **clean** before running the release script.

## Step 4 — Sync Play changelogs, bump version, and push (no `v*` tag)

### Primary command

- **Windows (PowerShell):**
  ```powershell
  .\scripts\release.ps1 patch
  ```
- **Linux / macOS (Bash):**
  ```bash
  ./scripts/release.sh patch
  ```

Both scripts automatically:
1. Run `dart run scripts/sync_play_changelogs.dart --version-code <N>` to generate and validate:
   - `store/google_play/pt-BR/changelogs/<N>.txt`
   - `store/google_play/en-US/changelogs/<N>.txt`
2. Bump `version: X.Y.Z+N` in `pubspec.yaml`.
3. Commit `pubspec.yaml` and both `<N>.txt` files as `chore: bump version to X.Y.Z+N`.
4. Push the current branch with `git push -u origin HEAD` (no tag).

Use `-DryRun` (PowerShell) or `--dry-run` (Bash) to preview and validate without modifying files.

### Windows fallback (if PowerShell `ExecutionPolicy` blocks `.ps1`)

Run the exact same steps directly without changing execution policy:

```powershell
dart run scripts/sync_play_changelogs.dart --version-code <N>
dart run scripts/sync_play_changelogs.dart --version-code <N> --check
# Update version: X.Y.Z+N in pubspec.yaml (UTF-8 without BOM)
git add pubspec.yaml store/google_play/en-US/changelogs/<N>.txt store/google_play/pt-BR/changelogs/<N>.txt
git commit -m "chore: bump version to X.Y.Z+N"
git push -u origin HEAD
```

Note: the repository pre-push hook runs `flutter analyze` and `flutter test` before pushing.

## Step 5 — Open the Pull Request in English

Always write the PR title, body (`## Summary` and `## Test plan`), and review replies in **English** (per `.cursor/rules/pr-in-english.mdc`), even if the chat is in another language:

```powershell
gh pr create --base master --head <branch> --title "feat(scope): short English title" --body-file <path-to-body.md>
```

## After merge to `master`

The `Release Android` workflow on `master`:
- Detects the changed `version:` in `pubspec.yaml`.
- Creates tag `vX.Y.Z` and publishes the GitHub Release with APK/AAB and release notes.
- Uploads the signed AAB + staged `store/google_play/<locale>/changelogs/<N>.txt` notes to Google Play (`internal,beta` by default).
