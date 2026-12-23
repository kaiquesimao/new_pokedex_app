import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/router/app_router.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/notifications/data/notification_engine.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/features/notifications/presentation/widgets/notification_lifecycle_host.dart';
import 'package:pokedex_app/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNotificationEngine implements NotificationEngine {
  new({
    this.isSupported = true,
    this.permissionGranted = true,
    this.launchPayload,
  });

  @override
  final bool isSupported;
  bool permissionGranted;
  String? launchPayload;

  int initializeCalls = 0;
  int requestPermissionCalls = 0;
  int openSystemSettingsCalls = 0;
  int cancelAllCalls = 0;
  final List<ScheduledNotificationRequest> scheduled = [];
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  void emitTap(String payload) => _controller.add(payload);

  @override
  Stream<String> get tappedPayloads => _controller.stream;

  @override
  Future<void> initialize() async {
    initializeCalls++;
  }

  @override
  Future<bool> requestPermission() async {
    requestPermissionCalls++;
    return permissionGranted;
  }

  @override
  Future<bool> isPermissionGranted() async => permissionGranted;

  @override
  Future<bool> openSystemSettings() async {
    openSystemSettingsCalls++;
    return true;
  }

  @override
  Future<void> schedule(ScheduledNotificationRequest request) async {
    scheduled.add(request);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduled.clear();
  }

  @override
  Future<String?> consumeLaunchPayload() async {
    final value = launchPayload;
    launchPayload = null;
    return value;
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('schedules localized notifications respecting hook and platform',
      () async {
    SharedPreferences.setMockInitialValues({onboardingCompletedKey: true});
    final prefs = await SharedPreferences.getInstance();
    final engine = FakeNotificationEngine();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationEngineProvider.overrideWithValue(engine),
        canOfferPlayStoreProvider.overrideWithValue(false),
        isDailyChallengeCompletedTodayProvider.overrideWithValue(true),
        profileSettingsProvider.overrideWithBuild(
          (ref, notifier) => ProfileSettings(appLanguage: AppLocale.pt.tag),
        ),
      ],
    );
    addTearDown(container.dispose);

    final planned = await container
        .read(notificationSchedulerProvider)
        .reschedule(now: DateTime(2026, 12, 23, 10), recordOpen: true);

    expect(planned, isNotEmpty);
    expect(engine.cancelAllCalls, 1);
    expect(engine.scheduled.length, planned.length);
    // Daily challenge is completed today, so daily reminders start tomorrow.
    final dailyToday = engine.scheduled.where(
      (req) =>
          req.payloadRoute == '/game' &&
          req.scheduledAt.year == 2026 &&
          req.scheduledAt.month == 12 &&
          req.scheduledAt.day == 23,
    );
    expect(dailyToday, isEmpty);
    final dailyTomorrow = engine.scheduled.where(
      (req) =>
          req.payloadRoute == '/game' &&
          req.scheduledAt.year == 2026 &&
          req.scheduledAt.month == 12 &&
          req.scheduledAt.day == 24,
    );
    expect(dailyTomorrow, hasLength(1));
    expect(
      engine.scheduled.any((req) => req.payloadRoute.startsWith('/profile?action=rate')),
      isFalse,
    );
    expect(
      engine.scheduled.every((req) => req.channelId.startsWith('pokedata_')),
      isTrue,
    );
  });

  test('cancels pending notifications when permission is denied', () async {
    SharedPreferences.setMockInitialValues({onboardingCompletedKey: true});
    final prefs = await SharedPreferences.getInstance();
    final engine = FakeNotificationEngine(permissionGranted: false);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationEngineProvider.overrideWithValue(engine),
        canOfferPlayStoreProvider.overrideWithValue(true),
      ],
    );
    addTearDown(container.dispose);

    final planned = await container
        .read(notificationSchedulerProvider)
        .reschedule(now: DateTime(2026, 12, 23, 10));

    expect(planned, isEmpty);
    expect(engine.cancelAllCalls, 1);
    expect(engine.scheduled, isEmpty);
  });

  testWidgets('NotificationLifecycleHost routes cold-start and warm payloads',
      (tester) async {
    SharedPreferences.setMockInitialValues({onboardingCompletedKey: true});
    final prefs = await SharedPreferences.getInstance();
    final engine = FakeNotificationEngine(launchPayload: '/game');
    final router = GoRouter(
      initialLocation: '/pokedex',
      routes: [
        GoRoute(
          path: '/pokedex',
          builder: (_, _) => const Text('POKEDEX'),
        ),
        GoRoute(
          path: '/game',
          builder: (_, _) => const Text('GAME'),
        ),
        GoRoute(
          path: '/profile/about',
          builder: (_, _) => const Text('ABOUT'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationEngineProvider.overrideWithValue(engine),
          goRouterProvider.overrideWithValue(router),
          canOfferPlayStoreProvider.overrideWithValue(true),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => Stack(
            children: [
              ?child,
              const NotificationLifecycleHost(),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('GAME'), findsOneWidget);

    engine.emitTap('/profile/about');
    await tester.pumpAndSettle();
    expect(find.text('ABOUT'), findsOneWidget);

    engine.emitTap('/invalid/unknown/route');
    await tester.pumpAndSettle();
    expect(find.text('POKEDEX'), findsOneWidget);
  });
}
