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
}
