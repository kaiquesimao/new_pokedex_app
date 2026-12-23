import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/services/pokemon_share_service.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_detail_header.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_share_card.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_share_sheet.dart';
import 'package:pokedex_app/l10n/generated/app_localizations_en.dart';
import 'package:pokedex_app/l10n/generated/app_localizations_pt.dart';
import 'package:share_plus/share_plus.dart';

import '../../../helpers/l10n_test_helper.dart';

const _pikachu = PokemonDetail(
  id: 25,
  name: 'pikachu',
  height: 4,
  weight: 60,
  types: [PokemonType.electric],
  stats: [
    PokemonStat(name: 'hp', baseStat: 35),
    PokemonStat(name: 'attack', baseStat: 55),
    PokemonStat(name: 'defense', baseStat: 40),
    PokemonStat(name: 'special-attack', baseStat: 50),
    PokemonStat(name: 'special-defense', baseStat: 50),
    PokemonStat(name: 'speed', baseStat: 90),
  ],
  abilities: [PokemonAbility(name: 'static', isHidden: false)],
);

const _charizard = PokemonDetail(
  id: 6,
  name: 'charizard',
  height: 17,
  weight: 905,
  types: [PokemonType.fire, PokemonType.flying],
  stats: [
    PokemonStat(name: 'hp', baseStat: 78),
    PokemonStat(name: 'attack', baseStat: 84),
    PokemonStat(name: 'defense', baseStat: 78),
    PokemonStat(name: 'special-attack', baseStat: 109),
    PokemonStat(name: 'special-defense', baseStat: 85),
    PokemonStat(name: 'speed', baseStat: 100),
  ],
  abilities: [PokemonAbility(name: 'blaze', isHidden: false)],
);

class _FakeAppAnalytics implements AppAnalytics {
  final List<({int pokemonId, String name, String method})> sharedEvents = [];

  @override
  void pokemonShared({
    required int pokemonId,
    required String name,
    required String method,
  }) {
    sharedEvents.add((pokemonId: pokemonId, name: name, method: method));
  }

  @override
  void favoriteToggled({required int pokemonId, required bool isFavorite}) {}

  @override
  void filterType({String? typeName}) {}

  @override
  void pokemonOfTheDayOpened({required int pokemonId, required String dateKey}) {}

  @override
  void pokemonViewed({required int pokemonId, required String name}) {}

  @override
  void randomPokemonOpened({required int pokemonId, required bool filtered}) {}

  @override
  void regionOpened({required String regionName}) {}

  @override
  void sortChanged({required String sortLabel}) {}

  @override
  void supportDonationClicked({required String source}) {}

  @override
  void supportPromptDismissed({required String trigger}) {}

  @override
  void supportPromptShown({required String trigger}) {}

  @override
  void supportRateClicked({required String source}) {}
}

void main() {
  group('PokemonShareService', () {
    test('buildShareText includes name, formatted number, and canonical URL', () {
      final enText = PokemonShareService.buildShareText(
        pokemon: _pikachu,
        l10n: AppLocalizationsEn(),
      );
      expect(enText, contains('Pikachu'));
      expect(enText, contains('Nº025'));
      expect(enText, contains('https://pokedata.kaique.site/pokemon/25'));

      final ptText = PokemonShareService.buildShareText(
        pokemon: _pikachu,
        l10n: AppLocalizationsPt(),
      );
      expect(ptText, contains('Pikachu'));
      expect(ptText, contains('Nº025'));
      expect(ptText, contains('https://pokedata.kaique.site/pokemon/25'));
    });

    test('sharePokemonCard sends PNG XFile and text when capture succeeds', () async {
      final capturedParams = <ShareParams>[];
      final fakePng = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);
      final service = PokemonShareService(
        cardCapturer: (_, {pixelRatio = 3.0}) async => fakePng,
        shareSender: (params) async {
          capturedParams.add(params);
          return ShareResult.unavailable;
        },
      );

      await service.sharePokemonCard(
        pokemon: _pikachu,
        l10n: AppLocalizationsEn(),
        boundaryKey: GlobalKey(),
      );

      expect(capturedParams, hasLength(1));
      final params = capturedParams.single;
      expect(params.files, hasLength(1));
      expect(params.fileNameOverrides, ['pokedata-25.png']);
      final file = params.files!.single;
      expect(file.mimeType, 'image/png');
      expect(await file.readAsBytes(), fakePng);
      expect(params.text, contains('Pikachu'));
      expect(params.text, contains('https://pokedata.kaique.site/pokemon/25'));
    });

    test('sharePokemonCard falls back to link-only when capture returns null', () async {
      final capturedParams = <ShareParams>[];
      final service = PokemonShareService(
        cardCapturer: (_, {pixelRatio = 3.0}) async => null,
        shareSender: (params) async {
          capturedParams.add(params);
          return ShareResult.unavailable;
        },
      );

      await service.sharePokemonCard(
        pokemon: _pikachu,
        l10n: AppLocalizationsEn(),
        boundaryKey: GlobalKey(),
      );

      expect(capturedParams, hasLength(1));
      final params = capturedParams.single;
      expect(params.files, isNull);
      expect(params.text, contains('https://pokedata.kaique.site/pokemon/25'));
    });

    test('sharePokemonCard falls back to link-only when file share throws', () async {
      final capturedParams = <ShareParams>[];
      final fakePng = Uint8List.fromList([137, 80, 78, 71]);
      var calls = 0;
      final service = PokemonShareService(
        cardCapturer: (_, {pixelRatio = 3.0}) async => fakePng,
        shareSender: (params) async {
          calls++;
          if (calls == 1) {
            throw Exception('Platform rejected file share');
          }
          capturedParams.add(params);
          return ShareResult.unavailable;
        },
      );

      await service.sharePokemonCard(
        pokemon: _pikachu,
        l10n: AppLocalizationsEn(),
        boundaryKey: GlobalKey(),
      );

      expect(calls, 2);
      expect(capturedParams, hasLength(1));
      expect(capturedParams.single.files, isNull);
      expect(
        capturedParams.single.text,
        contains('https://pokedata.kaique.site/pokemon/25'),
      );
    });

    test('downloadPokemonCard captures PNG and invokes downloader', () async {
      final fakePng = Uint8List.fromList([137, 80, 78, 71]);
      Uint8List? downloadedBytes;
      String? downloadedFileName;
      final service = PokemonShareService(
        cardCapturer: (_, {pixelRatio = 3.0}) async => fakePng,
        cardDownloader: ({required bytes, required fileName}) async {
          downloadedBytes = bytes;
          downloadedFileName = fileName;
          return true;
        },
      );

      final result = await service.downloadPokemonCard(
        pokemon: _pikachu,
        boundaryKey: GlobalKey(),
      );

      expect(result, isTrue);
      expect(downloadedBytes, fakePng);
      expect(downloadedFileName, 'pokedata-25.png');
    });

    test('downloadPokemonCard returns false when capture fails', () async {
      var downloaderCalled = false;
      final service = PokemonShareService(
        cardCapturer: (_, {pixelRatio = 3.0}) async => null,
        cardDownloader: ({required bytes, required fileName}) async {
          downloaderCalled = true;
          return true;
        },
      );

      final result = await service.downloadPokemonCard(
        pokemon: _pikachu,
        boundaryKey: GlobalKey(),
      );

      expect(result, isFalse);
      expect(downloaderCalled, isFalse);
    });
  });

  group('PokemonShareCard', () {
    testWidgets('renders name, number, types, stats, total, and branding', (
      tester,
    ) async {
      await pumpLocalizedApp(
        tester,
        locale: AppLocale.en,
        child: const Scaffold(
          body: Center(
            child: PokemonShareCard(
              pokemon: _charizard,
              artworkOverride: Icon(Icons.catching_pokemon, size: 64),
            ),
          ),
        ),
      );

      expect(find.text('Charizard'), findsOneWidget);
      expect(find.text('Nº006'), findsOneWidget);
      expect(find.text('Fire'), findsOneWidget);
      expect(find.text('Flying'), findsOneWidget);
      expect(find.text('HP'), findsOneWidget);
      expect(find.text('ATK'), findsOneWidget);
      expect(find.text('DEF'), findsOneWidget);
      expect(find.text('SpA'), findsOneWidget);
      expect(find.text('SpD'), findsOneWidget);
      expect(find.text('Spe'), findsOneWidget);
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('534'), findsOneWidget);
      expect(find.text('PokeData · pokedata.kaique.site'), findsOneWidget);
    });
  });

  group('PokemonShareSheet', () {
    testWidgets(
      'renders card and actions, copies link, shows snackbar, and logs analytics',
      (tester) async {
        String? copiedText;
        var sharedCallbackCount = 0;
        final fakeAnalytics = _FakeAppAnalytics();
        final fakeService = PokemonShareService(
          clipboardWriter: (text) async => copiedText = text,
        );

        await pumpLocalizedApp(
          tester,
          locale: AppLocale.en,
          overrides: [
            pokemonShareServiceProvider.overrideWithValue(fakeService),
            appAnalyticsProvider.overrideWithValue(fakeAnalytics),
          ],
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showPokemonShareSheet(
                  context,
                  pokemon: _pikachu,
                  onShared: () => sharedCallbackCount++,
                  cardArtworkOverride: const Icon(
                    Icons.catching_pokemon,
                    size: 64,
                  ),
                ),
                child: const Text('Open share'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open share'));
        await tester.pumpAndSettle();

        expect(find.byType(PokemonShareCard), findsOneWidget);
        expect(find.text('Share card'), findsOneWidget);
        expect(find.text('Share link'), findsOneWidget);
        expect(find.text('Copy link'), findsOneWidget);

        await tester.tap(find.byKey(const Key('pokemon_share_copy_button')));
        await tester.pumpAndSettle();

        expect(copiedText, 'https://pokedata.kaique.site/pokemon/25');
        expect(sharedCallbackCount, 1);
        expect(fakeAnalytics.sharedEvents, [
          (pokemonId: 25, name: 'Pikachu', method: 'copy'),
        ]);
        expect(find.text('Link copied!'), findsOneWidget);
      },
    );

    testWidgets('triggers card and link share actions and logs analytics', (
      tester,
    ) async {
      final sentParams = <ShareParams>[];
      final fakePng = Uint8List.fromList([137, 80, 78, 71]);
      final fakeAnalytics = _FakeAppAnalytics();
      final fakeService = PokemonShareService(
        cardCapturer: (_, {pixelRatio = 3.0}) async => fakePng,
        shareSender: (params) async {
          sentParams.add(params);
          return ShareResult.unavailable;
        },
      );

      await pumpLocalizedApp(
        tester,
        overrides: [
          pokemonShareServiceProvider.overrideWithValue(fakeService),
          appAnalyticsProvider.overrideWithValue(fakeAnalytics),
        ],
        child: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showPokemonShareSheet(
                context,
                pokemon: _pikachu,
                onShared: null,
                cardArtworkOverride: const Icon(
                  Icons.catching_pokemon,
                  size: 64,
                ),
              ),
              child: const Text('Abrir compartilhar'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Abrir compartilhar'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('pokemon_share_card_button')),
      );
      await tester.tap(find.byKey(const Key('pokemon_share_card_button')));
      await tester.pumpAndSettle();

      expect(sentParams, hasLength(1));
      expect(sentParams.single.files, hasLength(1));
      expect(fakeAnalytics.sharedEvents.last.method, 'card');

      await tester.tap(find.text('Abrir compartilhar'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('pokemon_share_link_button')),
      );
      await tester.tap(find.byKey(const Key('pokemon_share_link_button')));
      await tester.pumpAndSettle();

      expect(sentParams, hasLength(2));
      expect(sentParams.last.files, isNull);
      expect(fakeAnalytics.sharedEvents.last.method, 'link');
    });

    testWidgets('shows download button when enabled and triggers PNG download', (
      tester,
    ) async {
      final fakePng = Uint8List.fromList([137, 80, 78, 71]);
      var downloaded = false;
      final fakeAnalytics = _FakeAppAnalytics();
      final fakeService = PokemonShareService(
        cardCapturer: (_, {pixelRatio = 3.0}) async => fakePng,
        cardDownloader: ({required bytes, required fileName}) async {
          downloaded = true;
          return true;
        },
      );

      await pumpLocalizedApp(
        tester,
        locale: AppLocale.en,
        overrides: [
          pokemonShareServiceProvider.overrideWithValue(fakeService),
          appAnalyticsProvider.overrideWithValue(fakeAnalytics),
        ],
        child: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showPokemonShareSheet(
                context,
                pokemon: _pikachu,
                onShared: null,
                showDownloadOption: true,
                cardArtworkOverride: const Icon(
                  Icons.catching_pokemon,
                  size: 64,
                ),
              ),
              child: const Text('Open share'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open share'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('pokemon_share_download_button')),
      );
      await tester.tap(find.byKey(const Key('pokemon_share_download_button')));
      await tester.pumpAndSettle();

      expect(downloaded, isTrue);
      expect(fakeAnalytics.sharedEvents.last.method, 'download');
      expect(find.text('Card downloaded!'), findsOneWidget);
    });
  });

  group('PokemonDetailHeader', () {
    testWidgets('shows share button when onShareTap is provided', (tester) async {
      var shareTapped = 0;

      await pumpLocalizedApp(
        tester,
        locale: AppLocale.en,
        child: Scaffold(
          body: PokemonDetailHeader(
            primaryType: PokemonType.electric,
            headerColor: const Color(0xFFE5C531),
            isFavorite: false,
            onBack: () {},
            onFavoriteTap: () {},
            onShareTap: () => shareTapped++,
            sprite: const Icon(Icons.catching_pokemon, size: 64),
          ),
        ),
      );

      final shareButton = find.byKey(const Key('pokemon_detail_share_button'));
      expect(shareButton, findsOneWidget);

      await tester.tap(shareButton);
      await tester.pump();
      expect(shareTapped, 1);
    });

    testWidgets('hides share button when onShareTap is null', (tester) async {
      await pumpLocalizedApp(
        tester,
        locale: AppLocale.en,
        child: Scaffold(
          body: PokemonDetailHeader(
            primaryType: PokemonType.electric,
            headerColor: const Color(0xFFE5C531),
            isFavorite: false,
            onBack: () {},
            onFavoriteTap: () {},
            sprite: const Icon(Icons.catching_pokemon, size: 64),
          ),
        ),
      );

      expect(
        find.byKey(const Key('pokemon_detail_share_button')),
        findsNothing,
      );
    });

    testWidgets(
      'share and favorite buttons use transparent backgrounds',
      (tester) async {
        await pumpLocalizedApp(
          tester,
          locale: AppLocale.en,
          child: Scaffold(
            body: PokemonDetailHeader(
              primaryType: PokemonType.electric,
              headerColor: const Color(0xFFE5C531),
              isFavorite: false,
              onBack: () {},
              onFavoriteTap: () {},
              onShareTap: () {},
              sprite: const Icon(Icons.catching_pokemon, size: 64),
            ),
          ),
        );

        final shareButton = tester.widget<IconButton>(
          find.byKey(const Key('pokemon_detail_share_button')),
        );
        final favoriteButton = tester.widget<IconButton>(
          find.ancestor(
            of: find.byIcon(Icons.favorite_border),
            matching: find.byType(IconButton),
          ),
        );

        expect(
          shareButton.style?.backgroundColor?.resolve(<WidgetState>{}),
          Colors.transparent,
        );
        expect(
          favoriteButton.style?.backgroundColor?.resolve(<WidgetState>{}),
          Colors.transparent,
        );
      },
    );
  });
}
