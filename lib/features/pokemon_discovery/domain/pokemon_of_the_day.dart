import 'package:flutter/foundation.dart' show immutable;

/// Highest base National Pokédex species ID (Gen 1–9).
const int kNationalDexMaxId = 1025;

/// Deterministic Pokémon pick for a local calendar day (`YYYY-MM-DD`).
@immutable
class const DailyPokemonPick({
  required final int pokemonId,
  required final String dateKey,
}) {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DailyPokemonPick &&
            other.pokemonId == pokemonId &&
            other.dateKey == dateKey;
  }

  @override
  int get hashCode => Object.hash(pokemonId, dateKey);
}

/// Formats [date] as a zero-padded local calendar key (`YYYY-MM-DD`).
String localDateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Deterministically maps [date] to a National Dex ID in `1..maxPokemonId`.
///
/// Uses a 32-bit Jenkins one-at-a-time hash without multiplication so the
/// result is identical across Dart VM and Dart2JS web builds.
int pokemonOfTheDayIdForDate(
  DateTime date, {
  int maxPokemonId = kNationalDexMaxId,
}) {
  if (maxPokemonId < 1) {
    throw ArgumentError.value(
      maxPokemonId,
      'maxPokemonId',
      'Must be at least 1.',
    );
  }

  final hash = _jenkinsHash32('pokedata:potd:${localDateKey(date)}');
  return (hash % maxPokemonId) + 1;
}

/// Resolves both the local date key and deterministic Pokémon ID for [date].
DailyPokemonPick resolvePokemonOfTheDay(
  DateTime date, {
  int maxPokemonId = kNationalDexMaxId,
}) {
  final key = localDateKey(date);
  return DailyPokemonPick(
    pokemonId: pokemonOfTheDayIdForDate(date, maxPokemonId: maxPokemonId),
    dateKey: key,
  );
}

int _jenkinsHash32(String input) {
  var hash = 0;
  for (var i = 0; i < input.length; i++) {
    hash = (hash + input.codeUnitAt(i)) & 0xffffffff;
    hash = (hash + ((hash << 10) & 0xffffffff)) & 0xffffffff;
    hash ^= hash >>> 6;
  }
  hash = (hash + ((hash << 3) & 0xffffffff)) & 0xffffffff;
  hash ^= hash >>> 11;
  hash = (hash + ((hash << 15) & 0xffffffff)) & 0xffffffff;
  return hash;
}
