import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/providers/daily_challenge_provider.dart';
import 'package:pokedex_app/features/notifications/data/notification_engine.dart';
import 'package:pokedex_app/features/notifications/domain/notification_campaign.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:pokedex_app/features/notifications/domain/notification_schedule_policy.dart';
import 'package:pokedex_app/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Integration hook wired to the daily challenge completion state (POK-59).
final isDailyChallengeCompletedTodayProvider = Provider<bool>(
  (ref) => ref.watch(dailyChallengeCompletedTodayProvider),
);

final notificationEngineProvider = Provider<NotificationEngine>((ref) {
  final engine = createNotificationEngine();
  ref.onDispose(() => unawaited(engine.dispose()));
  return engine;
});

final notificationPreferencesStoreProvider =
    Provider<NotificationPreferencesStore>(
      (ref) => NotificationPreferencesStore(
        ref.watch(sharedPreferencesProvider),
      ),
    );

class NotificationPreferencesNotifier extends Notifier<NotificationPreferences> {
  @override
  NotificationPreferences build() =>
      ref.watch(notificationPreferencesStoreProvider).load();

  Future<void> _update(NotificationPreferences next) async {
    state = next;
    await ref.read(notificationPreferencesStoreProvider).save(next);
  }

  Future<void> setDailyGameReminders({required bool value}) async {
    await _update(state.copyWith(dailyGameReminders: value));
  }

  Future<void> setDiscoveryAndReengagement({required bool value}) async {
    await _update(state.copyWith(discoveryAndReengagement: value));
  }

  Future<void> setSupportAndReview({required bool value}) async {
    await _update(state.copyWith(supportAndReview: value));
  }

  Future<void> setDailyReminderHour(int hour) async {
    await _update(state.copyWith(dailyReminderHour: hour.clamp(0, 23)));
  }

  Future<void> markPermissionPrompted() async {
    if (state.permissionPrompted) return;
    await _update(state.copyWith(permissionPrompted: true));
  }
}

final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesNotifier, NotificationPreferences>(
      NotificationPreferencesNotifier.new,
    );

final notificationPermissionGrantedProvider = FutureProvider<bool>((ref) async {
  final engine = ref.watch(notificationEngineProvider);
  if (!engine.isSupported) return false;
  await engine.initialize();
  return engine.isPermissionGranted();
});

/// Coordinates planning, localization, permission checks, and scheduling of
/// local notifications via [NotificationEngine].
class NotificationScheduler {
  new(this._ref);

  final Ref _ref;

  /// Recomputes and reschedules local notifications.
  ///
  /// When [recordOpen] is `true`, the previous `lastAppOpenAt` timestamp is
  /// used for planning and `now` is persisted as the new `lastAppOpenAt`.
  Future<List<PlannedNotification>> reschedule({
    DateTime? now,
    bool recordOpen = false,
  }) async {
    final engine = _ref.read(notificationEngineProvider);
    if (!engine.isSupported) return const [];

    final onboardingCompleted = _ref.read(onboardingProvider);
    if (!onboardingCompleted) return const [];

    final timestamp = now ?? DateTime.now();
    await engine.initialize();

    final store = _ref.read(notificationPreferencesStoreProvider);
    final previousAppOpenAt = store.readLastAppOpenAt();
    if (recordOpen) {
      await store.recordAppOpen(timestamp);
    }

    final granted = await engine.isPermissionGranted();
    if (!granted) {
      await engine.cancelAll();
      return const [];
    }

    final preferences = _ref.read(notificationPreferencesProvider);
    final canOfferPlayStore = _ref.read(canOfferPlayStoreProvider);
    final dailyCompleted = _ref.read(isDailyChallengeCompletedTodayProvider);
    final lastScheduledByCampaign = store.readLastScheduledByCampaign();

    final planned = planNotifications(
      now: timestamp,
      preferences: preferences,
      canOfferPlayStore: canOfferPlayStore,
      dailyChallengeCompletedToday: dailyCompleted,
      lastAppOpenAt: previousAppOpenAt,
      lastScheduledByCampaign: lastScheduledByCampaign,
    );

    await engine.cancelAll();

    if (planned.isEmpty) return const [];

    final locale = _ref.read(appLocaleProvider);
    final l10n = lookupAppLocalizations(locale.materialLocale);
    final updatedScheduledMap = Map<NotificationCampaignId, DateTime>.from(
      lastScheduledByCampaign,
    );

    for (final item in planned) {
      final copy = _localizedCopy(l10n, item.campaignId);
      final channel = _localizedChannel(l10n, item.category);
      await engine.schedule(
        ScheduledNotificationRequest(
          id: item.id,
          title: copy.title,
          body: copy.body,
          scheduledAt: item.scheduledAt,
          payloadRoute: item.payloadRoute,
          category: item.category,
          channelId: channel.id,
          channelName: channel.name,
          channelDescription: channel.description,
        ),
      );
      if (item.campaignId != NotificationCampaignId.dailyGame) {
        updatedScheduledMap[item.campaignId] = item.scheduledAt;
      }
    }

    await store.saveLastScheduledByCampaign(updatedScheduledMap);
    return planned;
  }

  /// Requests OS notification permission and reschedules when granted.
  Future<bool> requestPermissionAndReschedule({DateTime? now}) async {
    final engine = _ref.read(notificationEngineProvider);
    if (!engine.isSupported) return false;

    await _ref.read(notificationPreferencesProvider.notifier).markPermissionPrompted();
    final granted = await engine.requestPermission();
    _ref.invalidate(notificationPermissionGrantedProvider);

    if (granted) {
      await reschedule(now: now);
    } else {
      await engine.cancelAll();
    }
    return granted;
  }

  ({String title, String body}) _localizedCopy(
    AppLocalizations l10n,
    NotificationCampaignId campaignId,
  ) {
    return switch (campaignId) {
      NotificationCampaignId.dailyGame => (
        title: l10n.notificationsDailyGameTitle,
        body: l10n.notificationsDailyGameBody,
      ),
      NotificationCampaignId.reengagement => (
        title: l10n.notificationsReengagementTitle,
        body: l10n.notificationsReengagementBody,
      ),
      NotificationCampaignId.discoveryFeature => (
        title: l10n.notificationsDiscoveryTitle,
        body: l10n.notificationsDiscoveryBody,
      ),
      NotificationCampaignId.supportDonation => (
        title: l10n.notificationsSupportTitle,
        body: l10n.notificationsSupportBody,
      ),
      NotificationCampaignId.playReview => (
        title: l10n.notificationsReviewTitle,
        body: l10n.notificationsReviewBody,
      ),
    };
  }

  ({String id, String name, String description}) _localizedChannel(
    AppLocalizations l10n,
    NotificationCategory category,
  ) {
    final id = notificationChannelIdForCategory(category);
    return switch (category) {
      NotificationCategory.dailyGame => (
        id: id,
        name: l10n.notificationsChannelDailyGameName,
        description: l10n.notificationsChannelDailyGameDesc,
      ),
      NotificationCategory.discoveryAndReengagement => (
        id: id,
        name: l10n.notificationsChannelDiscoveryName,
        description: l10n.notificationsChannelDiscoveryDesc,
      ),
      NotificationCategory.supportAndReview => (
        id: id,
        name: l10n.notificationsChannelSupportName,
        description: l10n.notificationsChannelSupportDesc,
      ),
    };
  }
}

final notificationSchedulerProvider = Provider<NotificationScheduler>(
  NotificationScheduler.new,
);
