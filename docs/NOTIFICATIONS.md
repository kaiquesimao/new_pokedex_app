# Local Notifications (MVP)

This document describes the local scheduled notification architecture introduced in **POK-42**.

## Why local scheduling for MVP

- Zero server push infrastructure required to deliver respectful reminders.
- Works offline once scheduled and survives device reboots on Android via `ScheduledNotificationBootReceiver`.
- Avoids coupling MVP reminders to account login or server token lifecycles.
- Remote push notifications (FCM) are explicitly deferred to **POK-69**.
- Web/Wasm builds remain completely safe by isolating `flutter_local_notifications` and `dart:io` behind conditional imports (`if (dart.library.io)`).

## Categories and default preferences

Users control three independent toggles in **Profile → Notifications**:

| Toggle | Preference key | Default | Campaigns |
| --- | --- | --- | --- |
| Daily challenge & streak | `notifications_daily_game_enabled` | `true` | `dailyGame` |
| Discovery & re-engagement | `notifications_discovery_enabled` | `true` | `reengagement`, `discoveryFeature` |
| Support & review reminders | `notifications_support_review_enabled` | `true` | `supportDonation`, `playReview` |

Legacy keys from `profile_settings_provider.dart` (`profile_notify_new_pokemon` and `profile_notify_app_updates`) are migrated once when the new keys are absent.

## Cadence, cooldowns, cap, and quiet hours

- **Global weekly cap:** maximum **4** scheduled notifications in any rolling **7-day** window.
- **Quiet hours:** **22:00–09:00** local time. Any candidate falling in `[22:00, 09:00)` is shifted forward to `09:00` (next day if hour ≥ 22, same day if hour < 9).
- **Per-campaign cooldowns & targets:**

| Campaign | Notification ID | Cooldown | Target route | Notes |
| --- | --- | --- | --- | --- |
| `dailyGame` | `1001` | 1 day | `/game` | Skipped when `isDailyChallengeCompletedTodayProvider` is `true` |
| `reengagement` | `2001` | 3 days | `/pokedex` | Suppressed while `lastAppOpenAt` is newer than 3 days |
| `discoveryFeature` | `2002` | 4 days | Rotates `/pokedex`, `/regions`, `/favorites` | Deterministic day-of-year rotation |
| `supportDonation` | `3001` | 21 days | `/profile/about` | Low-frequency voluntary support reminder |
| `playReview` | `3002` | 30 days | `/profile` | Only scheduled when `canOfferPlayStore()` is `true` |

## Android channels and permission flow

- **Channels** (one per category):
  - `pokedata_daily_game` — Daily challenge
  - `pokedata_discovery` — Discovery & re-engagement
  - `pokedata_support_review` — Support & reviews
- **Permissions:**
  - Declares `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED`.
  - Uses `AndroidScheduleMode.inexactAllowWhileIdle`, so **`SCHEDULE_EXACT_ALARM` is not required** on Android 12+/14+.
  - Core library desugaring (`com.android.tools:desugar_jdk_libs:2.1.4`) is enabled in `android/app/build.gradle.kts`.
  - Notification permission is requested gracefully when a user enables a category toggle on mobile and OS permission is not yet granted.
- **Deep linking:** tapping a notification (cold start or warm resume) routes through `AppDeepLinks.normalizePath(payload) ?? '/pokedex'`.

## Opting out

- **In app:** turn off any of the three toggles under **Profile → Notifications**. Pending notifications for disabled categories are canceled immediately on reschedule.
- **System level:** disable notifications for PokeData in Android/iOS system settings. When OS permission is denied, the scheduler cancels pending local notifications and the Profile section displays an explanatory status message.
