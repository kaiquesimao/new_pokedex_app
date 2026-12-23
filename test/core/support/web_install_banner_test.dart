import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/support/web_install_banner.dart';
import 'package:pokedex_app/core/support/web_install_banner_detector.dart';
import 'package:pokedex_app/core/support/web_install_banner_policy.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_test_helper.dart';

Future<SharedPreferences> _initPrefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  const androidEnv = WebInstallEnvironment(
    platform: WebInstallBannerPlatform.android,
    isStandalone: false,
    isNativeAppInstalled: false,
  );
  const iosEnv = WebInstallEnvironment(
    platform: WebInstallBannerPlatform.ios,
    isStandalone: false,
    isNativeAppInstalled: false,
  );
  const desktopEnv = WebInstallEnvironment.unsupported;

  group('parseWebInstallPlatform', () {
    test('detects Android mobile user agents', () {
      expect(
        parseWebInstallPlatform(
          userAgent:
              'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 Chrome/126.0.0.0 Mobile Safari/537.36',
        ),
        WebInstallBannerPlatform.android,
      );
    });

    test('detects iPhone, iPad, iPod, and iPadOS desktop-mode user agents', () {
      expect(
        parseWebInstallPlatform(
          userAgent:
              'Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 Safari/604.1',
        ),
        WebInstallBannerPlatform.ios,
      );
      expect(
        parseWebInstallPlatform(
          userAgent:
              'Mozilla/5.0 (iPad; CPU OS 17_5 like Mac OS X) AppleWebKit/605.1.15 Version/17.5 Mobile/15E148 Safari/604.1',
        ),
        WebInstallBannerPlatform.ios,
      );
      expect(
        parseWebInstallPlatform(
          userAgent:
              'Mozilla/5.0 (iPod touch; CPU iPhone OS 15_8 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148 Safari/604.1',
        ),
        WebInstallBannerPlatform.ios,
      );
      expect(
        parseWebInstallPlatform(
          userAgent:
              'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Version/17.5 Safari/605.1.15',
          maxTouchPoints: 5,
        ),
        WebInstallBannerPlatform.ios,
      );
    });

    test('returns none for desktop browsers', () {
      expect(
        parseWebInstallPlatform(
          userAgent:
              'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 Version/17.5 Safari/605.1.15',
        ),
        WebInstallBannerPlatform.none,
      );
      expect(
        parseWebInstallPlatform(
          userAgent:
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36',
        ),
        WebInstallBannerPlatform.none,
      );
    });
  });

  group('shouldShowWebInstallBanner', () {
    final now = DateTime.utc(2026, 12, 23, 12);

    test('cooldown is exactly 1 day (24 hours)', () {
      expect(
        WebInstallBannerPolicy.dismissCooldown,
        const Duration(days: 1),
      );
    });

    test('hides on desktop, standalone, or installed native app', () {
      expect(
        shouldShowWebInstallBanner(environment: desktopEnv, now: now),
        isFalse,
      );
      expect(
        shouldShowWebInstallBanner(
          environment: const WebInstallEnvironment(
            platform: WebInstallBannerPlatform.android,
            isStandalone: true,
            isNativeAppInstalled: false,
          ),
          now: now,
        ),
        isFalse,
      );
      expect(
        shouldShowWebInstallBanner(
          environment: const WebInstallEnvironment(
            platform: WebInstallBannerPlatform.android,
            isStandalone: false,
            isNativeAppInstalled: true,
          ),
          now: now,
        ),
        isFalse,
      );
      expect(
        shouldShowWebInstallBanner(
          environment: const WebInstallEnvironment(
            platform: WebInstallBannerPlatform.ios,
            isStandalone: true,
            isNativeAppInstalled: false,
          ),
          now: now,
        ),
        isFalse,
      );
    });

    test('shows on mobile web and respects 24-hour cooldown', () {
      expect(
        shouldShowWebInstallBanner(environment: androidEnv, now: now),
        isTrue,
      );
      expect(
        shouldShowWebInstallBanner(environment: iosEnv, now: now),
        isTrue,
      );
      expect(
        shouldShowWebInstallBanner(
          environment: androidEnv,
          now: now,
          dismissedAt: now.subtract(const Duration(hours: 23, minutes: 59)),
        ),
        isFalse,
      );
      expect(
        shouldShowWebInstallBanner(
          environment: androidEnv,
          now: now,
          dismissedAt: now.subtract(const Duration(hours: 24)),
        ),
        isTrue,
      );
      expect(
        shouldShowWebInstallBanner(
          environment: iosEnv,
          now: now,
          dismissedAt: now.subtract(const Duration(hours: 25)),
        ),
        isTrue,
      );
    });
  });

  group('WebInstallBannerDismissStore', () {
    test('reads null when empty or invalid and persists ISO timestamp', () async {
      final prefs = await _initPrefs({
        WebInstallBannerPolicy.dismissedAtKey: 'not-a-timestamp',
      });
      final store = WebInstallBannerDismissStore(prefs);
      expect(store.readDismissedAt(), isNull);

      final recordedAt = DateTime.utc(2026, 12, 23, 18, 30);
      await store.recordDismiss(recordedAt);
      expect(
        prefs.getString(WebInstallBannerPolicy.dismissedAtKey),
        recordedAt.toIso8601String(),
      );
      expect(store.readDismissedAt(), recordedAt);
    });
  });

  group('WebInstallBannerHost', () {
    testWidgets('shows Play banner on Android mobile web without PWA copy', (
      tester,
    ) async {
      final prefs = await _initPrefs();
      var storeOpens = 0;

      await pumpLocalizedApp(
        tester,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          webInstallEnvironmentProvider.overrideWith((ref) async => androidEnv),
        ],
        child: Scaffold(
          body: WebInstallBannerHost(
            openStore: () async {
              storeOpens++;
              return true;
            },
          ),
        ),
      );

      expect(find.text('PokeData no Google Play'), findsOneWidget);
      expect(find.text('Instalar'), findsOneWidget);
      expect(find.textContaining('Tela de Início'), findsNothing);
      expect(find.textContaining('PWA'), findsNothing);

      await tester.tap(find.text('Instalar'));
      await tester.pumpAndSettle();

      expect(storeOpens, 1);
    });

    testWidgets('shows error snackbar when opening Play Store fails', (
      tester,
    ) async {
      final prefs = await _initPrefs();

      await pumpLocalizedApp(
        tester,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          webInstallEnvironmentProvider.overrideWith((ref) async => androidEnv),
        ],
        child: Scaffold(
          body: WebInstallBannerHost(
            openStore: () async => false,
          ),
        ),
      );

      await tester.tap(find.text('Instalar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível abrir a loja. Tente de novo mais tarde.'),
        findsOneWidget,
      );
    });

    testWidgets('shows error snackbar when opening Play Store throws', (
      tester,
    ) async {
      final prefs = await _initPrefs();

      await pumpLocalizedApp(
        tester,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          webInstallEnvironmentProvider.overrideWith((ref) async => androidEnv),
        ],
        child: Scaffold(
          body: WebInstallBannerHost(
            openStore: () async => throw Exception('launch failed'),
          ),
        ),
      );

      await tester.tap(find.text('Instalar'));
      await tester.pumpAndSettle();

      expect(
        find.text('Não foi possível abrir a loja. Tente de novo mais tarde.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'shows Home Screen banner on iOS and opens instruction sheet via navigatorKey inside builder',
      (tester) async {
        final prefs = await _initPrefs();
        final navigatorKey = GlobalKey<NavigatorState>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              profileSettingsProvider.overrideWithBuild(
                (ref, notifier) =>
                    ProfileSettings(appLanguage: AppLocale.pt.tag),
              ),
              sharedPreferencesProvider.overrideWithValue(prefs),
              webInstallEnvironmentProvider.overrideWith((ref) async => iosEnv),
            ],
            child: MaterialApp(
              navigatorKey: navigatorKey,
              locale: AppLocale.pt.materialLocale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: appLocalizationDelegates,
              builder: (context, child) => Column(
                children: [
                  WebInstallBannerHost(navigatorKey: navigatorKey),
                  Expanded(child: child ?? const SizedBox.shrink()),
                ],
              ),
              home: Scaffold(
                appBar: AppBar(title: const Text('Header')),
                body: const SizedBox.expand(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final bannerRect = tester.getRect(
          find.byType(WebInstallBannerHost),
        );
        final appBarRect = tester.getRect(find.byType(AppBar));
        expect(bannerRect.bottom, lessThanOrEqualTo(appBarRect.top));

        expect(find.text('Adicione o PokeData à Tela de Início'), findsOneWidget);
        expect(find.text('Como instalar'), findsOneWidget);
        expect(find.textContaining('Google Play'), findsNothing);

        await tester.tap(find.text('Como instalar'));
        await tester.pumpAndSettle();

        expect(find.text('Instalar no iPhone ou iPad'), findsOneWidget);
        expect(find.byIcon(Icons.ios_share), findsOneWidget);
        expect(find.textContaining('botão Compartilhar'), findsOneWidget);
        expect(
          find.textContaining('Adicionar à Tela de Início'),
          findsOneWidget,
        );
        expect(find.textContaining('Adicionar" no canto'), findsOneWidget);

        await tester.tap(find.text('Entendi'));
        await tester.pumpAndSettle();

        expect(find.text('Instalar no iPhone ou iPad'), findsNothing);
      },
    );

    testWidgets('hides banner on desktop, standalone, and native installed', (
      tester,
    ) async {
      final prefs = await _initPrefs();

      for (final env in [
        desktopEnv,
        const WebInstallEnvironment(
          platform: WebInstallBannerPlatform.android,
          isStandalone: true,
          isNativeAppInstalled: false,
        ),
        const WebInstallEnvironment(
          platform: WebInstallBannerPlatform.android,
          isStandalone: false,
          isNativeAppInstalled: true,
        ),
      ]) {
        await pumpLocalizedApp(
          tester,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            webInstallEnvironmentProvider.overrideWith((ref) async => env),
          ],
          child: const Scaffold(body: WebInstallBannerHost()),
        );

        expect(find.text('PokeData no Google Play'), findsNothing);
        expect(find.text('Adicione o PokeData à Tela de Início'), findsNothing);
      }
    });

    testWidgets(
      'dismiss persists timestamp, stays hidden <24h, reappears >=24h',
      (tester) async {
        final dismissedAt = DateTime.utc(2026, 12, 23, 10);
        final prefs = await _initPrefs();

        await pumpLocalizedApp(
          tester,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            webInstallEnvironmentProvider.overrideWith(
              (ref) async => androidEnv,
            ),
          ],
          child: Scaffold(
            body: WebInstallBannerHost(clock: () => dismissedAt),
          ),
        );

        expect(find.text('PokeData no Google Play'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();

        expect(find.text('PokeData no Google Play'), findsNothing);
        expect(
          prefs.getString(WebInstallBannerPolicy.dismissedAtKey),
          dismissedAt.toIso8601String(),
        );

        // Rebuild 23 hours later: still hidden.
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpLocalizedApp(
          tester,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            webInstallEnvironmentProvider.overrideWith(
              (ref) async => androidEnv,
            ),
          ],
          child: Scaffold(
            body: WebInstallBannerHost(
              clock: () => dismissedAt.add(const Duration(hours: 23)),
            ),
          ),
        );

        expect(find.text('PokeData no Google Play'), findsNothing);

        // Rebuild 24 hours later: visible again.
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpLocalizedApp(
          tester,
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            webInstallEnvironmentProvider.overrideWith(
              (ref) async => androidEnv,
            ),
          ],
          child: Scaffold(
            body: WebInstallBannerHost(
              clock: () => dismissedAt.add(const Duration(hours: 24)),
            ),
          ),
        );

        expect(find.text('PokeData no Google Play'), findsOneWidget);
      },
    );
  });
}
