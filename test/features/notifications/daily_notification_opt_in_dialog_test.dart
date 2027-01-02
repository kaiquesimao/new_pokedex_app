import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/features/notifications/presentation/widgets/daily_notification_opt_in_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_test_helper.dart';
import 'notification_scheduler_test.dart';

void main() {
  testWidgets(
    'shows warm opt-in dialog once and requests permission when accepted',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final engine = FakeNotificationEngine(permissionGranted: false);

      await pumpLocalizedApp(
        tester,
        overrideNotificationPreferences: false,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(engine),
        ],
        child: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () =>
                  maybePromptNotificationsAfterDailyChallenge(context, ref),
              child: const Text('Finish daily'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Finish daily'));
      await tester.pumpAndSettle();

      expect(find.text('Não perca sua sequência!'), findsOneWidget);
      await tester.tap(find.text('Ativar lembretes'));
      await tester.pumpAndSettle();

      expect(engine.requestPermissionCalls, 1);
      expect(
        prefs.getBool(NotificationPreferencesStore.permissionPromptedKey),
        isTrue,
      );

      // Should not prompt a second time once permissionPrompted is true.
      await tester.tap(find.text('Finish daily'));
      await tester.pumpAndSettle();
      expect(find.text('Não perca sua sequência!'), findsNothing);
    },
  );

  testWidgets(
    'respects cooldown after dismissal and re-prompts once cooldown elapses',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final engine = FakeNotificationEngine(permissionGranted: false);
      var currentTime = DateTime(2027, 1, 2, 12);

      await pumpLocalizedApp(
        tester,
        overrideNotificationPreferences: false,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(engine),
        ],
        child: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => ElevatedButton(
              onPressed: () => maybePromptNotificationPermission(
                context,
                ref,
                now: currentTime,
              ),
              child: const Text('Check prompt'),
            ),
          ),
        ),
      );

      // First prompt dismissed.
      await tester.tap(find.text('Check prompt'));
      await tester.pumpAndSettle();
      expect(find.text('Não perca sua sequência!'), findsOneWidget);
      await tester.tap(find.text('Agora não'));
      await tester.pumpAndSettle();

      expect(
        prefs.getInt(
          NotificationPreferencesStore.permissionPromptDismissCountKey,
        ),
        1,
      );

      // Within 7-day cooldown: does not re-prompt.
      currentTime = currentTime.add(const Duration(days: 6));
      await tester.tap(find.text('Check prompt'));
      await tester.pumpAndSettle();
      expect(find.text('Não perca sua sequência!'), findsNothing);

      // After 7 days: re-prompts cleanly.
      currentTime = currentTime.add(const Duration(days: 2));
      await tester.tap(find.text('Check prompt'));
      await tester.pumpAndSettle();
      expect(find.text('Não perca sua sequência!'), findsOneWidget);
    },
  );
}
