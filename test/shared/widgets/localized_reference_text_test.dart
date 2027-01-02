import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/locale/machine_translation_backend.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/shared/widgets/localized_reference_text.dart';
import 'package:shimmer/shimmer.dart';

import '../../helpers/l10n_test_helper.dart';

void main() {
  testWidgets('renders English fallback immediately when targetLang is en', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      locale: AppLocale.en,
      child: const Scaffold(
        body: LocalizedReferenceText(
          fallbackName: 'Thunderbolt',
          targetLang: 'en',
        ),
      ),
    );

    expect(find.text('Thunderbolt'), findsOneWidget);
    expect(find.byType(LocalizedTextShimmerBar), findsNothing);
  });

  testWidgets('renders PT-BR immediately from cachedTranslations map', (
    tester,
  ) async {
    var providerCalled = false;

    await pumpLocalizedApp(
      tester,
      overrides: [
        referenceLocalizedLabelProvider((
          fallbackName: 'Thunderbolt',
          targetLang: 'pt-br',
        )).overrideWith((ref) async {
          providerCalled = true;
          return 'Should Not Be Used';
        }),
      ],
      child: const Scaffold(
        body: LocalizedReferenceText(
          fallbackName: 'Thunderbolt',
          targetLang: 'pt-br',
          cachedTranslations: {'Thunderbolt': 'Relâmpago'},
        ),
      ),
    );

    expect(find.text('Relâmpago'), findsOneWidget);
    expect(find.text('Thunderbolt'), findsNothing);
    expect(find.byType(LocalizedTextShimmerBar), findsNothing);
    expect(providerCalled, isFalse);
  });

  testWidgets('renders PT-BR immediately from seeded RAM backend cache', (
    tester,
  ) async {
    final backend = InMemoryMachineTranslationBackend(
      translateFn: (_, _, _) async => throw StateError('must not be called'),
    )..seedRamCache(
        fromLang: 'en',
        toLang: 'pt-br',
        entries: const {'Overgrow': 'Supercrescimento'},
      );

    await pumpLocalizedApp(
      tester,
      overrides: [
        machineTranslationBackendProvider.overrideWithValue(backend),
      ],
      child: const Scaffold(
        body: LocalizedReferenceText(
          fallbackName: 'Overgrow',
          targetLang: 'pt-br',
        ),
      ),
    );

    expect(find.text('Supercrescimento'), findsOneWidget);
    expect(find.text('Overgrow'), findsNothing);
    expect(find.byType(LocalizedTextShimmerBar), findsNothing);
  });

  testWidgets(
    'shows shimmer without flashing English while PT-BR translation loads',
    (tester) async {
      final completer = Completer<String>();
      final backend = InMemoryMachineTranslationBackend(
        translateFn: (_, _, _) async => throw Exception('offline'),
      );

      await pumpLocalizedApp(
        tester,
        overrides: [
          machineTranslationBackendProvider.overrideWithValue(backend),
          referenceLocalizedLabelProvider((
            fallbackName: 'Leftovers',
            targetLang: 'pt-br',
          )).overrideWith((ref) => completer.future),
        ],
        child: const Scaffold(
          body: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: LocalizedReferenceText(
              fallbackName: 'Leftovers',
              targetLang: 'pt-br',
            ),
          ),
        ),
      );

      expect(find.byType(LocalizedTextShimmerBar), findsOneWidget);
      // Reduced-motion mode avoids infinite Shimmer animation.
      expect(find.byType(Shimmer), findsNothing);
      expect(find.text('Leftovers'), findsNothing);

      completer.complete('Restos');
      await tester.pumpAndSettle();

      expect(find.byType(LocalizedTextShimmerBar), findsNothing);
      expect(find.text('Restos'), findsOneWidget);
      expect(find.text('Leftovers'), findsNothing);
    },
  );

  testWidgets('falls back to English text when provider errors', (
    tester,
  ) async {
    final backend = InMemoryMachineTranslationBackend(
      translateFn: (_, _, _) async => throw Exception('offline'),
    );

    await pumpLocalizedApp(
      tester,
      overrides: [
        machineTranslationBackendProvider.overrideWithValue(backend),
        referenceLocalizedLabelProvider((
          fallbackName: 'Solar Power',
          targetLang: 'pt-br',
        )).overrideWith((ref) async => throw Exception('boom')),
      ],
      child: const Scaffold(
        body: LocalizedReferenceText(
          fallbackName: 'Solar Power',
          targetLang: 'pt-br',
        ),
      ),
    );

    expect(find.byType(LocalizedTextShimmerBar), findsNothing);
    expect(find.text('Solar Power'), findsOneWidget);
  });
}
