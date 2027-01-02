import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/database/app_database.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/locale/game_text_resolver.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';
import 'package:pokedex_app/core/network/poke_api_client.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_local_datasource.dart';
import 'package:pokedex_app/features/pokemon/data/datasources/pokemon_remote_datasource.dart';
import 'package:pokedex_app/features/pokemon/data/models/evolution_models.dart';
import 'package:pokedex_app/features/pokemon/data/models/pokemon_models.dart';
import 'package:pokedex_app/features/pokemon/data/repositories/pokemon_repository_impl.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/ability_detail_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_moves_provider.dart';

class _CountingRemote extends PokemonRemoteDataSource {
  new({this.shouldThrow = false}) : super(PokeApiClient(Dio()));

  final bool shouldThrow;
  int pokemonCalls = 0;
  int speciesCalls = 0;
  int evolutionCalls = 0;
  int abilityCalls = 0;
  int eggGroupCalls = 0;
  int itemCalls = 0;
  int formCalls = 0;

  int get totalCalls =>
      pokemonCalls +
      speciesCalls +
      evolutionCalls +
      abilityCalls +
      eggGroupCalls +
      itemCalls +
      formCalls;

  void _checkThrow(String what) {
    if (shouldThrow) {
      throw StateError('Unexpected remote call on cold start: $what');
    }
  }

  @override
  Future<PokemonResponse> fetchPokemon(int id) async {
    pokemonCalls++;
    _checkThrow('fetchPokemon($id)');
    return PokemonResponse.fromJson({
      'id': id,
      'name': id == 4 ? 'charmander' : 'charmeleon',
      'height': id == 4 ? 6 : 11,
      'weight': id == 4 ? 85 : 190,
      'is_default': true,
      'species': {'name': id == 4 ? 'charmander' : 'charmeleon', 'url': 'https://pokeapi.co/api/v2/pokemon-species/$id/'},
      'types': [
        {
          'slot': 1,
          'type': {'name': 'fire'},
        },
      ],
      'stats': [
        {
          'base_stat': 39,
          'stat': {'name': 'hp'},
        },
      ],
      'abilities': [
        {
          'is_hidden': false,
          'ability': {'name': 'blaze'},
        },
      ],
      'sprites': {
        'front_default': 'https://example.com/$id.png',
      },
      'moves': [
        {
          'move': {'name': 'ember'},
          'version_group_details': [
            {
              'level_learned_at': 1,
              'move_learn_method': {'name': 'level-up'},
              'version_group': {'name': 'scarlet-violet'},
            },
          ],
        },
      ],
    });
  }

  @override
  Future<PokemonSpeciesResponse> fetchPokemonSpecies(int id) async {
    speciesCalls++;
    _checkThrow('fetchPokemonSpecies($id)');
    return PokemonSpeciesResponse.fromJson({
      'id': id,
      'names': [
        {
          'name': id == 4 ? 'Charmander' : 'Charmeleon',
          'language': {'name': 'en'},
        },
      ],
      'flavor_text_entries': [
        {
          'flavor_text': 'Obviously prefers hot places.',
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
      'evolution_chain': {
        'url': 'https://pokeapi.co/api/v2/evolution-chain/2/',
      },
      'varieties': [
        {
          'is_default': true,
          'pokemon': {
            'name': id == 4 ? 'charmander' : 'charmeleon',
            'url': 'https://pokeapi.co/api/v2/pokemon/$id/',
          },
        },
      ],
      'genera': [
        {
          'genus': 'Lizard Pokémon',
          'language': {'name': 'en'},
        },
      ],
    });
  }

  @override
  Future<EvolutionChainResponse> fetchEvolutionChain(int chainId) async {
    evolutionCalls++;
    _checkThrow('fetchEvolutionChain($chainId)');
    return EvolutionChainResponse.fromJson({
      'id': chainId,
      'chain': {
        'species': {
          'name': 'charmander',
          'url': 'https://pokeapi.co/api/v2/pokemon-species/4/',
        },
        'evolution_details': <dynamic>[],
        'evolves_to': [
          {
            'species': {
              'name': 'charmeleon',
              'url': 'https://pokeapi.co/api/v2/pokemon-species/5/',
            },
            'evolution_details': [
              {
                'min_level': 16,
                'trigger': {
                  'name': 'level-up',
                  'url': 'https://pokeapi.co/api/v2/evolution-trigger/1/',
                },
                'item': {
                  'name': 'fire-stone',
                  'url': 'https://pokeapi.co/api/v2/item/82/',
                },
              },
            ],
            'evolves_to': <dynamic>[],
          },
        ],
      },
    });
  }

  @override
  Future<Map<String, dynamic>> fetchAbility(String slug) async {
    abilityCalls++;
    _checkThrow('fetchAbility($slug)');
    return {
      'name': slug,
      'names': [
        {
          'name': 'Blaze',
          'language': {'name': 'en'},
        },
      ],
    };
  }

  @override
  Future<Map<String, dynamic>> fetchEggGroup(String slug) async {
    eggGroupCalls++;
    _checkThrow('fetchEggGroup($slug)');
    return {
      'name': slug,
      'names': [
        {
          'name': 'Monster',
          'language': {'name': 'en'},
        },
      ],
    };
  }

  @override
  Future<Map<String, dynamic>> fetchItem(String slug) async {
    itemCalls++;
    _checkThrow('fetchItem($slug)');
    return {
      'name': slug,
      'names': [
        {
          'name': 'Fire Stone',
          'language': {'name': 'en'},
        },
      ],
    };
  }

  @override
  Future<PokemonFormResponse> fetchPokemonForm(int formId) async {
    formCalls++;
    _checkThrow('fetchPokemonForm($formId)');
    return const PokemonFormResponse(isMega: false);
  }
}

class _FakePokeApiClient extends PokeApiClient {
  new(this._abilityPayload) : super(Dio());

  final Map<String, dynamic> _abilityPayload;
  int abilityCalls = 0;

  @override
  Future<Map<String, dynamic>> getAbility(String slug) async {
    abilityCalls++;
    return _abilityPayload;
  }
}

GameTextResolver _buildResolver({
  required AppDatabase db,
  required _CountingRemote remote,
  required MachineTranslationBackend mt,
}) {
  return GameTextResolver(
    machineTranslation: mt,
    fetchResourceEntries: (resource, slug) async {
      final category = switch (resource) {
        ApiLoadTarget.ability => 'ability_detail',
        ApiLoadTarget.eggGroup => 'egg_group_detail',
        ApiLoadTarget.item => 'item_detail',
        _ => null,
      };
      if (category == null) return const [];
      final cached = await db.getReferenceEntry(category: category, slug: slug);
      if (cached != null) {
        final map = jsonDecode(cached.payloadJson) as Map<String, dynamic>;
        return map['names'] as List<dynamic>? ?? const [];
      }
      final json = await switch (resource) {
        ApiLoadTarget.ability => remote.fetchAbility(slug),
        ApiLoadTarget.eggGroup => remote.fetchEggGroup(slug),
        ApiLoadTarget.item => remote.fetchItem(slug),
        _ => Future.syncValue(const <String, dynamic>{}),
      };
      await db.upsertReferenceEntry(
        category: category,
        slug: slug,
        name: (json['name'] as String?) ?? slug,
        payloadJson: jsonEncode(json),
      );
      return json['names'] as List<dynamic>? ?? const [];
    },
  );
}

void main() {
  test('PokemonSpeciesResponse and EvolutionChainResponse roundtrip JSON', () {
    final species = PokemonSpeciesResponse.fromJson({
      'id': 6,
      'names': [
        {
          'name': 'Charizard',
          'language': {'name': 'en'},
        },
      ],
      'flavor_text_entries': [
        {
          'flavor_text': 'Spits fire.',
          'language': {'name': 'en'},
        },
      ],
      'gender_rate': 1,
      'capture_rate': 45,
      'base_happiness': 50,
      'hatch_counter': 20,
      'egg_groups': [
        {'name': 'monster'},
        {'name': 'dragon'},
      ],
      'evolution_chain': {'url': 'https://pokeapi.co/api/v2/evolution-chain/2/'},
      'varieties': [
        {
          'is_default': true,
          'pokemon': {
            'name': 'charizard',
            'url': 'https://pokeapi.co/api/v2/pokemon/6/',
          },
        },
      ],
      'genera': [
        {
          'genus': 'Flame Pokémon',
          'language': {'name': 'en'},
        },
      ],
    });
    final speciesRoundtrip = PokemonSpeciesResponse.fromJson(species.toJson());
    expect(speciesRoundtrip.id, 6);
    expect(speciesRoundtrip.eggGroups, ['monster', 'dragon']);
    expect(
      speciesRoundtrip.evolutionChainUrl,
      'https://pokeapi.co/api/v2/evolution-chain/2/',
    );
    expect(speciesRoundtrip.varieties.single.pokemonId, 6);
    expect(speciesRoundtrip.varieties.single.pokemonName, 'charizard');
    expect(speciesRoundtrip.localizedName('en'), 'Charizard');
    expect(speciesRoundtrip.localizedFlavorText('en'), 'Spits fire.');
    expect(speciesRoundtrip.genera.length, 1);

    final chain = EvolutionChainResponse.fromJson({
      'id': 2,
      'chain': {
        'species': {
          'name': 'charmander',
          'url': 'https://pokeapi.co/api/v2/pokemon-species/4/',
        },
        'evolution_details': <dynamic>[],
        'evolves_to': [
          {
            'species': {
              'name': 'charmeleon',
              'url': 'https://pokeapi.co/api/v2/pokemon-species/5/',
            },
            'evolution_details': [
              {
                'min_level': 16,
                'trigger': {
                  'name': 'level-up',
                  'url': 'https://pokeapi.co/api/v2/evolution-trigger/1/',
                },
                'item': {
                  'name': 'fire-stone',
                  'url': 'https://pokeapi.co/api/v2/item/82/',
                },
                'time_of_day': 'day',
                'needs_overworld_rain': true,
                'turn_upside_down': true,
                'gender': 1,
                'relative_physical_stats': 0,
              },
            ],
            'evolves_to': <dynamic>[],
          },
        ],
      },
    });
    final chainRoundtrip = EvolutionChainResponse.fromJson(chain.toJson());
    expect(chainRoundtrip.id, 2);
    final detail = chainRoundtrip.chain.evolvesTo.single.evolutionDetails.single;
    expect(detail.minLevel, 16);
    expect(detail.trigger?.name, 'level-up');
    expect(detail.item?.name, 'fire-stone');
    expect(detail.timeOfDay, 'day');
    expect(detail.needsOverworldRain, isTrue);
    expect(detail.turnUpsideDown, isTrue);
    expect(detail.gender, 1);
    expect(detail.relativePhysicalStats, 0);
  });

  test('cold restart serves detail and evolution with zero remote calls', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    // Session 1: warm caches from remote.
    final remote1 = _CountingRemote();
    final mt1 = DriftMachineTranslationBackend(
      db,
      translateFn: (text, from, to) async => 'PT:$text',
    );
    final repo1 = PokemonRepositoryImpl(
      remote: remote1,
      local: PokemonLocalDataSource(db),
      gameTextResolver: _buildResolver(db: db, remote: remote1, mt: mt1),
      initialLocale: AppLocale.pt,
    );

    final detail1 = await repo1.getPokemonDetail(4);
    final evo1 = await repo1.getEvolutionChain(4);
    expect(detail1.abilities.single.name, 'PT:Blaze');
    expect(detail1.eggGroups.single, 'PT:Monster');
    expect(evo1.root.evolvesTo.single.trigger?.itemDisplayName, 'PT:Fire Stone');
    expect(remote1.totalCalls, greaterThan(0));

    // Session 2: brand-new instances backed by the same Drift DB, throwing remote.
    final remote2 = _CountingRemote(shouldThrow: true);
    final mt2 = DriftMachineTranslationBackend(
      db,
      translateFn: (_, _, _) async => throw StateError('must not translate'),
    );
    final repo2 = PokemonRepositoryImpl(
      remote: remote2,
      local: PokemonLocalDataSource(db),
      gameTextResolver: _buildResolver(db: db, remote: remote2, mt: mt2),
      initialLocale: AppLocale.pt,
    );

    final detail2 = await repo2.getPokemonDetail(4);
    final evo2 = await repo2.getEvolutionChain(4);

    expect(remote2.totalCalls, 0);
    expect(detail2.abilities.single.name, 'PT:Blaze');
    expect(detail2.eggGroups.single, 'PT:Monster');
    expect(evo2.root.evolvesTo.single.trigger?.itemDisplayName, 'PT:Fire Stone');
  });

  test('abilityDetailProvider caches in Drift and translates in pt-br', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final client = _FakePokeApiClient({
      'name': 'blaze',
      'names': [
        {
          'name': 'Blaze',
          'language': {'name': 'en'},
        },
      ],
      'effect_entries': [
        {
          'short_effect': 'Strengthens Fire moves.',
          'effect': 'Powers up Fire-type moves when HP is low.',
          'language': {'name': 'en'},
        },
      ],
      'pokemon': [
        {
          'is_hidden': false,
          'pokemon': {
            'name': 'charmander',
            'url': 'https://pokeapi.co/api/v2/pokemon/4/',
          },
        },
      ],
    });
    final mt = DriftMachineTranslationBackend(
      db,
      translateFn: (text, from, to) async => switch (text) {
        'Blaze' => 'Chama',
        'Strengthens Fire moves.' => 'Fortalece golpes de Fogo.',
        'Powers up Fire-type moves when HP is low.' =>
          'Aumenta golpes do tipo Fogo com HP baixo.',
        _ => text,
      },
    );

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        pokeApiClientProvider.overrideWithValue(client),
        appLocaleProvider.overrideWithValue(AppLocale.pt),
        machineTranslationBackendProvider.overrideWithValue(mt),
      ],
    );
    addTearDown(container.dispose);

    final detail = await container.read(abilityDetailProvider('blaze').future);
    expect(client.abilityCalls, 1);
    expect(detail.displayName, 'Chama');
    expect(detail.shortEffect, 'Fortalece golpes de Fogo.');
    expect(detail.effect, 'Aumenta golpes do tipo Fogo com HP baixo.');

    // New container hits Drift for both JSON and translations.
    final client2 = _FakePokeApiClient(const {});
    final mt2 = DriftMachineTranslationBackend(
      db,
      translateFn: (_, _, _) async => throw StateError('must not translate'),
    );
    final container2 = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        pokeApiClientProvider.overrideWithValue(client2),
        appLocaleProvider.overrideWithValue(AppLocale.pt),
        machineTranslationBackendProvider.overrideWithValue(mt2),
      ],
    );
    addTearDown(container2.dispose);

    final detail2 = await container2.read(abilityDetailProvider('blaze').future);
    expect(client2.abilityCalls, 0);
    expect(detail2.displayName, 'Chama');
  });

  test('moveDetailSummaryProvider caches in Drift, translates pt-br, and exposes localizedNameFor', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    var fetchCalls = 0;
    final mt = DriftMachineTranslationBackend(
      db,
      translateFn: (text, from, to) async => switch (text) {
        'Ember' => 'Brasa',
        'Has a 10% chance to burn the target.' =>
          'Tem 10% de chance de queimar o alvo.',
        _ => text,
      },
    );

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        machineTranslationBackendProvider.overrideWithValue(mt),
        moveJsonFetcherProvider.overrideWithValue((slug) async {
          fetchCalls++;
          return {
            'name': 'ember',
            'type': {'name': 'fire'},
            'damage_class': {'name': 'special'},
            'power': 40,
            'accuracy': 100,
            'pp': 25,
            'effect_chance': 10,
            'names': [
              {
                'name': 'Ember',
                'language': {'name': 'en'},
              },
            ],
            'effect_entries': [
              {
                'short_effect': r'Has a $effect_chance% chance to burn the target.',
                'language': {'name': 'en'},
              },
            ],
          };
        }),
      ],
    );
    addTearDown(container.dispose);

    final summary = await container.read(
      moveDetailSummaryProvider((slug: 'ember', targetLang: 'pt-br')).future,
    );
    expect(fetchCalls, 1);
    expect(summary?.name, 'Brasa');
    expect(summary?.shortEffect, 'Tem 10% de chance de queimar o alvo.');
    expect(
      container
          .read(moveDetailMemoryCacheProvider)
          .localizedNameFor('ember', 'pt-br'),
      'Brasa',
    );

    // Cold restart with throwing fetcher and throwing MT still returns Brasa!
    final mt2 = DriftMachineTranslationBackend(
      db,
      translateFn: (_, _, _) async => throw StateError('must not translate'),
    );
    final container2 = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        machineTranslationBackendProvider.overrideWithValue(mt2),
        moveJsonFetcherProvider.overrideWithValue(
          (_) async => throw StateError('must not fetch'),
        ),
      ],
    );
    addTearDown(container2.dispose);

    final summary2 = await container2.read(
      moveDetailSummaryProvider((slug: 'ember', targetLang: 'pt-br')).future,
    );
    expect(summary2?.name, 'Brasa');
    expect(summary2?.shortEffect, 'Tem 10% de chance de queimar o alvo.');
  });
}
