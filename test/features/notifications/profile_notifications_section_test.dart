import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:pokedex_app/features/profile/presentation/pages/profile_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/firebase_test_overrides.dart';
import '../../helpers/l10n_test_helper.dart';
import 'notification_scheduler_test.dart';

void main() {
  testWidgets(
    'shows three real notification toggles and unsupported note on web',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final engine = FakeNotificationEngine(isSupported: false);

      await pumpLocalizedApp(
        tester,
        child: const ProfilePage(),
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(engine),
          authProvider.overrideWithBuild(
            (ref, notifier) => const AuthState(isInitialized: true),
          ),
        ],
      );

      await tester.scrollUntilVisible(
        find.text('Apoio e avaliação'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('Desafio diário e sequência'), findsOneWidget);
      expect(find.text('Descoberta e novidades'), findsOneWidget);
      expect(find.text('Apoio e avaliação'), findsOneWidget);
      expect(
        find.textContaining('não estão disponíveis no navegador'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'shows denied note and requests permission when enabling toggle on mobile',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        onboardingCompletedKey: true,
        NotificationPreferencesStore.dailyGameKey: false,
      });
      final prefs = await SharedPreferences.getInstance();
      final engine = FakeNotificationEngine(
        permissionGranted: false,
      );

      await pumpLocalizedApp(
        tester,
        child: const ProfilePage(),
        overrideNotificationPreferences: false,
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(engine),
          canOfferPlayStoreProvider.overrideWithValue(true),
          authProvider.overrideWithBuild(
            (ref, notifier) => const AuthState(isInitialized: true),
          ),
        ],
      );

      await tester.scrollUntilVisible(
        find.text('Desafio diário e sequência'),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Permissão de notificações desativada no sistema'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('notifications_open_settings_button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const Key('notifications_open_settings_button')),
      );
      await tester.pump();
      expect(engine.openSystemSettingsCalls, 1);

      final dailyTile = find.widgetWithText(
        SwitchListTile,
        'Desafio diário e sequência',
      );
      expect(tester.widget<SwitchListTile>(dailyTile).value, isFalse);

      await tester.tap(dailyTile);
      await tester.pumpAndSettle();

      expect(engine.requestPermissionCalls, 1);
      expect(tester.widget<SwitchListTile>(dailyTile).value, isTrue);
      expect(
        prefs.getBool(NotificationPreferencesStore.dailyGameKey),
        isTrue,
      );
      expect(find.text('09:00'), findsOneWidget);
      expect(find.text('14:00'), findsOneWidget);
      expect(find.text('19:00'), findsOneWidget);

      await tester.tap(find.text('14:00'));
      await tester.pumpAndSettle();
      expect(
        prefs.getInt(NotificationPreferencesStore.dailyReminderHourKey),
        14,
      );
    },
  );
}
