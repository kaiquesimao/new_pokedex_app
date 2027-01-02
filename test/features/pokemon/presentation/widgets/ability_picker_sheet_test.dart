import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/ability_picker_sheet.dart';

const _sampleAbilities = <String>[
  'adaptability',
  'blaze',
  'chlorophyll',
  'overgrow',
  'solar-power',
  'torrent',
];

Future<void> _pumpLauncher(
  WidgetTester tester, {
  required ValueChanged<String?> onSelected,
  String? selectedAbility,
  AbilityPickerLabels? labels,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showAbilityPickerSheet(
              context,
              abilities: _sampleAbilities,
              selectedAbility: selectedAbility,
              onSelected: onSelected,
              labels: labels,
            ),
            child: const Text('Open picker'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open picker'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lists formatted abilities and marks selected item', (
    tester,
  ) async {
    String? picked;
    await _pumpLauncher(
      tester,
      selectedAbility: 'solar-power',
      onSelected: (value) => picked = value,
    );

    expect(find.text('Ability'), findsOneWidget);
    expect(find.text('Solar Power'), findsOneWidget);
    expect(find.text('Blaze'), findsOneWidget);

    final selectedTile = find.byKey(
      const ValueKey('ability_picker_item_solar-power'),
    );
    expect(
      find.descendant(
        of: selectedTile,
        matching: find.byIcon(Icons.check_circle),
      ),
      findsOneWidget,
    );
    expect(picked, isNull);
  });

  testWidgets('search narrows list by formatted label and raw slug', (
    tester,
  ) async {
    await _pumpLauncher(tester, onSelected: (_) {});

    final searchField = find.byKey(const ValueKey('ability_picker_search_field'));
    await tester.enterText(searchField, 'solar power');
    await tester.pumpAndSettle();

    expect(find.text('Solar Power'), findsOneWidget);
    expect(find.text('Blaze'), findsNothing);

    await tester.enterText(searchField, 'solar-p');
    await tester.pumpAndSettle();

    expect(find.text('Solar Power'), findsOneWidget);

    await tester.enterText(searchField, 'zzzzzz');
    await tester.pumpAndSettle();

    expect(find.text('No abilities found'), findsOneWidget);
  });

  testWidgets('tapping an ability selects slug and closes sheet', (
    tester,
  ) async {
    String? picked = 'initial';
    var calls = 0;

    await _pumpLauncher(
      tester,
      onSelected: (value) {
        calls++;
        picked = value;
      },
    );

    await tester.tap(
      find.byKey(const ValueKey('ability_picker_item_solar-power')),
    );
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(picked, 'solar-power');
    expect(
      find.byKey(const ValueKey('ability_picker_search_field')),
      findsNothing,
    );
  });

  testWidgets('tapping Clear calls onSelected(null) and closes sheet', (
    tester,
  ) async {
    String? picked = 'blaze';
    var calls = 0;

    await _pumpLauncher(
      tester,
      selectedAbility: 'blaze',
      onSelected: (value) {
        calls++;
        picked = value;
      },
    );

    await tester.tap(find.byKey(const ValueKey('ability_picker_clear_button')));
    await tester.pumpAndSettle();

    expect(calls, 1);
    expect(picked, isNull);
    expect(
      find.byKey(const ValueKey('ability_picker_search_field')),
      findsNothing,
    );
  });

  testWidgets('renders custom localized labels', (tester) async {
    await _pumpLauncher(
      tester,
      onSelected: (_) {},
      labels: const AbilityPickerLabels(
        title: 'Habilidade',
        searchHint: 'Buscar habilidade...',
        clearLabel: 'Limpar',
        emptyMessage: 'Nenhuma habilidade encontrada',
      ),
    );

    expect(find.text('Habilidade'), findsOneWidget);
    expect(find.text('Buscar habilidade...'), findsOneWidget);
    expect(find.text('Limpar'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('ability_picker_search_field')),
      'inexistente',
    );
    await tester.pumpAndSettle();

    expect(find.text('Nenhuma habilidade encontrada'), findsOneWidget);
  });
}
