import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/network/connectivity_service.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/providers/firebase_providers.dart';

/// Analytics facade. Uses Firebase when bootstrap is available.
abstract class AppAnalytics {
  void pokemonViewed({required int pokemonId, required String name});

  void filterType({String? typeName});

  void sortChanged({required String sortLabel});

  void favoriteToggled({required int pokemonId, required bool isFavorite});

  void regionOpened({required String regionName});

  void supportPromptShown({required String trigger});

  void supportPromptDismissed({required String trigger});

  void supportDonationClicked({required String source});

  void supportRateClicked({required String source});

  void pokemonOfTheDayOpened({required int pokemonId, required String dateKey});

  void randomPokemonOpened({required int pokemonId, required bool filtered});

  void pokemonShared({
    required int pokemonId,
    required String name,
    required String method,
  });
}

class const NoOpAppAnalytics() implements AppAnalytics {
  @override
  void pokemonViewed({required int pokemonId, required String name}) {
    _log('pokemon_viewed', {'pokemon_id': pokemonId, 'name': name});
  }

  @override
  void filterType({String? typeName}) {
    _log('filter_type', {'type': typeName ?? 'all'});
  }

  @override
  void sortChanged({required String sortLabel}) {
    _log('sort_changed', {'sort': sortLabel});
  }

  @override
  void favoriteToggled({required int pokemonId, required bool isFavorite}) {
    _log('favorite_toggled', {
      'pokemon_id': pokemonId,
      'is_favorite': isFavorite,
    });
  }

  @override
  void regionOpened({required String regionName}) {
    _log('region_opened', {'region': regionName});
  }

  @override
  void supportPromptShown({required String trigger}) {
    _log('support_prompt_shown', {'trigger': trigger});
  }

  @override
  void supportPromptDismissed({required String trigger}) {
    _log('support_prompt_dismissed', {'trigger': trigger});
  }

  @override
  void supportDonationClicked({required String source}) {
    _log('support_donation_clicked', {'source': source});
  }

  @override
  void supportRateClicked({required String source}) {
    _log('support_rate_clicked', {'source': source});
  }

  @override
  void pokemonOfTheDayOpened({required int pokemonId, required String dateKey}) {
    _log('pokemon_of_the_day_opened', {
      'pokemon_id': pokemonId,
      'date_key': dateKey,
    });
  }

  @override
  void randomPokemonOpened({required int pokemonId, required bool filtered}) {
    _log('random_pokemon_opened', {
      'pokemon_id': pokemonId,
      'filtered': filtered,
    });
  }

  @override
  void pokemonShared({
    required int pokemonId,
    required String name,
    required String method,
  }) {
    _log('pokemon_shared', {
      'pokemon_id': pokemonId,
      'name': name,
      'method': method,
    });
  }

  void _log(String event, Map<String, Object?> params) {
    if (kDebugMode) {
      debugPrint('[Analytics] $event $params');
    }
  }
}

class FirebaseAppAnalytics(
  final FirebaseAnalytics _analytics,
  final ConnectivityService _connectivity,
) implements AppAnalytics {
  void _logEvent({required String name, Map<String, Object>? parameters}) {
    if (!_connectivity.isOnline) return;
    unawaited(_analytics.logEvent(name: name, parameters: parameters));
  }

  @override
  void pokemonViewed({required int pokemonId, required String name}) {
    _logEvent(
      name: 'pokemon_viewed',
      parameters: {'pokemon_id': pokemonId, 'name': name},
    );
  }

  @override
  void filterType({String? typeName}) {
    _logEvent(name: 'filter_type', parameters: {'type': typeName ?? 'all'});
  }

  @override
  void sortChanged({required String sortLabel}) {
    _logEvent(name: 'sort_changed', parameters: {'sort': sortLabel});
  }

  @override
  void favoriteToggled({required int pokemonId, required bool isFavorite}) {
    _logEvent(
      name: 'favorite_toggled',
      parameters: {
        'pokemon_id': pokemonId,
        'is_favorite': isFavorite ? 'true' : 'false',
      },
    );
  }

  @override
  void regionOpened({required String regionName}) {
    _logEvent(name: 'region_opened', parameters: {'region': regionName});
  }

  @override
  void supportPromptShown({required String trigger}) {
    _logEvent(name: 'support_prompt_shown', parameters: {'trigger': trigger});
  }

  @override
  void supportPromptDismissed({required String trigger}) {
    _logEvent(
      name: 'support_prompt_dismissed',
      parameters: {'trigger': trigger},
    );
  }

  @override
  void supportDonationClicked({required String source}) {
    _logEvent(
      name: 'support_donation_clicked',
      parameters: {'source': source},
    );
  }

  @override
  void supportRateClicked({required String source}) {
    _logEvent(
      name: 'support_rate_clicked',
      parameters: {'source': source},
    );
  }

  @override
  void pokemonOfTheDayOpened({required int pokemonId, required String dateKey}) {
    _logEvent(
      name: 'pokemon_of_the_day_opened',
      parameters: {'pokemon_id': pokemonId, 'date_key': dateKey},
    );
  }

  @override
  void randomPokemonOpened({required int pokemonId, required bool filtered}) {
    _logEvent(
      name: 'random_pokemon_opened',
      parameters: {
        'pokemon_id': pokemonId,
        'filtered': filtered ? 'true' : 'false',
      },
    );
  }

  @override
  void pokemonShared({
    required int pokemonId,
    required String name,
    required String method,
  }) {
    _logEvent(
      name: 'pokemon_shared',
      parameters: {
        'pokemon_id': pokemonId,
        'name': name,
        'method': method,
      },
    );
  }
}

final appAnalyticsProvider = Provider<AppAnalytics>((ref) {
  final bootstrap = ref.watch(firebaseBootstrapProvider);
  if (bootstrap.isAvailable) {
    return FirebaseAppAnalytics(
      FirebaseAnalytics.instance,
      ref.watch(connectivityServiceProvider),
    );
  }
  return const NoOpAppAnalytics();
});
