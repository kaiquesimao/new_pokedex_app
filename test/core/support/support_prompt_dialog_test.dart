import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/support/support_prompt_dialog.dart';

import '../../helpers/l10n_test_helper.dart';

class _RecordingAnalytics extends NoOpAppAnalytics {
  final events = <String>[];

  @override
  void supportPromptShown({required String trigger}) {
    events.add('shown:$trigger');
  }

  @override
  void supportPromptDismissed({required String trigger}) {
    events.add('dismissed:$trigger');
  }

  @override
  void supportDonationClicked({required String source}) {
    events.add('clicked:$source');
  }

  @override
  void supportRateClicked({required String source}) {
    events.add('rate:$source');
  }
}

void main() {
  testWidgets('support prompt dialog shows title, body, and actions', (
    tester,
  ) async {
    final analytics = _RecordingAnalytics();
    await pumpLocalizedApp(
      tester,
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showSupportPromptDialog(
                  context,
                  analytics: analytics,
                  trigger: 'second_favorite',
                  showPlayStoreOption: true,
                ),
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Obrigado por apoiar o PokeData'), findsOneWidget);
    expect(
      find.text(
        'Se puder, um café ajuda a manter o app no ar e sempre evoluindo. '
        'Não deu pra doar? Sem problemas — deixa pelo menos uma avaliação '
        'na Play Store, isso já ajuda demais!',
      ),
      findsOneWidget,
    );
    expect(find.text('Doar no Ko-fi'), findsOneWidget);
    expect(find.text('Avaliar na Play Store'), findsOneWidget);
    expect(find.text('Agora não'), findsOneWidget);
    expect(analytics.events, ['shown:second_favorite']);

    await tester.tap(find.text('Agora não'));
    await tester.pumpAndSettle();
    expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
    expect(analytics.events, [
      'shown:second_favorite',
      'dismissed:second_favorite',
    ]);
  });

  testWidgets('records donation click when primary CTA is tapped', (
    tester,
  ) async {
    final analytics = _RecordingAnalytics();
    await pumpLocalizedApp(
      tester,
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showSupportPromptDialog(
                  context,
                  analytics: analytics,
                  trigger: 'game_streak',
                  showPlayStoreOption: true,
                ),
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Doar no Ko-fi'));
    await tester.pumpAndSettle();

    expect(analytics.events, [
      'shown:game_streak',
      'clicked:prompt_game_streak',
    ]);
  });

  testWidgets('invokes rate action and records analytics when rate CTA tapped', (
    tester,
  ) async {
    final analytics = _RecordingAnalytics();
    var rateCalls = 0;

    await pumpLocalizedApp(
      tester,
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showSupportPromptDialog(
                  context,
                  analytics: analytics,
                  trigger: 'detail_opens',
                  showPlayStoreOption: true,
                  onRateApp: () async {
                    rateCalls++;
                  },
                ),
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Avaliar na Play Store'));
    await tester.pumpAndSettle();

    expect(rateCalls, 1);
    expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
    expect(analytics.events, [
      'shown:detail_opens',
      'rate:prompt_detail_opens',
    ]);
  });

  testWidgets('hides Play Store copy and CTA when showPlayStoreOption is false', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showSupportPromptDialog(
                  context,
                  trigger: 'web_desktop',
                  showPlayStoreOption: false,
                ),
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Se puder, um café ajuda a manter o app no ar e sempre evoluindo.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('Play Store'), findsNothing);
    expect(find.text('Avaliar na Play Store'), findsNothing);
    expect(find.text('Doar no Ko-fi'), findsOneWidget);
  });
}
