import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/notifications/domain/notification_campaign.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:pokedex_app/features/notifications/domain/notification_schedule_policy.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';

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

  group('planNotifications (split caps & multi-day daily reminders)', () {
    final now = DateTime(2026, 12, 23, 10);

    test('schedules 7 daily reminders plus up to 4 non-daily reminders', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: false,
      );

      final daily = planned
          .where((item) => item.campaignId == NotificationCampaignId.dailyGame)
          .toList();
      final other = planned
          .where((item) => item.campaignId != NotificationCampaignId.dailyGame)
          .toList();

      expect(daily, hasLength(7));
      expect(
        daily.map((e) => e.id).toList(),
        [1001, 1002, 1003, 1004, 1005, 1006, 1007],
      );
      expect(daily.first.scheduledAt, DateTime(2026, 12, 23, 19));
      expect(other, hasLength(4));
    });

    test('starts daily reminders tomorrow when dailyChallengeCompletedToday is true', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: true,
      );

      final daily = planned
          .where((item) => item.campaignId == NotificationCampaignId.dailyGame)
          .toList();

      expect(daily, hasLength(6));
      expect(daily.first.scheduledAt, DateTime(2026, 12, 24, 19));
      expect(daily.last.scheduledAt, DateTime(2026, 12, 29, 19));
      expect(
        daily.any(
          (item) =>
              item.scheduledAt.year == 2026 &&
              item.scheduledAt.month == 12 &&
              item.scheduledAt.day == 23,
        ),
        isFalse,
      );
    });

    test('uses configured dailyReminderHour preset', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(dailyReminderHour: 14),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: false,
      );

      final daily = planned
          .where((item) => item.campaignId == NotificationCampaignId.dailyGame)
          .toList();
      expect(daily.first.scheduledAt, DateTime(2026, 12, 23, 14));
      expect(daily.every((item) => item.scheduledAt.hour == 14), isTrue);
    });

    test('avoids colliding non-daily reminder with same-day daily reminder', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(),
        canOfferPlayStore: true,
        dailyChallengeCompletedToday: false,
      );

      final daily = planned
          .where((item) => item.campaignId == NotificationCampaignId.dailyGame)
          .toList();
      final discovery = planned.firstWhere(
        (item) => item.campaignId == NotificationCampaignId.discoveryFeature,
      );
      final sameDayDaily = daily.firstWhere(
        (item) =>
            item.scheduledAt.year == discovery.scheduledAt.year &&
            item.scheduledAt.month == discovery.scheduledAt.month &&
            item.scheduledAt.day == discovery.scheduledAt.day,
      );

      expect(
        discovery.scheduledAt.difference(sameDayDaily.scheduledAt).abs(),
        greaterThanOrEqualTo(NotificationSchedulePolicy.dailyCollisionGap),
      );
    });

    test('counts recentlySentAt only toward non-daily rolling 7-day cap', () {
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

      final daily = planned
          .where((item) => item.campaignId == NotificationCampaignId.dailyGame)
          .toList();
      final other = planned
          .where((item) => item.campaignId != NotificationCampaignId.dailyGame)
          .toList();

      expect(daily, hasLength(7));
      expect(other, hasLength(2));
    });

    test('skips playReview when canOfferPlayStore is false', () {
      final planned = planNotifications(
        now: now,
        preferences: const NotificationPreferences(dailyGameReminders: false),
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

    test('respects per-campaign lastScheduledAt cooldown for non-daily campaigns', () {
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

    test('rotates discovery route across Pokémon of the Day and core screens', () {
      final dates = [
        DateTime(2026, 12, 23),
        DateTime(2026, 12, 24),
        DateTime(2026, 12, 25),
        DateTime(2026, 12, 26),
      ];
      final routes = dates.map(resolveDiscoveryNotificationRoute).toSet();
      expect(routes.contains('/pokedex'), isTrue);
      expect(routes.contains('/regions'), isTrue);
      expect(routes.contains('/favorites'), isTrue);
      expect(
        dates.any(
          (d) =>
              resolveDiscoveryNotificationRoute(d) ==
              '/pokemon/${pokemonOfTheDayIdForDate(d)}',
        ),
        isTrue,
      );
    });
  });
}
