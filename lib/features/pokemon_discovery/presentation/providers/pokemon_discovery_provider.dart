import 'dart:math';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/random_pokemon_picker.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';

/// Clock source for Pokémon of the Day resolution; overridable in tests.
final discoveryClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// RNG source for "Surprise me" selection; overridable in tests.
final discoveryRandomProvider = Provider<Random>((ref) => Random());

/// Holds the current local calendar day's deterministic Pokémon pick.
class PokemonOfTheDayNotifier extends Notifier<DailyPokemonPick> {
  @override
  DailyPokemonPick build() {
    final now = ref.watch(discoveryClockProvider);
    return resolvePokemonOfTheDay(now());
  }

  /// Recomputes today's pick if the local calendar date rolled over.
  bool refreshIfDayChanged() {
    final next = resolvePokemonOfTheDay(ref.read(discoveryClockProvider)());
    if (next == state) return false;

    state = next;
    return true;
  }
}

final pokemonOfTheDayPickProvider =
    NotifierProvider<PokemonOfTheDayNotifier, DailyPokemonPick>(
      PokemonOfTheDayNotifier.new,
    );

/// Summary for today's Pokémon of the Day. Returns `null` when unavailable
/// (e.g., offline and uncached) so the home list stays resilient.
final pokemonOfTheDaySummaryProvider = FutureProvider<PokemonSummary?>((
  ref,
) async {
  final pick = ref.watch(pokemonOfTheDayPickProvider);
  ref.watch(profileSettingsProvider.select((settings) => settings.appLanguage));

  try {
    return await ref
        .read(pokemonRepositoryProvider)
        .getSummaryById(pick.pokemonId);
  } on Object {
    return null;
  }
});

/// Outcome returned when picking a random Pokémon via "Surprise me".
@immutable
class const RandomPokemonChoice({
  required final int pokemonId,
  required final bool isFiltered,
}) {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is RandomPokemonChoice &&
            other.pokemonId == pokemonId &&
            other.isFiltered == isFiltered;
  }

  @override
  int get hashCode => Object.hash(pokemonId, isFiltered);
}

/// Picks random Pokémon IDs while avoiding consecutive immediate repeats.
class RandomPokemonPickerNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  RandomPokemonChoice? pickNext() {
    final filters = ref.read(pokemonFiltersProvider);
    final listState = ref.read(pokemonListProvider);
    final isOnline = ref.read(connectivityServiceProvider).isOnline;
    final selection = resolveRandomPokemonCandidates(
      filters: filters,
      listState: listState,
      isOnline: isOnline,
    );

    if (selection.isFiltered && selection.candidateIds.isEmpty) return null;
    if (!isOnline && selection.candidateIds.isEmpty) return null;

    final dailyId = ref.read(pokemonOfTheDayPickProvider).pokemonId;
    final excludeId = state ?? (selection.isFiltered ? null : dailyId);
    final pickedId = pickRandomPokemonId(
      candidateIds: selection.candidateIds,
      excludeId: excludeId,
      random: ref.read(discoveryRandomProvider),
    );
    state = pickedId;
    return RandomPokemonChoice(
      pokemonId: pickedId,
      isFiltered: selection.isFiltered,
    );
  }
}

final randomPokemonPickerProvider =
    NotifierProvider<RandomPokemonPickerNotifier, int?>(
      RandomPokemonPickerNotifier.new,
    );
