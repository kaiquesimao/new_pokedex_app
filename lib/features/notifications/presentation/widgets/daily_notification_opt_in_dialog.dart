import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/notifications/domain/notification_permission_prompt_policy.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Shows a friendly, respectful notification permission prompt according to
/// [NotificationPermissionPromptPolicy] when notifications are supported and
/// not yet granted.
///
/// Returns `true` when the user accepts and OS permission is requested.
Future<bool> maybePromptNotificationPermission(
  BuildContext context,
  WidgetRef ref, {
  bool bypassCooldown = false,
  DateTime? now,
}) async {
  final engine = ref.read(notificationEngineProvider);
  if (!engine.isSupported) return false;

  await engine.initialize();
  final alreadyGranted = await engine.isPermissionGranted();
  if (alreadyGranted) return false;

  final preferences = ref.read(notificationPreferencesProvider);
  if (!preferences.hasAnyCategoryEnabled) return false;

  final store = ref.read(notificationPreferencesStoreProvider);
  final effectiveNow = now ?? DateTime.now();

  if (!bypassCooldown) {
    final shouldPrompt = NotificationPermissionPromptPolicy.shouldPrompt(
      isSupported: engine.isSupported,
      isPermissionGranted: alreadyGranted,
      hasAnyCategoryEnabled: preferences.hasAnyCategoryEnabled,
      appOpenCount: store.readAppOpenCount() < 1
          ? 1
          : store.readAppOpenCount(),
      dismissCount: store.readPermissionPromptDismissCount(),
      lastPromptAt: store.readLastPermissionPromptAt(),
      now: effectiveNow,
    );
    if (!shouldPrompt) return false;
  }

  if (!context.mounted) return false;

  final l10n = AppLocalizations.of(context);
  final shouldEnable = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const Icon(Icons.notifications_active_outlined),
      title: Text(l10n.notificationsDailyOptInTitle),
      content: Text(l10n.notificationsDailyOptInBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.notificationsDailyOptInLater),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.notificationsDailyOptInEnable),
        ),
      ],
    ),
  );

  await store.recordPermissionPrompt(effectiveNow);

  if (shouldEnable ?? false) {
    await ref
        .read(notificationSchedulerProvider)
        .requestPermissionAndReschedule(now: effectiveNow);
    return true;
  }

  await store.incrementPermissionPromptDismissCount();
  await ref
      .read(notificationPreferencesProvider.notifier)
      .markPermissionPrompted();
  return false;
}

/// Shows the opt-in prompt after completing a daily challenge, respecting the
/// progressive cooldown policy so a single "Later" does not silence reminders
/// permanently.
Future<void> maybePromptNotificationsAfterDailyChallenge(
  BuildContext context,
  WidgetRef ref, {
  DateTime? now,
}) async {
  await maybePromptNotificationPermission(context, ref, now: now);
}

/// Helper to safely schedule [maybePromptNotificationsAfterDailyChallenge]
/// on the next frame after state updates.
void scheduleDailyNotificationOptIn(BuildContext context, WidgetRef ref) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    unawaited(maybePromptNotificationsAfterDailyChallenge(context, ref));
  });
}
