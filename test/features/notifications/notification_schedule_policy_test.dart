import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/notifications/domain/notification_campaign.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:pokedex_app/features/notifications/domain/notification_schedule_policy.dart';

void main() {
  group('adjustForQuietHours', () {
    test('shifts 23:30 to next day at 09:00', () {
      final candidate = DateTime(2026, 12, 23, 23, 30);
      final adjusted = adjustForQuietHours(candidate);
      expect(adjusted, DateTime(2026, 12, 24, 9));
    });

    test('shifts 05:00 to same day at 09:00', () {
      final candidate = DateTime(2026, 12, 23, 5);
      final adjusted = adjustForQuietHours(candidate);
      expect(adjusted, DateTime(2026, 12, 23, 9));
    });

    test('leaves 14:00 unchanged', () {
      final candidate = DateTime(2026, 12, 23, 14, 15);
      final adjusted = adjustForQuietHours(candidate);
      expect(adjusted, candidate);
    });

    test('shifts boundary 22:00 and keeps boundary 09:00', () {
      expect(
        adjustForQuietHours(DateTime(2026, 12, 23, 22)),
        DateTime(2026, 12, 24, 9),
      );
      expect(
        adjustForQuietHours(DateTime(2026, 12, 23, 9)),
        DateTime(2026, 12, 23, 9),
      );
    });
  });

  group('planNotifications', () {
    final now = DateTime(2026, 12, 23, 10);

    test('enforces global weekly cap of 4 notifications in 7 days', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: false,
      );

      expect(planned, hasLength(4));
      expect(
        planned.map((item) => item.campaignId).toList(),
        [
          NotificationCampaignId.dailyGame,
          NotificationCampaignId.discoveryFeature,
          NotificationCampaignId.reengagement,
          NotificationCampaignId.supportDonation,
        ],
      );
    });

    test('counts recentlySentAt toward rolling 7-day cap', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: false,
        recentlySentAt: [
          now.subtract(const Duration(hours: 2)),
          now.subtract(const Duration(hours: 4)),
        ],
      );

      expect(planned, hasLength(2));
      expect(
        planned.map((item) => item.campaignId).toList(),
        [
          NotificationCampaignId.dailyGame,
          NotificationCampaignId.discoveryFeature,
        ],
      );
    });

    test('allows later notifications once older sends roll past 7 days', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: false,
        recentlySentAt: [
          now.subtract(const Duration(days: 1)),
          now.subtract(const Duration(days: 2)),
        ],
      );

      final allTimes = [
        now.subtract(const Duration(days: 2)),
        now.subtract(const Duration(days: 1)),
        ...planned.map((item) => item.scheduledAt),
      ]..sort();

      for (final time in allTimes) {
        final inWindow = allTimes
            .where(
              (other) =>
                  !other.isBefore(time) &&
                  other.difference(time) <
                      NotificationSchedulePolicy.rollingWindow,
            )
            .length;
        expect(inWindow, lessThanOrEqualTo(4));
      }
      expect(planned, hasLength(4));
    });

    test('skips dailyGame when dailyChallengeCompletedToday is true', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: true,
      );

      expect(
        planned.any(
          (item) => item.campaignId == NotificationCampaignId.dailyGame,
        ),
        isFalse,
      );
    });

    test('skips playReview when canOfferPlayStore is false', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(
          dailyGameReminders: false,
        ),
        canOfferPlayStore: false,
        dailyChallengeCompletedToday: false,
      );

      expect(
        planned.any(
          (item) => item.campaignId == NotificationCampaignId.playReview,
        ),
        isFalse,
      );
    });

    test('respects per-campaign lastScheduledAt cooldown', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: false,
        lastScheduledByCampaign: {
          NotificationCampaignId.supportDonation: now.subtract(
            const Duration(days: 10),
          ),
          NotificationCampaignId.discoveryFeature: now.subtract(
            const Duration(days: 2),
          ),
        },
      );

      final ids = planned.map((item) => item.campaignId).toSet();
      expect(ids.contains(NotificationCampaignId.supportDonation), isFalse);
      expect(ids.contains(NotificationCampaignId.discoveryFeature), isFalse);
      expect(ids.contains(NotificationCampaignId.dailyGame), isTrue);
      expect(ids.contains(NotificationCampaignId.playReview), isTrue);
    });

    test('respects lastAppOpenAt cooldown for reengagement', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: false,
        lastAppOpenAt: now.subtract(const Duration(days: 1)),
      );

      expect(
        planned.any(
          (item) => item.campaignId == NotificationCampaignId.reengagement,
        ),
        isFalse,
      );
    });

    test('rotates discovery route across valid routes', () {
      final routes = {
        resolveDiscoveryNotificationRoute(DateTime(2026, 12, 23)),
        resolveDiscoveryNotificationRoute(DateTime(2026, 12, 24)),
        resolveDiscoveryNotificationRoute(DateTime(2026, 12, 25)),
      };
      expect(routes, discoveryNotificationRoutes.toSet());
    });
  });
}
