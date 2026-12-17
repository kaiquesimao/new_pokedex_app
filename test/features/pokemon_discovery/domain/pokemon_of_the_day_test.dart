import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';

void main() {
  group('localDateKey', () {
    test('zero-pads year, month, and day', () {
      expect(localDateKey(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
      expect(localDateKey(DateTime(2026, 12, 17)), '2026-12-17');
    });
  });

  group('pokemonOfTheDayIdForDate', () {
    test('is deterministic for the same local calendar day', () {
      final morning = DateTime(2026, 12, 17, 0, 5);
      final night = DateTime(2026, 12, 17, 23, 59, 59);

      final idMorning = pokemonOfTheDayIdForDate(morning);
      final idNight = pokemonOfTheDayIdForDate(night);

      expect(idMorning, idNight);
      expect(idMorning, inInclusiveRange(1, kNationalDexMaxId));
    });

    test('produces varied IDs within 1..1025 across consecutive days', () {
      final ids = <int>{};
      final start = DateTime(2026);
      for (var day = 0; day < 30; day++) {
        final id = pokemonOfTheDayIdForDate(start.add(Duration(days: day)));
        expect(id, inInclusiveRange(1, kNationalDexMaxId));
        ids.add(id);
      }

      expect(ids.length, greaterThan(20));
    });

    test('rejects non-positive maxPokemonId', () {
      expect(
        () => pokemonOfTheDayIdForDate(DateTime(2026, 12, 17), maxPokemonId: 0),
        throwsArgumentError,
      );
    });

    test('resolvePokemonOfTheDay pairs dateKey with deterministic id', () {
      final date = DateTime(2026, 7, 4, 14, 30);
      final pick = resolvePokemonOfTheDay(date);

      expect(pick.dateKey, '2026-07-04');
      expect(pick.pokemonId, pokemonOfTheDayIdForDate(date));
    });
  });
}
