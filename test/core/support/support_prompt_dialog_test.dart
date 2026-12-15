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
      find.text('Se puder, um café ajuda a manter o app no ar e a melhorar ele.'),
      findsOneWidget,
    );
    expect(find.text('Doar no Ko-fi'), findsOneWidget);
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
}
