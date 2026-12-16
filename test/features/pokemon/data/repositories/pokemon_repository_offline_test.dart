import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/errors/app_exception.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/game_text_resolver.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';
import 'package:pokedex_app/core/network/poke_api_client.dart';
import 'package:pokedex_app/core/network/poke_api_limits.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_models.dart';
import 'package:pokedex_app/features/pokemon/data/repositories/pokemon_repository_impl.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';

class _FailingRemoteDataSource extends PokemonRemoteDataSource {
  new() : super(_ThrowingClient());

  @override
  Future<PokemonListResponse> fetchPokemonList({
    int offset = 0,
    int limit = 20,
  }) {
    throw const NetworkException();
  }
}

class _ServiceUnavailableRemoteDataSource extends PokemonRemoteDataSource {
  new(this.listResults) : super(_ThrowingClient());

  final List<NamedApiResource> listResults;
  int speciesCallCount = 0;

  @override
  Future<PokemonListResponse> fetchPokemonList({
    int offset = 0,
    int limit = 20,
  }) async {
    return PokemonListResponse(
      count: listResults.length,
      results: listResults,
    );
  }

  @override
  Future<PokemonSpeciesResponse> fetchPokemonSpecies(int id) async {
    speciesCallCount++;
    throw const ServiceUnavailableException(statusCode: 504);
  }
}

class _ThrowingClient implements PokeApiClient {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw const NetworkException();
  }
}

void main() {
  late AppDatabase db;
  late PokemonRepositoryImpl repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final local = PokemonLocalDataSource(db);
    await local.saveSummary(
      const PokemonSummary(
        id: 25,
        slug: 'pikachu',
        name: 'pikachu',
        types: [],
        spriteUrl: 'https://example.com/pikachu.png',
      ),
    );
    repository = PokemonRepositoryImpl(
      remote: _FailingRemoteDataSource(),
      local: local,
      gameTextResolver: GameTextResolver(
        machineTranslation: InMemoryMachineTranslationBackend(),
        fetchResourceEntries: (_, _) async => [],
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'getPokemonListSlice falls back to cached summaries when offline',
    () async {
      final slice = await repository.getPokemonListSlice(offset: 0);

      expect(slice.fromCache, isTrue);
      expect(slice.ids, [25]);
      expect(slice.totalCount, 1);
      expect(repository.takeOfflineFallbackUsed(), isTrue);
    },
  );

  test('getPokemonListSlice throws when offline with empty cache', () async {
    await db.delete(db.cachedPokemonEntries).go();

    expect(
      () => repository.getPokemonListSlice(offset: 0),
      throwsA(isA<OfflineEmptyCacheException>()),
    );
  });

  test('getSummaryById returns cached data when offline', () async {
    final summary = await repository.getSummaryById(25);

    expect(summary.slug, 'pikachu');
    expect(summary.name, 'Pikachu');
  });

  test(
    'warmPokemonNameIndex swallows 504 and aborts early after repeated failures',
    () async {
      final listResults = List.generate(
        25,
        (i) => NamedApiResource(
          name: 'pokemon-${i + 1}',
          url: 'https://pokeapi.co/api/v2/pokemon/${i + 1}/',
        ),
      );
      final remote = _ServiceUnavailableRemoteDataSource(listResults);
      final repo = PokemonRepositoryImpl(
        remote: remote,
        local: PokemonLocalDataSource(db),
        gameTextResolver: GameTextResolver(
          machineTranslation: InMemoryMachineTranslationBackend(),
          fetchResourceEntries: (_, _) async => [],
        ),
      );

      await repo.warmPokemonNameIndex();

      // Up to pokeApiMaxConcurrentRequests + maxConsecutiveFailures - 1
      // in-flight/early fetches may run before the 5th failure trips abort.
      expect(
        remote.speciesCallCount,
        lessThanOrEqualTo(pokeApiMaxConcurrentRequests + 4),
      );
      expect(remote.speciesCallCount, lessThan(listResults.length));
    },
  );

  test(
    'getAbilityDisplayName and getEggGroupDisplayName return null on 504',
    () async {
      final repo = PokemonRepositoryImpl(
        remote: _FailingRemoteDataSource(),
        local: PokemonLocalDataSource(db),
        gameTextResolver: GameTextResolver(
          machineTranslation: InMemoryMachineTranslationBackend(),
          fetchResourceEntries: (resource, slug) {
            if (resource == ApiLoadTarget.ability ||
                resource == ApiLoadTarget.eggGroup) {
              throw const ServiceUnavailableException(statusCode: 504);
            }
            return Future.syncValue([]);
          },
        ),
      );

      expect(await repo.getAbilityDisplayName('static', 'en'), isNull);
      expect(await repo.getEggGroupDisplayName('plant', 'en'), isNull);
    },
  );
}
