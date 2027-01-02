import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/features/offline_pack/domain/offline_pack_state.dart';
import 'package:pokedex_app/features/offline_pack/presentation/providers/offline_pack_provider.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:riverpod/misc.dart';

Future<void> pumpLocalizedApp(
  WidgetTester tester, {
  required Widget child,
  AppLocale locale = AppLocale.pt,
  List<Override> overrides = const [],
  bool overrideNotificationPreferences = true,
  bool overrideOfflinePack = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileSettingsProvider.overrideWithBuild(
          (ref, notifier) => ProfileSettings(appLanguage: locale.tag),
        ),
        if (overrideNotificationPreferences)
          notificationPreferencesProvider.overrideWithBuild(
            (ref, notifier) => const NotificationPreferences(),
          ),
        if (overrideOfflinePack)
          offlinePackProvider.overrideWithBuild(
            (ref, notifier) => const OfflinePackState(),
          ),
        ...overrides,
      ],
      child: MaterialApp(
        locale: locale.materialLocale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: appLocalizationDelegates,
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}
