import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';

/// High-level notification categories exposed to users in settings.
enum NotificationCategory {
  dailyGame,
  discoveryAndReengagement,
  supportAndReview,
}

/// Stable identifiers for local scheduled notification campaigns.
enum NotificationCampaignId {
  reengagement,
  dailyGame,
  discoveryFeature,
  supportDonation,
  playReview,
}

/// Base notification ID reserved for upcoming daily challenge reminders (`1001..1007`).
const int dailyGameNotificationBaseId = 1001;

/// Number of consecutive days ahead scheduled for the daily challenge reminder.
const int dailyGameNotificationHorizonDays = 7;

/// Metadata describing a scheduled local notification campaign.
class const NotificationCampaign({
  required final int id,
  required final NotificationCampaignId campaignId,
  required final NotificationCategory category,
  required final Duration cooldown,
  required final String targetRoute,
  final bool requiresPlayStore = false,
});

/// Rotated destinations for the discovery feature campaign (plus Pokémon of the Day).
const discoveryNotificationRoutes = <String>[
  '/pokedex',
  '/regions',
  '/favorites',
];

/// Deterministically picks a discovery route for [date], rotating between
/// Pokémon of the Day and key app sections.
String resolveDiscoveryNotificationRoute(DateTime date) {
  final startOfYear = DateTime(date.year);
  final dayOfYear = date.difference(startOfYear).inDays.abs();
  final slot = dayOfYear % (discoveryNotificationRoutes.length + 1);
  if (slot == 0) {
    return '/pokemon/${pokemonOfTheDayIdForDate(date)}';
  }
  return discoveryNotificationRoutes[slot - 1];
}

/// Default local notification campaign catalog with non-spammy cooldowns.
const defaultNotificationCampaigns = <NotificationCampaign>[
  NotificationCampaign(
    id: dailyGameNotificationBaseId,
    campaignId: NotificationCampaignId.dailyGame,
    category: NotificationCategory.dailyGame,
    cooldown: Duration(days: 1),
    targetRoute: '/game',
  ),
  NotificationCampaign(
    id: 2001,
    campaignId: NotificationCampaignId.reengagement,
    category: NotificationCategory.discoveryAndReengagement,
    cooldown: Duration(days: 3),
    targetRoute: '/pokedex',
  ),
  NotificationCampaign(
    id: 2002,
    campaignId: NotificationCampaignId.discoveryFeature,
    category: NotificationCategory.discoveryAndReengagement,
    cooldown: Duration(days: 4),
    targetRoute: '/pokedex',
  ),
  NotificationCampaign(
    id: 3001,
    campaignId: NotificationCampaignId.supportDonation,
    category: NotificationCategory.supportAndReview,
    cooldown: Duration(days: 21),
    targetRoute: '/profile/about',
  ),
  NotificationCampaign(
    id: 3002,
    campaignId: NotificationCampaignId.playReview,
    category: NotificationCategory.supportAndReview,
    cooldown: Duration(days: 30),
    targetRoute: '/profile?action=rate',
    requiresPlayStore: true,
  ),
];

/// Stable Android notification channel ID for each [NotificationCategory].
String notificationChannelIdForCategory(NotificationCategory category) {
  return switch (category) {
    NotificationCategory.dailyGame => 'pokedata_daily_game',
    NotificationCategory.discoveryAndReengagement => 'pokedata_discovery',
    NotificationCategory.supportAndReview => 'pokedata_support_review',
  };
}
