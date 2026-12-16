import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_cry_player_provider.dart';

class _RecordingCryPlayer extends PokemonCryPlayerNotifier {
  final List<({String? cryUrl, String? legacyCryUrl})> calls = [];

  @override
  PokemonCryPlayerState build() => const PokemonCryPlayerState();

  @override
  Future<void> playCry({
    String? cryUrl,
    String? legacyCryUrl,
    int? pokemonId,
  }) async {
    calls.add((cryUrl: cryUrl, legacyCryUrl: legacyCryUrl));
  }
}

void main() {
  test('playCry forwards URLs to notifier', () async {
    final recorder = _RecordingCryPlayer();
    final container = ProviderContainer(
      overrides: [
        pokemonCryPlayerProvider.overrideWith(() => recorder),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(pokemonCryPlayerProvider.notifier)
        .playCry(
          cryUrl: 'https://example.com/latest.ogg',
          legacyCryUrl: 'https://example.com/legacy.ogg',
        );

    expect(recorder.calls, hasLength(1));
    expect(recorder.calls.single.cryUrl, 'https://example.com/latest.ogg');
    expect(
      recorder.calls.single.legacyCryUrl,
      'https://example.com/legacy.ogg',
    );
  });

  test('downloads cry bytes and plays via BytesSource, falling back to legacy URL', () async {
    final fakePlayer = _FakeAudioPlayer();
    final fetchedUrls = <String>[];

    final container = ProviderContainer(
      overrides: [
        pokemonCryPlayerProvider.overrideWith(
          () => PokemonCryPlayerNotifier(
            createPlayer: () => fakePlayer,
            fetchCryBytes: (url, _) async {
              fetchedUrls.add(url);
              if (url.endsWith('latest.ogg')) {
                throw StateError('latest missing');
              }
              return Uint8List.fromList([1, 2, 3, 4]);
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container
        .read(pokemonCryPlayerProvider.notifier)
        .playCry(
          cryUrl: 'https://example.com/latest.ogg',
          legacyCryUrl: 'https://example.com/legacy.ogg',
        );

    expect(fetchedUrls, [
      'https://example.com/latest.ogg',
      'https://example.com/legacy.ogg',
    ]);
    expect(fakePlayer.playedSources, hasLength(1));
    expect(fakePlayer.playedSources.single, isA<BytesSource>());
    expect(
      container.read(pokemonCryPlayerProvider).status,
      PokemonCryPlayerStatus.idle,
    );
  });

  test('stop cancels active download and avoids error state', () async {
    final fakePlayer = _FakeAudioPlayer();
    final downloadStarted = Completer<void>();
    late CancelToken capturedToken;

    final container = ProviderContainer(
      overrides: [
        pokemonCryPlayerProvider.overrideWith(
          () => PokemonCryPlayerNotifier(
            createPlayer: () => fakePlayer,
            fetchCryBytes: (url, token) async {
              capturedToken = token;
              downloadStarted.complete();
              final completer = Completer<Uint8List>();
              unawaited(
                token.whenCancel.then((err) {
                  if (!completer.isCompleted) {
                    completer.completeError(err);
                  }
                }),
              );
              return completer.future;
            },
          ),
        ),
      ],
    );

    final playFuture = container
        .read(pokemonCryPlayerProvider.notifier)
        .playCry(cryUrl: 'https://example.com/latest.ogg');

    await downloadStarted.future;
    await container.read(pokemonCryPlayerProvider.notifier).stop();
    await playFuture;

    expect(capturedToken.isCancelled, isTrue);
    expect(fakePlayer.playedSources, isEmpty);
    expect(
      container.read(pokemonCryPlayerProvider).status,
      PokemonCryPlayerStatus.idle,
    );

    container.dispose();
    expect(fakePlayer.disposeCalled, isTrue);
    expect(fakePlayer.stopCalls, 1);
  });
}

class _FakeAudioPlayer implements AudioPlayer {
  final List<Source> playedSources = [];
  int stopCalls = 0;
  bool disposeCalled = false;

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {}

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    playedSources.add(source);
  }

  @override
  Future<void> dispose() async {
    disposeCalled = true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
