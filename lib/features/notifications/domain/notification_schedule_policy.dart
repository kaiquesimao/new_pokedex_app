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
  static const int defaultWeeklyCap = 4;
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
/// - daily game suppression when today's challenge is already completed,
/// - per-campaign cooldowns (and `lastAppOpenAt` cooldown for `reengagement`),
/// - quiet hours adjustment,
/// - global rolling 7-day weekly cap.
List<PlannedNotification> planNotifications({
  required DateTime now,
  required NotificationPreferences preferences,
  required bool canOfferPlayStore,
  required bool dailyChallengeCompletedToday,
  DateTime? lastAppOpenAt,
  Map<NotificationCampaignId, DateTime> lastScheduledByCampaign = const {},
  List<DateTime> recentlySentAt = const [],
  List<NotificationCampaign> campaigns = defaultNotificationCampaigns,
  int weeklyCap = NotificationSchedulePolicy.defaultWeeklyCap,
  Duration horizon = NotificationSchedulePolicy.rollingWindow,
}) {
  if (weeklyCap <= 0) return const [];

  final horizonEnd = now.add(horizon);
  final candidates = <PlannedNotification>[];

  for (final campaign in campaigns) {
    if (!preferences.isCategoryEnabled(campaign.category)) continue;
    if (campaign.requiresPlayStore && !canOfferPlayStore) continue;

    if (campaign.campaignId == NotificationCampaignId.dailyGame &&
        dailyChallengeCompletedToday) {
      continue;
    }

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

    final adjusted = adjustForQuietHours(
      rawCandidate,
      startHour: preferences.quietHoursStartHour,
      endHour: preferences.quietHoursEndHour,
    );

    if (!adjusted.isAfter(now) || adjusted.isAfter(horizonEnd)) {
      continue;
    }

    final route = campaign.campaignId == NotificationCampaignId.discoveryFeature
        ? resolveDiscoveryNotificationRoute(adjusted)
        : campaign.targetRoute;

    candidates.add(
      PlannedNotification(
        id: campaign.id,
        campaignId: campaign.campaignId,
        category: campaign.category,
        scheduledAt: adjusted,
        payloadRoute: route,
      ),
    );
  }

  candidates.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

  final acceptedTimes = <DateTime>[
    for (final sentAt in recentlySentAt)
      if (sentAt.difference(now).abs() <
          NotificationSchedulePolicy.rollingWindow)
        sentAt,
  ];
  final planned = <PlannedNotification>[];

  for (final candidate in candidates) {
    final countInWindow = acceptedTimes
        .where(
          (time) =>
              candidate.scheduledAt.difference(time).abs() <
              NotificationSchedulePolicy.rollingWindow,
        )
        .length;

    if (countInWindow >= weeklyCap) continue;

    acceptedTimes.add(candidate.scheduledAt);
    planned.add(candidate);
  }

  return planned;
}

DateTime _candidateTimeForCampaign({
  required NotificationCampaign campaign,
  required DateTime now,
  required DateTime? lastAppOpenAt,
}) {
  return switch (campaign.campaignId) {
    NotificationCampaignId.dailyGame => _nextLocalOccurrence(
      now: now,
      hour: 19,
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

DateTime _nextLocalOccurrence({
  required DateTime now,
  required int hour,
}) {
  final today = DateTime(now.year, now.month, now.day, hour);
  if (today.isAfter(now)) return today;
  return DateTime(now.year, now.month, now.day + 1, hour);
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
