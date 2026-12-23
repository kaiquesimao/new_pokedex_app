import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/router/app_deep_links.dart';
import 'package:pokedex_app/core/router/app_router.dart';
import 'package:pokedex_app/features/notifications/presentation/notification_providers.dart';
import 'package:pokedex_app/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:pokedex_app/features/reviews/presentation/providers/app_review_provider.dart';

/// Manages local notification lifecycle hooks:
/// - records app opens and reschedules on cold start and resume,
/// - routes notification taps (cold start and warm) via [AppDeepLinks],
/// - refreshes scheduled reminders when daily challenge completion changes.
class const NotificationLifecycleHost({super.key})
    extends ConsumerStatefulWidget {
  @override
  ConsumerState<NotificationLifecycleHost> createState() =>
      _NotificationLifecycleHostState();
}

class _NotificationLifecycleHostState
    extends ConsumerState<NotificationLifecycleHost>
    with WidgetsBindingObserver {
  StreamSubscription<String>? _tapSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final engine = ref.read(notificationEngineProvider);
    if (!engine.isSupported) return;

    _tapSubscription = engine.tappedPayloads.listen(_routeFromPayload);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_bootstrap());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_rescheduleSafely(recordOpen: true));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_tapSubscription?.cancel());
    super.dispose();
  }

  Future<void> _bootstrap() async {
    try {
      final engine = ref.read(notificationEngineProvider);
      await engine.initialize();
      final launchPayload = await engine.consumeLaunchPayload();
      if (mounted && launchPayload != null && launchPayload.isNotEmpty) {
        _routeFromPayload(launchPayload);
      }
      await _rescheduleSafely(recordOpen: true);
    } on Object {
      // Best-effort notification setup should never break app startup.
    }
  }

  Future<void> _rescheduleSafely({bool recordOpen = false}) async {
    if (!mounted) return;
    final engine = ref.read(notificationEngineProvider);
    if (!engine.isSupported || !ref.read(onboardingProvider)) return;

    try {
      await ref
          .read(notificationSchedulerProvider)
          .reschedule(recordOpen: recordOpen);
    } on Object {
      // Best-effort scheduling.
    }
  }

  void _routeFromPayload(String rawPayload) {
    if (!mounted) return;
    final parsed = Uri.tryParse(rawPayload);
    final triggerReview =
        parsed?.path == '/profile' &&
        parsed?.queryParameters['action'] == 'rate';
    final route = AppDeepLinks.normalizePath(rawPayload) ?? '/pokedex';
    ref.read(goRouterProvider).go(route);
    if (triggerReview) {
      unawaited(_triggerPlayReviewSafely());
    }
  }

  Future<void> _triggerPlayReviewSafely() async {
    try {
      await ref.read(appReviewControllerProvider).rateFromSettings();
    } on Object {
      // Best-effort review prompt when tapped from notification.
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(isDailyChallengeCompletedTodayProvider, (previous, next) {
      if (previous != next) {
        unawaited(_rescheduleSafely());
      }
    });
    return const SizedBox.shrink();
  }
}
