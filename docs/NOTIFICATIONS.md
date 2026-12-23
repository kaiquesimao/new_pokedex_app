# Local Notifications (`POK-42`)

PokeData uses **local scheduled notifications** (`flutter_local_notifications` + `timezone`) for its MVP engagement reminders. Remote push notifications via Firebase Cloud Messaging (FCM) are deferred to Phase 2 (**POK-69**).

## Why local notifications first?
- Zero server/token infrastructure required for MVP.
- Works offline once scheduled.
- Respects Android 12+/14+ battery rules using `AndroidScheduleMode.inexactAllowWhileIdle` (no `SCHEDULE_EXACT_ALARM` permission needed).
- Strictly isolated behind `if (dart.library.io)` conditional imports so Flutter Web / Wasm builds never touch `dart:io` or native notification plugins.

## Split Weekly Caps & Anti-Spam Policy
To avoid breaking daily game streaks while still preventing spam, caps are split:

- **Daily challenge reminders (`dailyGame`, IDs `1001..1007`)**: up to **7/week (1 per day)**.
  - Always schedules the next 7 days ahead at the user's chosen hour (`09:00`, `14:00`, or `19:00` default).
  - If today's daily challenge is already completed, scheduling starts from **tomorrow** so the user's streak reminder is always armed even if they don't reopen the app.
- **Other campaigns (`reengagement`, `discoveryFeature`, `supportDonation`, `playReview`)**: up to **4/week** rolling cap.
  - **Collision avoidance**: if a non-daily reminder lands within **2 hours** of a daily challenge reminder on the same day, it shifts forward by `+2h` (and re-checks quiet hours).
- **Quiet hours**: `[22:00, 09:00)` local time — any notification inside this window shifts to `09:00`.

## Campaign Catalog & Cooldowns

| Campaign | Category | Cooldown | Route | Notes |
| --- | --- | --- | --- | --- |
| `dailyGame` | `dailyGame` | 1 day | `/game` | Multi-day IDs `1001..1007`, user-configurable hour (`9`/`14`/`19`) |
| `reengagement` | `discoveryAndReengagement` | 3 days | `/pokedex` | Suppressed when opened recently |
| `discoveryFeature` | `discoveryAndReengagement` | 4 days | Rotates Pokémon of the Day (`/pokemon/<id>`), `/regions`, `/favorites`, `/pokedex` | Deterministic daily rotation |
| `supportDonation` | `supportAndReview` | 21 days | `/profile/about` | Optional voluntary support |
| `playReview` | `supportAndReview` | 30 days | `/profile?action=rate` | Android/Play Store only; triggers native review prompt |

## Permission Flow & Opt-Out
- **Warm prompt**: After completing a daily challenge for the first time (when permission isn't granted and hasn't been prompted yet), a friendly dialog asks whether to enable daily reminders.
- **Settings toggles**: Three independent category toggles plus the daily reminder hour selector (`09:00` / `14:00` / `19:00`) live in **Ajustes → Notificações**.
- **System settings shortcut**: When OS permission is denied on Android, an **Open system settings** button invokes `MethodChannel("com.kaiquesimao.pokedex/notifications")` → `ACTION_APP_NOTIFICATION_SETTINGS`.
- Legacy preferences (`profile_notify_new_pokemon`, `profile_notify_app_updates`) migrate once automatically when new keys are absent.

## Android Notification Channels
- `pokedata_daily_game` — Daily challenge & streak reminders
- `pokedata_discovery` — Discovery & re-engagement tips
- `pokedata_support_review` — Voluntary support & Play review reminders
