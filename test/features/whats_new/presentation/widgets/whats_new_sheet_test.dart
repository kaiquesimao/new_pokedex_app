import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/whats_new/domain/changelog_release.dart';
import 'package:pokedex_app/features/whats_new/presentation/widgets/whats_new_sheet.dart';

import '../../../../helpers/l10n_test_helper.dart';

void main() {
  const sampleReleases = [
    ChangelogRelease(
      version: '1.7.4',
      versionCode: 37,
      date: '2026-12-17',
      notes: ['Novo card Pokémon do dia.'],
    ),
    ChangelogRelease(
      version: '1.6.0',
      versionCode: 15,
      date: '2026-09-25',
      notes: ['Novo minigame Quem é esse Pokémon?.'],
    ),
  ];

  testWidgets('sheet expands only latest release and toggles older releases', (
    tester,
  ) async {
    final actions = <WhatsNewSheetAction?>[];

    await pumpLocalizedApp(
      tester,
      child: Builder(
        builder: (context) {
          return TextButton(
            onPressed: () async {
              actions.add(
                await showWhatsNewSheet(
                  context,
                  releases: sampleReleases,
                ),
              );
            },
            child: const Text('open'),
          );
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('O que há de novo'), findsOneWidget);
    expect(find.text('Atual'), findsOneWidget);
    expect(find.text('Novo card Pokémon do dia.'), findsOneWidget);
    expect(find.text('Novo minigame Quem é esse Pokémon?.'), findsNothing);
    expect(find.text('Entendi'), findsOneWidget);
    expect(find.text('Jogar'), findsOneWidget);
    expect(find.text('Avaliar o app'), findsOneWidget);
    expect(find.text('Doar'), findsOneWidget);

    await tester.tap(find.text('Versão 1.6.0'));
    await tester.pumpAndSettle();

    expect(find.text('Novo minigame Quem é esse Pokémon?.'), findsOneWidget);

    await tester.tap(find.text('Jogar'));
    await tester.pumpAndSettle();

    expect(actions.single, WhatsNewSheetAction.play);
    expect(find.text('O que há de novo'), findsNothing);
  });

  testWidgets('manual mode uses history title, close button, and shortcuts', (
    tester,
  ) async {
    final actions = <WhatsNewSheetAction?>[];

    await pumpLocalizedApp(
      tester,
      child: Builder(
        builder: (context) {
          return TextButton(
            onPressed: () async {
              actions.add(
                await showWhatsNewSheet(
                  context,
                  releases: sampleReleases,
                  isManualOpen: true,
                ),
              );
            },
            child: const Text('open'),
          );
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Histórico de versões'), findsOneWidget);
    expect(find.text('Fechar'), findsOneWidget);
    expect(find.text('Jogar'), findsOneWidget);
    expect(find.text('Avaliar o app'), findsOneWidget);
    expect(find.text('Doar'), findsOneWidget);

    await tester.tap(find.text('Doar'));
    await tester.pumpAndSettle();

    expect(actions.single, WhatsNewSheetAction.donate);
    expect(find.text('Histórico de versões'), findsNothing);
  });
}
