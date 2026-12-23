import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pokedex_app/core/providers/package_info_provider.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/profile/presentation/pages/about_page.dart';
import 'package:pokedex_app/features/reviews/domain/app_review_service.dart';
import 'package:pokedex_app/features/reviews/presentation/providers/app_review_provider.dart';
import 'package:pokedex_app/features/whats_new/data/whats_new_changelog_loader.dart';
import 'package:pokedex_app/features/whats_new/presentation/providers/whats_new_provider.dart';

import '../../../../helpers/firebase_test_overrides.dart';
import '../../../../helpers/l10n_test_helper.dart';
import '../../../whats_new/support/memory_asset_bundle.dart';

class _FakeReviewService implements AppReviewService {
  int settingsCalls = 0;

  @override
  Future<bool> requestInAppReviewIfAvailable() async => false;

  @override
  Future<void> rateFromSettings() async {
    settingsCalls++;
  }
}

void main() {
  testWidgets(
    'about page shows version, credits, disclaimer, and Play Store rating CTA',
    (tester) async {
      final reviewService = _FakeReviewService();

      await pumpLocalizedApp(
        tester,
        child: const AboutPage(),
        overrides: [
          firebaseUnavailableOverride,
          canOfferPlayStoreProvider.overrideWithValue(true),
          appReviewServiceProvider.overrideWithValue(reviewService),
          packageInfoProvider.overrideWith(
            (ref) async => PackageInfo(
              appName: 'PokeData',
              packageName: 'com.example.pokedex',
              version: '2.0.0',
              buildNumber: '42',
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Sobre'), findsOneWidget);
      expect(find.text('PokeData'), findsOneWidget);
      expect(find.text('Versão 2.0.0 (42)'), findsOneWidget);
      expect(find.text('PokéAPI'), findsOneWidget);
      expect(find.text('Flutter'), findsNothing);
      expect(find.text('Firebase'), findsNothing);
      expect(find.text('Criado por'), findsOneWidget);
      expect(find.text('Kaique Simão'), findsOneWidget);
      expect(find.text('Agradecimentos'), findsOneWidget);
      expect(find.text('Junior Saraiva'), findsOneWidget);
      expect(find.text('Perfil no LinkedIn'), findsNWidgets(2));
      expect(find.text('Ver o design original'), findsOneWidget);
      expect(
        find.textContaining('Agradecemos pelos dados de Pokémon'),
        findsOneWidget,
      );
      expect(find.text('Apoiar o projeto'), findsOneWidget);
      expect(find.text('Doar no Ko-fi'), findsOneWidget);
      expect(find.text('Avaliar na Play Store'), findsOneWidget);
      expect(
        find.textContaining('sem anúncios e nada fica travado'),
        findsOneWidget,
      );
      expect(
        find.textContaining('deixar uma avaliação na Play Store'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Não é desenvolvido, endossado ou afiliado'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Pokémon © Nintendo / Creatures Inc. / GAME FREAK'),
        findsOneWidget,
      );
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      await tester.ensureVisible(find.text('Avaliar na Play Store'));
      await tester.tap(find.text('Avaliar na Play Store'));
      await tester.pumpAndSettle();

      expect(reviewService.settingsCalls, 1);
    },
  );

  testWidgets(
    'about page hides Play Store mention and CTA when Play Store unavailable',
    (tester) async {
      await pumpLocalizedApp(
        tester,
        child: const AboutPage(),
        overrides: [
          canOfferPlayStoreProvider.overrideWithValue(false),
          packageInfoProvider.overrideWith(
            (ref) async => PackageInfo(
              appName: 'PokeData',
              packageName: 'com.example.pokedex',
              version: '2.0.0',
              buildNumber: '42',
            ),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Doar no Ko-fi'), findsOneWidget);
      expect(find.text('Avaliar na Play Store'), findsNothing);
      expect(find.textContaining('Play Store'), findsNothing);
      expect(
        find.textContaining('sem anúncios e nada fica travado'),
        findsOneWidget,
      );
    },
  );

  testWidgets('tapping version on about page opens version history modal', (
    tester,
  ) async {
    final json = jsonEncode({
      'releases': [
        {
          'version': '2.0.0',
          'versionCode': 42,
          'date': '2026-12-20',
          'notes': {
            'pt': ['Novidades da versão 2.0.'],
            'en': ['Version 2.0 news.'],
          },
        },
      ],
    });

    await pumpLocalizedApp(
      tester,
      child: const AboutPage(),
      overrides: [
        firebaseUnavailableOverride,
        canOfferPlayStoreProvider.overrideWithValue(true),
        packageInfoProvider.overrideWith(
          (ref) async => PackageInfo(
            appName: 'PokeData',
            packageName: 'com.example.pokedex',
            version: '2.0.0',
            buildNumber: '42',
          ),
        ),
        whatsNewChangelogLoaderProvider.overrideWithValue(
          WhatsNewChangelogLoader(
            bundle: MemoryAssetBundle({whatsNewChangelogAssetPath: json}),
          ),
        ),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Versão 2.0.0 (42)'));
    await tester.pumpAndSettle();

    expect(find.text('Histórico de versões'), findsOneWidget);
    expect(find.text('Novidades da versão 2.0.'), findsOneWidget);
    expect(find.text('Jogar'), findsOneWidget);
    expect(find.text('Avaliar o app'), findsOneWidget);
    expect(find.text('Doar'), findsOneWidget);
    expect(find.text('Fechar'), findsOneWidget);
  });
}
