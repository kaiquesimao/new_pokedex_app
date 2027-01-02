import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/locale/game_text_resolver.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';
import 'package:pokedex_app/core/network/poke_api_client.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_models.dart';
import 'package:pokedex_app/features/pokemon/data/repositories/pokemon_repository_impl.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';

class _StubClient implements PokeApiClient {
  int fetchPokemonCalls = 0;

  @override
  Future<PokemonResponse> getPokemon(int id) async {
    fetchPokemonCalls++;
    return PokemonResponse.fromJson({
      'id': id,
      'name': 'charizard',
      'height': 17,
      'weight': 905,
      'is_mega': false,
      'species_id': id,
      'types': [
        {
          'slot': 1,
          'type': {'name': 'fire'},
        },
        {
          'slot': 2,
          'type': {'name': 'flying'},
        },
      ],
      'stats': [
        {
          'base_stat': 78,
          'stat': {'name': 'hp'},
        },
      ],
      'abilities': [
        {
          'is_hidden': false,
          'ability': {'name': 'blaze'},
        },
      ],
      'moves': [
        {
          'move': {'name': 'flamethrower'},
          'version_group_details': [
            {
              'level_learned_at': 36,
              'move_learn_method': {'name': 'level-up'},
              'version_group': {'name': 'scarlet-violet'},
            },
          ],
        },
        {
          'move': {'name': 'fire-blast'},
          'version_group_details': [
            {
              'level_learned_at': 0,
              'move_learn_method': {'name': 'machine'},
              'version_group': {'name': 'scarlet-violet'},
            },
          ],
        },
      ],
    });
  }

  @override
  Future<PokemonSpeciesResponse> getPokemonSpecies(int id) async {
    return PokemonSpeciesResponse.fromJson({
      'id': id,
      'names': [
        {
          'name': 'Charizard',
          'language': {'name': 'en'},
        },
      ],
      'gender_rate': 1,
      'capture_rate': 45,
      'base_happiness': 50,
      'hatch_counter': 20,
      'egg_groups': [
        {'name': 'monster'},
      ],
      'genera': [
        {
          'genus': 'Flame Pokémon',
          'language': {'name': 'en'},
        },
      ],
      'evolution_chain': null,
      'varieties': const <dynamic>[],
    });
  }

  @override
  Future<Map<String, dynamic>> getAbility(String name) async => {
    'names': [
      {
        'name': 'Blaze',
        'language': {'name': 'en'},
      },
    ],
  };

  @override
  Future<Map<String, dynamic>> fetchEggGroup(String name) async => {
    'names': [
      {
        'name': 'Monster',
        'language': {'name': 'en'},
      },
    ],
  };

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late AppDatabase db;
  late PokemonLocalDataSource local;
  late _StubClient client;
  late PokemonRepositoryImpl repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    local = PokemonLocalDataSource(db);
    client = _StubClient();
    final remote = PokemonRemoteDataSource(client);
    final resolver = GameTextResolver(
      machineTranslation: InMemoryMachineTranslationBackend(),
      fetchResourceEntries: (resource, slug) async => const [],
    );
    repo = PokemonRepositoryImpl(
      remote: remote,
      local: local,
      gameTextResolver: resolver,
    );
  });

  tearDown(() async {
    await db.close();
  });

  test('Drift cache round-trips moves losslessly', () async {
    final original = await client.getPokemon(6);
    await local.savePokemonResponse(original);

    final reloaded = await local.getPokemonResponse(6, allowStale: true);
    expect(reloaded, isNotNull);
    expect(reloaded!.moves.length, 2);
    expect(reloaded.moves[0].slug, 'flamethrower');
    expect(reloaded.moves[0].learnMethod, MoveLearnMethod.levelUp);
    expect(reloaded.moves[0].levelLearnedAt, 36);
    expect(reloaded.moves[1].slug, 'fire-blast');
    expect(reloaded.moves[1].learnMethod, MoveLearnMethod.machine);
  });

  test('getPokemonDetail preserves moves across enrichment and refreshes legacy cache', () async {
    // Seed a legacy cache entry with empty moves.
    await db.upsertDetail(
      id: 6,
      detailJson: '{"id":6,"name":"charizard","height":17,"weight":905,"types":[{"slot":1,"type":{"name":"fire"}}],"stats":[{"base_stat":78,"stat":{"name":"hp"}}],"abilities":[{"is_hidden":false,"ability":{"name":"blaze"}}]}',
    );

    final detail = await repo.getPokemonDetail(6);
    expect(client.fetchPokemonCalls, 1);
    expect(detail.moves.length, 2);
    expect(detail.moves.map((m) => m.slug), containsAll(['flamethrower', 'fire-blast']));

    // Subsequent read serves moves from Drift cache without re-fetching.
    final cachedDetail = await repo.getPokemonDetail(6);
    expect(client.fetchPokemonCalls, 1);
    expect(cachedDetail.moves.length, 2);
  });
}
