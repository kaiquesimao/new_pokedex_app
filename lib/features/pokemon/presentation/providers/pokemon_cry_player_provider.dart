import 'dart:async' show unawaited;

import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/pokemon/presentation/utils/pokemon_cry_urls.dart';

enum PokemonCryPlayerStatus { idle, playing, error }

typedef CryBytesFetcher =
    Future<Uint8List> Function(String url, CancelToken cancelToken);

class const PokemonCryPlayerState({
  final PokemonCryPlayerStatus status = PokemonCryPlayerStatus.idle,
});

class PokemonCryPlayerNotifier extends Notifier<PokemonCryPlayerState> {
  new({
    this._fetchCryBytes,
    this._createPlayer,
  });

  final CryBytesFetcher? _fetchCryBytes;
  final AudioPlayer Function()? _createPlayer;

  AudioPlayer? _player;
  CancelToken? _downloadCancelToken;
  int _playGeneration = 0;

  @override
  PokemonCryPlayerState build() {
    ref.onDispose(() {
      _playGeneration++;
      _cancelDownload();
      final player = _player;
      _player = null;
      if (player != null) {
        unawaited(player.dispose().catchError((Object _) {}));
      }
    });
    return const PokemonCryPlayerState();
  }

  void _cancelDownload() {
    final token = _downloadCancelToken;
    _downloadCancelToken = null;
    if (token != null && !token.isCancelled) {
      token.cancel('Superseded');
    }
  }

  Future<Uint8List> _defaultFetchCryBytes(
    String url,
    CancelToken cancelToken,
  ) async {
    final dio = ref.read(dioProvider);
    final response = await dio.get<List<int>>(
      url,
      cancelToken: cancelToken,
      options: Options(
        responseType: ResponseType.bytes,
        receiveTimeout: const Duration(seconds: 5),
      ),
    );
    final data = response.data;
    if (data == null || data.isEmpty) {
      throw StateError('Empty audio payload');
    }
    return Uint8List.fromList(data);
  }

  Future<void> playCry({
    String? cryUrl,
    String? legacyCryUrl,
    int? pokemonId,
  }) async {
    final urls = pokemonCryPlaybackUrls(
      cryUrl: cryUrl,
      legacyCryUrl: legacyCryUrl,
      pokemonId: pokemonId,
    );
    if (urls.isEmpty) {
      if (!ref.mounted) return;
      state = const PokemonCryPlayerState(
        status: PokemonCryPlayerStatus.error,
      );
      return;
    }

    final generation = ++_playGeneration;
    _cancelDownload();

    _player ??= (_createPlayer ?? AudioPlayer.new)();
    await _player!.setReleaseMode(ReleaseMode.stop);
    if (generation != _playGeneration || !ref.mounted) return;
    state = const PokemonCryPlayerState(status: PokemonCryPlayerStatus.playing);

    for (final url in urls) {
      if (generation != _playGeneration || !ref.mounted) return;
      final cancelToken = CancelToken();
      _downloadCancelToken = cancelToken;

      try {
        final Source source;
        if (_fetchCryBytes != null || !kIsWeb) {
          final bytes = await (_fetchCryBytes ?? _defaultFetchCryBytes)(
            url,
            cancelToken,
          );
          if (generation != _playGeneration || !ref.mounted) return;
          source = BytesSource(bytes, mimeType: 'audio/ogg');
        } else {
          source = UrlSource(url, mimeType: 'audio/ogg');
        }

        final player = _player;
        if (player == null || generation != _playGeneration || !ref.mounted) {
          return;
        }
        await player.stop();
        if (generation != _playGeneration || !ref.mounted) return;
        await player.play(source);
        if (generation != _playGeneration || !ref.mounted) return;
        if (identical(_downloadCancelToken, cancelToken)) {
          _downloadCancelToken = null;
        }
        state = const PokemonCryPlayerState();
        return;
      } on Object {
        if (identical(_downloadCancelToken, cancelToken)) {
          _downloadCancelToken = null;
        }
        if (generation != _playGeneration || !ref.mounted) return;
        continue;
      }
    }

    if (generation != _playGeneration || !ref.mounted) return;
    state = const PokemonCryPlayerState(status: PokemonCryPlayerStatus.error);
  }

  Future<void> stop() async {
    _playGeneration++;
    _cancelDownload();
    try {
      await _player?.stop();
    } on Object {
      // Ignore native player teardown errors.
    }
    if (!ref.mounted) return;
    state = const PokemonCryPlayerState();
  }
}

final NotifierProvider<PokemonCryPlayerNotifier, PokemonCryPlayerState>
pokemonCryPlayerProvider =
    NotifierProvider<PokemonCryPlayerNotifier, PokemonCryPlayerState>(
      PokemonCryPlayerNotifier.new,
    );
