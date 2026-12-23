import 'package:pokedex_app/features/notifications/domain/notification_campaign.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';

/// A concrete local notification planned by [planNotifications].
class const PlannedNotification({
  required final int id,
  required final NotificationCampaignId campaignId,
  required final NotificationCategory category,
  required final DateTime scheduledAt,
  required final String payloadRoute,
});

/// Scheduling constants and pure policy helpers.
abstract final class NotificationSchedulePolicy {
  /// Maximum daily challenge reminders scheduled in a rolling 7-day window.
  static const int defaultDailyWeeklyCap = 7;

  /// Maximum non-daily reminders (discovery, re-engagement, support, review)
  /// scheduled in a rolling 7-day window.
  static const int defaultOtherWeeklyCap = 4;

  /// Minimum spacing between a non-daily reminder and a daily game reminder
  /// on the same day so notifications never stack together.
  static const Duration dailyCollisionGap = Duration(hours: 2);

  static const int defaultQuietHoursStartHour = 22;
  static const int defaultQuietHoursEndHour = 9;
  static const Duration rollingWindow = Duration(days: 7);
}

/// Shifts [candidate] forward to the end of quiet hours if it falls inside the
/// quiet interval `[startHour:00, endHour:00)` in local time.
DateTime adjustForQuietHours(
  DateTime candidate, {
  int startHour = NotificationSchedulePolicy.defaultQuietHoursStartHour,
  int endHour = NotificationSchedulePolicy.defaultQuietHoursEndHour,
}) {
  final hour = candidate.hour;
  if (startHour == endHour) return candidate;

  final isOvernight = startHour > endHour;
  if (isOvernight) {
    if (hour >= startHour) {
      return DateTime(
        candidate.year,
        candidate.month,
        candidate.day + 1,
        endHour,
      );
    }
    if (hour < endHour) {
      return DateTime(
        candidate.year,
        candidate.month,
        candidate.day,
        endHour,
      );
    }
    return candidate;
  }

  if (hour >= startHour && hour < endHour) {
    return DateTime(
      candidate.year,
      candidate.month,
      candidate.day,
      endHour,
    );
  }
  return candidate;
}

/// Computes the list of local notifications to schedule while enforcing:
/// - user category preferences,
/// - platform eligibility (`playReview` requires `canOfferPlayStore`),
/// - multi-day `dailyGame` reminders (up to [dailyWeeklyCap]/week, starting
///   tomorrow when [dailyChallengeCompletedToday] is `true`),
/// - per-campaign cooldowns for non-daily campaigns (and `lastAppOpenAt`
///   cooldown for `reengagement`),
/// - quiet hours adjustment,
/// - minimum gap from daily reminders so notifications never collide,
/// - separate rolling 7-day caps for daily ([dailyWeeklyCap]) and non-daily
///   ([otherWeeklyCap]) notifications.
List<PlannedNotification> planNotifications({
  required DateTime now,
  required NotificationPreferences preferences,
  required bool canOfferPlayStore,
  required bool dailyChallengeCompletedToday,
  DateTime? lastAppOpenAt,
  Map<NotificationCampaignId, DateTime> lastScheduledByCampaign = const {},
  List<DateTime> recentlySentAt = const [],
  List<NotificationCampaign> campaigns = defaultNotificationCampaigns,
  int dailyWeeklyCap = NotificationSchedulePolicy.defaultDailyWeeklyCap,
  int otherWeeklyCap = NotificationSchedulePolicy.defaultOtherWeeklyCap,
  Duration horizon = NotificationSchedulePolicy.rollingWindow,
}) {
  final horizonEnd = now.add(horizon);
  final dailyPlanned = <PlannedNotification>[];

  final dailyCampaign = campaigns
      .where((c) => c.campaignId == NotificationCampaignId.dailyGame)
      .firstOrNull;
  if (dailyCampaign != null &&
      dailyWeeklyCap > 0 &&
      preferences.isCategoryEnabled(dailyCampaign.category)) {
    final todayAtHour = DateTime(
      now.year,
      now.month,
      now.day,
      preferences.dailyReminderHour.clamp(0, 23),
    );
    final startOffsetDays =
        (dailyChallengeCompletedToday || !todayAtHour.isAfter(now)) ? 1 : 0;

    final maxCount = dailyWeeklyCap.clamp(0, dailyGameNotificationHorizonDays);
    for (var i = 0; i < maxCount; i++) {
      final raw = DateTime(
        now.year,
        now.month,
        now.day + startOffsetDays + i,
        preferences.dailyReminderHour.clamp(0, 23),
      );
      final adjusted = adjustForQuietHours(
        raw,
        startHour: preferences.quietHoursStartHour,
        endHour: preferences.quietHoursEndHour,
      );
      if (!adjusted.isAfter(now) || adjusted.isAfter(horizonEnd)) continue;

      dailyPlanned.add(
        PlannedNotification(
          id: dailyGameNotificationBaseId + i,
          campaignId: NotificationCampaignId.dailyGame,
          category: dailyCampaign.category,
          scheduledAt: adjusted,
          payloadRoute: dailyCampaign.targetRoute,
        ),
      );
    }
  }

  final otherCandidates = <PlannedNotification>[];
  if (otherWeeklyCap > 0) {
    for (final campaign in campaigns) {
      if (campaign.campaignId == NotificationCampaignId.dailyGame) continue;
      if (!preferences.isCategoryEnabled(campaign.category)) continue;
      if (campaign.requiresPlayStore && !canOfferPlayStore) continue;

      final lastScheduledAt = lastScheduledByCampaign[campaign.campaignId];
      if (lastScheduledAt != null &&
          !lastScheduledAt.isAfter(now) &&
          now.difference(lastScheduledAt) < campaign.cooldown) {
        continue;
      }

      if (campaign.campaignId == NotificationCampaignId.reengagement &&
          lastAppOpenAt != null &&
          !lastAppOpenAt.isAfter(now) &&
          now.difference(lastAppOpenAt) < campaign.cooldown) {
        continue;
      }

      final rawCandidate = _candidateTimeForCampaign(
        campaign: campaign,
        now: now,
        lastAppOpenAt: lastAppOpenAt,
      );

      var adjusted = adjustForQuietHours(
        rawCandidate,
        startHour: preferences.quietHoursStartHour,
        endHour: preferences.quietHoursEndHour,
      );

      adjusted = _avoidDailyCollision(
        candidate: adjusted,
        dailyTimes: dailyPlanned.map((e) => e.scheduledAt).toList(),
        quietHoursStartHour: preferences.quietHoursStartHour,
        quietHoursEndHour: preferences.quietHoursEndHour,
      );

      if (!adjusted.isAfter(now) || adjusted.isAfter(horizonEnd)) {
        continue;
      }

      final route =
          campaign.campaignId == NotificationCampaignId.discoveryFeature
          ? resolveDiscoveryNotificationRoute(adjusted)
          : campaign.targetRoute;

      otherCandidates.add(
        PlannedNotification(
          id: campaign.id,
          campaignId: campaign.campaignId,
          category: campaign.category,
          scheduledAt: adjusted,
          payloadRoute: route,
        ),
      );
    }
  }

  otherCandidates.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

  final acceptedOtherTimes = <DateTime>[
    for (final sentAt in recentlySentAt)
      if (sentAt.difference(now).abs() <
          NotificationSchedulePolicy.rollingWindow)
        sentAt,
  ];
  final otherPlanned = <PlannedNotification>[];

  for (final candidate in otherCandidates) {
    final countInWindow = acceptedOtherTimes
        .where(
          (time) =>
              candidate.scheduledAt.difference(time).abs() <
              NotificationSchedulePolicy.rollingWindow,
        )
        .length;

    if (countInWindow >= otherWeeklyCap) continue;

    acceptedOtherTimes.add(candidate.scheduledAt);
    otherPlanned.add(candidate);
  }

  return [...dailyPlanned, ...otherPlanned]
    ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
}

DateTime _avoidDailyCollision({
  required DateTime candidate,
  required List<DateTime> dailyTimes,
  required int quietHoursStartHour,
  required int quietHoursEndHour,
}) {
  var current = candidate;
  for (var attempt = 0; attempt < 3; attempt++) {
    final collides = dailyTimes.any(
      (daily) =>
          daily.year == current.year &&
          daily.month == current.month &&
          daily.day == current.day &&
          current.difference(daily).abs() <
              NotificationSchedulePolicy.dailyCollisionGap,
    );
    if (!collides) break;
    current = adjustForQuietHours(
      current.add(NotificationSchedulePolicy.dailyCollisionGap),
      startHour: quietHoursStartHour,
      endHour: quietHoursEndHour,
    );
  }
  return current;
}

DateTime _candidateTimeForCampaign({
  required NotificationCampaign campaign,
  required DateTime now,
  required DateTime? lastAppOpenAt,
}) {
  return switch (campaign.campaignId) {
    NotificationCampaignId.dailyGame => DateTime(
      now.year,
      now.month,
      now.day + 1,
      19,
    ),
    NotificationCampaignId.discoveryFeature => DateTime(
      now.year,
      now.month,
      now.day + 2,
      18,
    ),
    NotificationCampaignId.reengagement => _reengagementCandidate(
      now: now,
      cooldown: campaign.cooldown,
      lastAppOpenAt: lastAppOpenAt,
    ),
    NotificationCampaignId.supportDonation => DateTime(
      now.year,
      now.month,
      now.day + 5,
      11,
    ),
    NotificationCampaignId.playReview => DateTime(
      now.year,
      now.month,
      now.day + 6,
      11,
    ),
  };
}

DateTime _reengagementCandidate({
  required DateTime now,
  required Duration cooldown,
  required DateTime? lastAppOpenAt,
}) {
  final base = lastAppOpenAt ?? now;
  final candidate = base.add(cooldown);
  if (candidate.isAfter(now)) return candidate;
  return DateTime(now.year, now.month, now.day + 1, 18);
}
