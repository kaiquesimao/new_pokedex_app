import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Shows a friendly one-time opt-in prompt after completing a daily challenge
/// when the platform supports notifications and permission hasn't been requested.
Future<void> maybePromptNotificationsAfterDailyChallenge(
  BuildContext context,
  WidgetRef ref,
) async {
  final engine = ref.read(notificationEngineProvider);
  if (!engine.isSupported) return;

  final preferences = ref.read(notificationPreferencesProvider);
  if (preferences.permissionPrompted) return;

  await engine.initialize();
  final alreadyGranted = await engine.isPermissionGranted();
  if (alreadyGranted || !context.mounted) return;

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

  if (shouldEnable ?? false) {
    await ref
        .read(notificationSchedulerProvider)
        .requestPermissionAndReschedule();
  } else {
    await ref
        .read(notificationPreferencesProvider.notifier)
        .markPermissionPrompted();
  }
}

/// Helper to safely schedule [maybePromptNotificationsAfterDailyChallenge]
/// on the next frame after state updates.
void scheduleDailyNotificationOptIn(BuildContext context, WidgetRef ref) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    unawaited(maybePromptNotificationsAfterDailyChallenge(context, ref));
  });
}
