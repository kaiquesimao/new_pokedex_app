import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/locale/api_load_target.dart';
import 'package:pokedex_app/core/locale/game_text_resolver.dart';
import 'package:pokedex_app/core/locale/game_text_source.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';

void main() {
  late InMemoryMachineTranslationBackend mt;
  late GameTextResolver resolver;

  setUp(() {
    mt = InMemoryMachineTranslationBackend(
      translateFn: (text, from, to) async => 'TRAD:$text',
    );
    resolver = GameTextResolver(
      machineTranslation: mt,
      fetchResourceEntries: (resource, slug) async {
        if (resource == ApiLoadTarget.ability && slug == 'static') {
          return [
            {
              'name': 'Static',
              'language': {'name': 'en'},
            },
          ];
        }
        return [];
      },
    );
  });

  test('resolveFromEntries returns official when pt-br exists', () async {
    final result = await resolver.resolveFromEntries(
      entries: [
        {
          'genus': 'Pokémon Rato',
          'language': {'name': 'pt-br'},
        },
      ],
      kind: GameTextKind.name,
      targetLang: 'pt-br',
      textKey: 'genus',
    );

    expect(result.text, 'Pokémon Rato');
    expect(result.source, GameTextSource.official);
  });

  test('resolveFromEntries machine-translates when pt-br missing', () async {
    final result = await resolver.resolveFromEntries(
      entries: [
        {
          'flavor_text': 'A mouse.',
          'language': {'name': 'en'},
        },
      ],
      kind: GameTextKind.flavorText,
      targetLang: 'pt-br',
      textKey: 'flavor_text',
    );

    expect(result.text, 'TRAD:A mouse.');
    expect(result.source, GameTextSource.machineTranslated);
  });

  test('resolveFromEntries falls back to en when MT fails', () async {
    mt = InMemoryMachineTranslationBackend(
      translateFn: (_, _, _) async => throw Exception('fail'),
    );
    resolver = GameTextResolver(
      machineTranslation: mt,
      fetchResourceEntries: (_, _) async => [],
    );

    final result = await resolver.resolveFromEntries(
      entries: [
        {
          'name': 'Static',
          'language': {'name': 'en'},
        },
      ],
      kind: GameTextKind.name,
      targetLang: 'pt-br',
      textKey: 'name',
    );

    expect(result.text, 'Static');
    expect(result.source, GameTextSource.englishFallback);
  });

  test('resolveResource fetches ability names', () async {
    final result = await resolver.resolveResource(
      resource: ApiLoadTarget.ability,
      slug: 'static',
      kind: GameTextKind.name,
      targetLang: 'pt-br',
    );

    expect(result.text, 'TRAD:Static');
    expect(result.source, GameTextSource.machineTranslated);
  });

  test('resolveResource caches resource entries across repeated calls', () async {
    var fetchCount = 0;
    final cachedResolver = GameTextResolver(
      machineTranslation: mt,
      fetchResourceEntries: (resource, slug) async {
        fetchCount++;
        return [
          {
            'name': 'Plant',
            'language': {'name': 'en'},
          },
        ];
      },
    );

    final first = await cachedResolver.resolveResource(
      resource: ApiLoadTarget.eggGroup,
      slug: 'plant',
      kind: GameTextKind.name,
      targetLang: 'en',
    );
    final second = await cachedResolver.resolveResource(
      resource: ApiLoadTarget.eggGroup,
      slug: 'plant',
      kind: GameTextKind.name,
      targetLang: 'pt-br',
    );

    expect(first.text, 'Plant');
    expect(second.text, 'TRAD:Plant');
    expect(fetchCount, 1);
  });

  test('resolveResource coalesces concurrent requests for the same key', () async {
    var fetchCount = 0;
    final completer = Completer<List<dynamic>>();
    final concurrentResolver = GameTextResolver(
      machineTranslation: mt,
      fetchResourceEntries: (resource, slug) {
        fetchCount++;
        return completer.future;
      },
    );

    final f1 = concurrentResolver.resolveResource(
      resource: ApiLoadTarget.eggGroup,
      slug: 'ground',
      kind: GameTextKind.name,
      targetLang: 'en',
    );
    final f2 = concurrentResolver.resolveResource(
      resource: ApiLoadTarget.eggGroup,
      slug: 'ground',
      kind: GameTextKind.name,
      targetLang: 'en',
    );

    completer.complete([
      {
        'name': 'Ground',
        'language': {'name': 'en'},
      },
    ]);

    final results = await Future.wait([f1, f2]);
    expect(results[0].text, 'Ground');
    expect(results[1].text, 'Ground');
    expect(fetchCount, 1);
  });

  test('resolveResource does not cache failed fetches', () async {
    var fetchCount = 0;
    final retryResolver = GameTextResolver(
      machineTranslation: mt,
      fetchResourceEntries: (resource, slug) async {
        fetchCount++;
        if (fetchCount == 1) {
          throw StateError('transient failure');
        }
        return [
          {
            'name': 'Torrent',
            'language': {'name': 'en'},
          },
        ];
      },
    );

    await expectLater(
      retryResolver.resolveResource(
        resource: ApiLoadTarget.ability,
        slug: 'torrent',
        kind: GameTextKind.name,
        targetLang: 'en',
      ),
      throwsStateError,
    );

    final retried = await retryResolver.resolveResource(
      resource: ApiLoadTarget.ability,
      slug: 'torrent',
      kind: GameTextKind.name,
      targetLang: 'en',
    );
    expect(retried.text, 'Torrent');
    expect(fetchCount, 2);
  });
}
