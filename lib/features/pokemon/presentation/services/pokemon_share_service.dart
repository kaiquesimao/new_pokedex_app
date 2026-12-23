import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/router/app_deep_links.dart';
import 'package:pokedex_app/core/utils/pokemon_formatters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/services/share_card_downloader.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:share_plus/share_plus.dart';

typedef ShareSender = Future<ShareResult> Function(ShareParams params);

typedef ShareCardCapturer =
    Future<Uint8List?> Function(GlobalKey boundaryKey, {double pixelRatio});

typedef ShareCardDownloader =
    Future<bool> Function({
      required Uint8List bytes,
      required String fileName,
    });

typedef ClipboardWriter = Future<void> Function(String text);

enum PokemonShareMode { card, link, copy, download }

/// Captures, formats, shares, downloads, and copies Pokémon detail links and cards.
class PokemonShareService {
  new({
    ShareSender? shareSender,
    ShareCardCapturer? cardCapturer,
    ShareCardDownloader? cardDownloader,
    ClipboardWriter? clipboardWriter,
  }) : _shareSender = shareSender ?? SharePlus.instance.share,
       _cardCapturer = cardCapturer ?? captureShareCardPng,
       _cardDownloader = cardDownloader ?? downloadShareCardPng,
       _clipboardWriter = clipboardWriter ?? _defaultClipboardWriter;

  final ShareSender _shareSender;
  final ShareCardCapturer _cardCapturer;
  final ShareCardDownloader _cardDownloader;
  final ClipboardWriter _clipboardWriter;

  static Future<void> _defaultClipboardWriter(String text) {
    return Clipboard.setData(ClipboardData(text: text));
  }

  /// Builds the localized message containing the Pokémon name, number, and URL.
  static String buildShareText({
    required PokemonDetail pokemon,
    required AppLocalizations l10n,
  }) {
    final number = PokemonFormatters.displayNumber(pokemon.id);
    final url = AppDeepLinks.pokemonUrl(pokemon.id);
    return l10n.pokemonShareMessage(pokemon.displayName, number, url);
  }

  static String buildShareSubject({required PokemonDetail pokemon}) {
    final number = PokemonFormatters.displayNumber(pokemon.id);
    return '${pokemon.displayName} ($number) · PokeData';
  }

  /// Renders a [RepaintBoundary] identified by [boundaryKey] into PNG bytes.
  ///
  /// Returns `null` when capture fails so callers can gracefully fall back to
  /// link-and-text sharing.
  static Future<Uint8List?> captureShareCardPng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    try {
      final renderObject = boundaryKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) return null;

      final image = await renderObject.toImage(pixelRatio: pixelRatio);
      try {
        final byteData = await image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        if (byteData == null) return null;
        return byteData.buffer.asUint8List(
          byteData.offsetInBytes,
          byteData.lengthInBytes,
        );
      } finally {
        image.dispose();
      }
    } on Object {
      return null;
    }
  }

  Future<ShareResult> sharePokemonLink({
    required PokemonDetail pokemon,
    required AppLocalizations l10n,
  }) {
    return _shareSender(
      ShareParams(
        text: buildShareText(pokemon: pokemon, l10n: l10n),
        subject: buildShareSubject(pokemon: pokemon),
      ),
    );
  }

  /// Captures the share card as a PNG and shares it with the localized message.
  ///
  /// Falls back to [sharePokemonLink] when PNG capture returns `null`/empty or
  /// when the platform rejects file sharing.
  Future<ShareResult> sharePokemonCard({
    required PokemonDetail pokemon,
    required AppLocalizations l10n,
    required GlobalKey boundaryKey,
    double pixelRatio = 3.0,
  }) async {
    final bytes = await _cardCapturer(boundaryKey, pixelRatio: pixelRatio);
    if (bytes == null || bytes.isEmpty) {
      return sharePokemonLink(pokemon: pokemon, l10n: l10n);
    }

    final fileName = 'pokedata-${pokemon.id}.png';
    final file = XFile.fromData(
      bytes,
      mimeType: 'image/png',
      name: fileName,
    );

    try {
      return await _shareSender(
        ShareParams(
          files: [file],
          fileNameOverrides: [fileName],
          text: buildShareText(pokemon: pokemon, l10n: l10n),
          subject: buildShareSubject(pokemon: pokemon),
        ),
      );
    } on Object {
      if (kIsWeb) {
        final downloaded = await _cardDownloader(
          bytes: bytes,
          fileName: fileName,
        );
        if (downloaded) {
          return const ShareResult(
            'downloaded',
            ShareResultStatus.success,
          );
        }
      }
      return sharePokemonLink(pokemon: pokemon, l10n: l10n);
    }
  }

  /// Captures the share card as a PNG and triggers a download on supported platforms.
  Future<bool> downloadPokemonCard({
    required PokemonDetail pokemon,
    required GlobalKey boundaryKey,
    double pixelRatio = 3.0,
  }) async {
    final bytes = await _cardCapturer(boundaryKey, pixelRatio: pixelRatio);
    if (bytes == null || bytes.isEmpty) return false;
    return _cardDownloader(
      bytes: bytes,
      fileName: 'pokedata-${pokemon.id}.png',
    );
  }

  Future<void> copyPokemonLink({required PokemonDetail pokemon}) {
    return _clipboardWriter(AppDeepLinks.pokemonUrl(pokemon.id));
  }
}

final pokemonShareServiceProvider = Provider<PokemonShareService>(
  (ref) => PokemonShareService(),
);
