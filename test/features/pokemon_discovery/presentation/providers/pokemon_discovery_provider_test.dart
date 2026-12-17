import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/network/connectivity_service.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';
import 'package:pokedex_app/features/pokemon_discovery/presentation/providers/pokemon_discovery_provider.dart';
import 'package:pokedex_app/features/profile/domain/entities/profile_settings.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('PokemonOfTheDayNotifier', () {
    test('refreshes state only when the local calendar day changes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var now = DateTime(2026, 12, 17, 10);

      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          discoveryClockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);

      final initial = container.read(pokemonOfTheDayPickProvider);
      expect(initial.dateKey, '2026-12-17');
      expect(initial.pokemonId, pokemonOfTheDayIdForDate(now));

      now = DateTime(2026, 12, 17, 23, 59);
      expect(
        container.read(pokemonOfTheDayPickProvider.notifier).refreshIfDayChanged(),
        isFalse,
      );
      expect(container.read(pokemonOfTheDayPickProvider), initial);

      now = DateTime(2026, 12, 18, 0, 1);
      expect(
        container.read(pokemonOfTheDayPickProvider.notifier).refreshIfDayChanged(),
        isTrue,
      );
      final next = container.read(pokemonOfTheDayPickProvider);
      expect(next.dateKey, '2026-12-18');
      expect(next.pokemonId, pokemonOfTheDayIdForDate(now));
    });
  });

  group('pokemonOfTheDaySummaryProvider', () {
    test('loads summary for today and returns null on repository error', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final day = DateTime(2026, 12, 17);
      final expectedId = pokemonOfTheDayIdForDate(day);

      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          discoveryClockProvider.overrideWithValue(() => day),
          profileSettingsProvider.overrideWithBuild(
            (ref, notifier) => const ProfileSettings(),
          ),
          pokemonRepositoryProvider.overrideWithValue(
            _FakePokemonRepository(
              summary: PokemonSummary(
                id: expectedId,
                slug: 'pokemon-$expectedId',
                name: 'Pokemon $expectedId',
                types: const [PokemonType.electric],
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final loaded = await container.read(pokemonOfTheDaySummaryProvider.future);
      expect(loaded?.id, expectedId);

      final failingContainer = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          discoveryClockProvider.overrideWithValue(() => day),
          profileSettingsProvider.overrideWithBuild(
            (ref, notifier) => const ProfileSettings(),
          ),
          pokemonRepositoryProvider.overrideWithValue(
            _FakePokemonRepository(throwOnSummary: true),
          ),
        ],
      );
      addTearDown(failingContainer.dispose);

      final fallback = await failingContainer.read(
        pokemonOfTheDaySummaryProvider.future,
      );
      expect(fallback, isNull);
    });
  });

  group('RandomPokemonPickerNotifier', () {
    test('picks from filtered pool without repeating immediately', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          connectivityServiceProvider.overrideWithValue(_FakeConnectivity(true)),
          discoveryRandomProvider.overrideWithValue(Random(9)),
          pokemonFiltersProvider.overrideWith(
            () => _StubFiltersNotifier(
              const PokemonListFilters(typeFilter: PokemonType.water),
            ),
          ),
          pokemonListProvider.overrideWith(
            () => _StubListNotifier(
              const PokemonListState(catalogIds: [7, 8]),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final first = container.read(randomPokemonPickerProvider.notifier).pickNext();
      final second = container.read(randomPokemonPickerProvider.notifier).pickNext();

      expect(first, isNotNull);
      expect(second, isNotNull);
      expect(first!.isFiltered, isTrue);
      expect(second!.isFiltered, isTrue);
      expect(first.pokemonId, isIn([7, 8]));
      expect(second.pokemonId, isIn([7, 8]));
      expect(second.pokemonId, isNot(first.pokemonId));
    });

    test('returns null when offline and no cached list items exist', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          connectivityServiceProvider.overrideWithValue(_FakeConnectivity(false)),
          pokemonFiltersProvider.overrideWith(
            () => _StubFiltersNotifier(const PokemonListFilters()),
          ),
          pokemonListProvider.overrideWith(
            () => _StubListNotifier(const PokemonListState()),
          ),
        ],
      );
      addTearDown(container.dispose);

      expect(
        container.read(randomPokemonPickerProvider.notifier).pickNext(),
        isNull,
      );
    });
  });
}

class _StubFiltersNotifier extends PokemonFiltersNotifier {
  new(this._initial);
  final PokemonListFilters _initial;

  @override
  PokemonListFilters build() => _initial;
}

class _StubListNotifier extends PokemonListNotifier {
  new(this._initial);
  final PokemonListState _initial;

  @override
  PokemonListState build() => _initial;
}

class _FakeConnectivity implements ConnectivityService {
  new(this.isOnline);

  @override
  final bool isOnline;

  @override
  Stream<bool> get onlineStatus => Stream.value(isOnline);

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> refresh() async => isOnline;

  @override
  Future<void> dispose() async {}
}

class _FakePokemonRepository implements PokemonRepository {
  new({this.summary, this.throwOnSummary = false});

  final PokemonSummary? summary;
  final bool throwOnSummary;

  @override
  Future<PokemonSummary> getSummaryById(int id) async {
    if (throwOnSummary || summary == null) {
      throw Exception('summary error');
    }
    return summary!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
