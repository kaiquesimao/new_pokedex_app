import 'dart:math';

import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';

/// Candidate pool resolved for "Surprise me" random discovery.
class const RandomPokemonSelection({
  required final List<int> candidateIds,
  required final bool isFiltered,
});

/// Picks a random Pokémon ID from [candidateIds] when non-empty, or uniformly
/// from `1..maxPokemonId` otherwise.
///
/// Avoids returning [excludeId] when more than one distinct choice exists.
int pickRandomPokemonId({
  List<int> candidateIds = const [],
  int? excludeId,
  int maxPokemonId = kNationalDexMaxId,
  Random? random,
}) {
  final rng = random ?? Random();
  final candidates = <int>[
    for (final id in <int>{for (final id in candidateIds) if (id > 0) id}) id,
  ];

  if (candidates.isNotEmpty) {
    final pool = excludeId != null && candidates.length > 1
        ? candidates.where((id) => id != excludeId).toList()
        : candidates;
    return pool[rng.nextInt(pool.length)];
  }

  if (maxPokemonId < 1) {
    throw ArgumentError.value(
      maxPokemonId,
      'maxPokemonId',
      'Must be at least 1.',
    );
  }

  if (excludeId != null &&
      excludeId >= 1 &&
      excludeId <= maxPokemonId &&
      maxPokemonId > 1) {
    final value = rng.nextInt(maxPokemonId - 1) + 1;
    return value >= excludeId ? value + 1 : value;
  }

  return rng.nextInt(maxPokemonId) + 1;
}

/// Resolves the candidate pool for random discovery based on active filters,
/// current list state, and connectivity.
RandomPokemonSelection resolveRandomPokemonCandidates({
  required PokemonListFilters filters,
  required PokemonListState listState,
  required bool isOnline,
}) {
  if (filters.hasStructuralFilters && !filters.hasSearch) {
    final hasSummaryOnlyFilters =
        filters.weakness != null ||
        filters.heightBucket != null ||
        filters.weightBucket != null;
    final candidates = hasSummaryOnlyFilters
        ? (listState.items.isNotEmpty
              ? listState.items.map((item) => item.id).toList()
              : listState.catalogIds)
        : (listState.catalogIds.isNotEmpty
              ? listState.catalogIds
              : listState.items.map((item) => item.id).toList());
    return RandomPokemonSelection(
      candidateIds: candidates,
      isFiltered: true,
    );
  }

  if (!isOnline) {
    return RandomPokemonSelection(
      candidateIds: listState.items.map((item) => item.id).toList(),
      isFiltered: false,
    );
  }

  return const RandomPokemonSelection(
    candidateIds: [],
    isFiltered: false,
  );
}
