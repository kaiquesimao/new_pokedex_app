import 'package:flutter/foundation.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/game_catalog_entry.dart';

/// Output of [chooseDailyChallenge], mirroring the Worker's `RoundSelection`.
@immutable
class DailyChallengeSelection {
  new({
    required this.target,
    required List<GameCatalogEntry> options,
  }) : options = List.unmodifiable(options);

  final GameCatalogEntry target;
  final List<GameCatalogEntry> options;
}

/// Deterministic Dart port of the Cloudflare Worker's `chooseDailyChallenge`
/// in `cloudflare/guess-the-pokemon/src/catalog.ts`.
///
/// Uses seed `pokedata:daily-quiz:$dateKey` across the full catalog sorted by
/// ascending `speciesId` (not filtered by difficulty), so it stays distinct
/// from Home's `pokedata:potd:$dateKey` while matching the Worker 100% offline.
///
/// Every 32-bit operation is masked with `& 0xFFFFFFFF` and multiplied via
/// [_imul32] to preserve exact bit parity across Dart VM, Dart2JS, and Wasm.
DailyChallengeSelection chooseDailyChallenge(
  String dateKey,
  List<GameCatalogEntry> catalog,
) {
  if (dateKey.isEmpty || dateKey.trim() != dateKey) {
    throw ArgumentError.value(dateKey, 'dateKey', 'Must be non-empty');
  }
  final candidates = List<GameCatalogEntry>.from(catalog)
    ..sort((left, right) => left.speciesId.compareTo(right.speciesId));
  if (candidates.length < 4) {
    throw ArgumentError('Catalog must contain at least four entries.');
  }

  final random = _SeededRandom('pokedata:daily-quiz:$dateKey');
  final shuffled = _shuffle(candidates, random);
  final selected = shuffled.sublist(0, 4);
  final targetIndex = (random.nextDouble() * selected.length).floor();
  final target = selected[targetIndex];
  final options = _shuffle(selected, random);

  return DailyChallengeSelection(target: target, options: options);
}

class _SeededRandom {
  new(String seed) : _state = _fnv1a32(seed) {
    if (_state == 0) _state = 0x9E3779B9;
  }

  int _state;

  /// Mulberry32 PRNG matching the Worker's `seededRandom`.
  double nextDouble() {
    _state = (_state + 0x6D2B79F5) & 0xFFFFFFFF;
    var result = _imul32(
      (_state ^ (_state >>> 15)) & 0xFFFFFFFF,
      (1 | _state) & 0xFFFFFFFF,
    );
    final mixed = _imul32(
      (result ^ (result >>> 7)) & 0xFFFFFFFF,
      (61 | result) & 0xFFFFFFFF,
    );
    result = (result ^ ((result + mixed) & 0xFFFFFFFF)) & 0xFFFFFFFF;
    return ((result ^ (result >>> 14)) & 0xFFFFFFFF) / 4294967296.0;
  }
}

/// FNV-1a 32-bit hash over UTF-16 code units matching JS `charCodeAt`.
int _fnv1a32(String value) {
  var result = 2166136261;
  for (var index = 0; index < value.length; index++) {
    result = (result ^ value.codeUnitAt(index)) & 0xFFFFFFFF;
    result = _imul32(result, 16777619);
  }
  return result & 0xFFFFFFFF;
}

/// Exact 32-bit wrapping multiplication matching `Math.imul` without losing
/// precision on JS doubles or overflowing in Wasm.
int _imul32(int a, int b) {
  final ah = (a >>> 16) & 0xFFFF;
  final al = a & 0xFFFF;
  final bh = (b >>> 16) & 0xFFFF;
  final bl = b & 0xFFFF;
  final low = al * bl;
  final mid = ((ah * bl) + (al * bh)) & 0xFFFF;
  return (low + (mid << 16)) & 0xFFFFFFFF;
}

List<T> _shuffle<T>(List<T> items, _SeededRandom random) {
  final result = List<T>.from(items);
  for (var index = result.length - 1; index > 0; index--) {
    final swapIndex = (random.nextDouble() * (index + 1)).floor();
    final tmp = result[index];
    result[index] = result[swapIndex];
    result[swapIndex] = tmp;
  }
  return result;
}
