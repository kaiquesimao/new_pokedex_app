import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_search_matcher.dart';
import 'package:pokedex_app/shared/widgets/pokemon_autocomplete_search_bar.dart';

import '../../helpers/l10n_test_helper.dart';

void main() {
  const candidates = [
    PokemonSearchCandidate(
      pokemonId: 1,
      slug: 'bulbasaur',
      localizedName: 'Bulbasaur',
    ),
    PokemonSearchCandidate(
      pokemonId: 4,
      slug: 'charmander',
      localizedName: 'Charmander',
    ),
    PokemonSearchCandidate(
      pokemonId: 25,
      slug: 'pikachu',
      localizedName: 'Pikachu',
    ),
    PokemonSearchCandidate(
      pokemonId: 250,
      slug: 'ho-oh',
      localizedName: 'Ho-Oh',
    ),
  ];

  testWidgets('typing #25 shows Pikachu suggestion overlay', (tester) async {
    await pumpLocalizedApp(
      tester,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: PokemonAutocompleteSearchBar(
            suggestionsSource: candidates,
            onChanged: (_) {},
            onSuggestionSelected: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '#25');
    await tester.pump();

    expect(find.text('Nº025'), findsOneWidget);
    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('Ho-Oh'), findsOneWidget);
    expect(find.text('Bulbasaur'), findsNothing);
  });

  testWidgets('typing pika shows suggestion and tapping selects it', (
    tester,
  ) async {
    PokemonSearchCandidate? selected;

    await pumpLocalizedApp(
      tester,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: PokemonAutocompleteSearchBar(
            suggestionsSource: candidates,
            onChanged: (_) {},
            onSuggestionSelected: (candidate) => selected = candidate,
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'pika');
    await tester.pump();

    expect(find.text('Pikachu'), findsOneWidget);

    await tester.tap(find.text('Pikachu'));
    await tester.pump();

    expect(selected, isNotNull);
    expect(selected!.pokemonId, 25);
    // Overlay should be dismissed after selection.
    expect(find.text('Nº025'), findsNothing);
  });

  testWidgets('clear button clears input, closes overlay, and notifies empty', (
    tester,
  ) async {
    final changes = <String>[];

    await pumpLocalizedApp(
      tester,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: PokemonAutocompleteSearchBar(
            suggestionsSource: candidates,
            onChanged: changes.add,
            onSuggestionSelected: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'pika');
    await tester.pump();

    expect(find.text('Nº025'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(changes, contains(''));
    expect(find.text('Nº025'), findsNothing);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, isEmpty);
  });

  testWidgets('debounces onChanged callback by 250ms', (tester) async {
    final changes = <String>[];

    await pumpLocalizedApp(
      tester,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: PokemonAutocompleteSearchBar(
            suggestionsSource: candidates,
            onChanged: changes.add,
            onSuggestionSelected: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'pika');
    await tester.pump(const Duration(milliseconds: 100));
    expect(changes, isEmpty);

    await tester.pump(const Duration(milliseconds: 160));
    expect(changes, ['pika']);
  });

  testWidgets('unfocus closes overlay and disposes cleanly', (tester) async {
    await pumpLocalizedApp(
      tester,
      child: Scaffold(
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: PokemonAutocompleteSearchBar(
                suggestionsSource: candidates,
                onChanged: (_) {},
                onSuggestionSelected: (_) {},
              ),
            ),
            const Expanded(
              child: SizedBox.expand(child: Text('Outside area')),
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'char');
    await tester.pump();

    expect(find.text('Nº004'), findsOneWidget);

    await tester.tap(find.text('Outside area'));
    await tester.pump();

    expect(find.text('Nº004'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disposing while overlay is open does not throw', (tester) async {
    await pumpLocalizedApp(
      tester,
      child: Scaffold(
        body: PokemonAutocompleteSearchBar(
          suggestionsSource: candidates,
          onChanged: (_) {},
          onSuggestionSelected: (_) {},
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'pika');
    await tester.pump();
    expect(find.text('Nº025'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  testWidgets('uses regional number when showRegionalNumber is true', (
    tester,
  ) async {
    const regional = [
      PokemonSearchCandidate(
        pokemonId: 152,
        slug: 'chikorita',
        localizedName: 'Chikorita',
        regionalNumber: 1,
      ),
    ];

    await pumpLocalizedApp(
      tester,
      child: Scaffold(
        body: PokemonAutocompleteSearchBar(
          suggestionsSource: regional,
          showRegionalNumber: true,
          onChanged: (_) {},
          onSuggestionSelected: (_) {},
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), '#1');
    await tester.pump();

    expect(find.text('Nº001'), findsOneWidget);
    expect(find.text('Chikorita'), findsOneWidget);
  });

  testWidgets('renders scopeTrailing inside unified bar and keeps overlay width', (
    tester,
  ) async {
    var scopeTapped = false;

    await pumpLocalizedApp(
      tester,
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: PokemonAutocompleteSearchBar(
            key: const Key('search_bar_with_scope'),
            suggestionsSource: candidates,
            onChanged: (_) {},
            onSuggestionSelected: (_) {},
            scopeTrailing: TextButton(
              key: const Key('scope_trailing_button'),
              onPressed: () => scopeTapped = true,
              child: const Text('Pokémon'),
            ),
          ),
        ),
      ),
    );

    final barWidth = tester
        .getSize(find.byKey(const Key('search_bar_with_scope')))
        .width;
    expect(find.byKey(const Key('scope_trailing_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('scope_trailing_button')));
    await tester.pump();
    expect(scopeTapped, isTrue);

    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'pika');
    await tester.pump();

    expect(find.text('Pikachu'), findsOneWidget);
    final overlayMaterial = tester.widget<Material>(
      find.ancestor(
        of: find.text('Pikachu'),
        matching: find.byType(Material),
      ).first,
    );
    final overlayWidth = tester
        .getSize(
          find.ancestor(
            of: find.text('Pikachu'),
            matching: find.byWidget(overlayMaterial),
          ),
        )
        .width;
    expect(overlayWidth, closeTo(barWidth, 1.0));
  });

  testWidgets(
    'showSuggestionsOverlay false suppresses dropdown while keeping onChanged, debounce, clear, and scopeTrailing',
    (tester) async {
      final changes = <String>[];
      var scopeTapped = false;
      PokemonSearchCandidate? selected;

      await pumpLocalizedApp(
        tester,
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: PokemonAutocompleteSearchBar(
              suggestionsSource: candidates,
              showSuggestionsOverlay: false,
              onChanged: changes.add,
              onSuggestionSelected: (candidate) => selected = candidate,
              scopeTrailing: TextButton(
                key: const Key('scope_trailing_no_overlay'),
                onPressed: () => scopeTapped = true,
                child: const Text('Pokémon'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'pika');
      await tester.pump();

      // Overlay suggestion row must not appear.
      expect(find.text('Nº025'), findsNothing);
      expect(find.text('Pikachu'), findsNothing);
      expect(selected, isNull);

      // Debounce still delays onChanged by 250ms.
      await tester.pump(const Duration(milliseconds: 100));
      expect(changes, isEmpty);
      await tester.pump(const Duration(milliseconds: 160));
      expect(changes, ['pika']);

      // scopeTrailing still works.
      await tester.tap(find.byKey(const Key('scope_trailing_no_overlay')));
      await tester.pump();
      expect(scopeTapped, isTrue);

      // Clear button still clears text and notifies empty.
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(changes, ['pika', '']);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller?.text, isEmpty);
    },
  );
}
