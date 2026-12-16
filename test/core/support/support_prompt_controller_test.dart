import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/support/support_prompt_controller.dart';
import 'package:pokedex_app/core/support/support_prompt_policy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SupportPromptController', () {
    late SharedPreferences prefs;
    late DateTime now;
    late SupportPromptController controller;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      now = DateTime(2026, 10, 22, 15);
      controller = SupportPromptController(
        prefs: prefs,
        clock: () => now,
        startedAt: now.subtract(const Duration(minutes: 5)),
      );
    });

    test('canShowSurpriseToday flips when the day key is stored', () async {
      expect(controller.canShowSurpriseToday, isTrue);
      await prefs.setString(
        SupportPromptPolicy.lastShownDateKey,
        SupportPromptPolicy.localDayKey(now),
      );
      expect(controller.canShowSurpriseToday, isFalse);

      now = DateTime(2026, 10, 23, 9);
      expect(controller.canShowSurpriseToday, isTrue);
    });

    test('pastStartupGrace is false inside the first 60s', () {
      final young = SupportPromptController(
        prefs: prefs,
        clock: () => now,
        startedAt: now.subtract(const Duration(seconds: 30)),
      );
      expect(young.pastStartupGrace, isFalse);
      expect(controller.pastStartupGrace, isTrue);
    });

    test('recordDetailOpen triggers only on the 5th open', () {
      for (var i = 1; i <= 4; i++) {
        expect(controller.recordDetailOpen(), isFalse, reason: 'open $i');
      }
      expect(controller.recordDetailOpen(), isTrue, reason: 'open 5');
      expect(controller.recordDetailOpen(), isFalse, reason: 'open 6');
      expect(controller.sessionDetailOpens, 6);
    });

    testWidgets('maybeAfterGameFinished ignores scores below 3', (
      tester,
    ) async {
      await pumpLocalizedApp(
        tester,
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => scheduleSupportPrompt(
                () => controller.maybeAfterGameFinished(
                  context,
                  finalScore: 2,
                ),
              ),
              child: const Text('finish'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('finish'));
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
      expect(prefs.getString(SupportPromptPolicy.lastShownDateKey), isNull);
    });

    testWidgets(
      'maybeAfterGameFinished opens dialog after 700ms when eligible',
      (tester) async {
        await pumpLocalizedApp(
          tester,
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => scheduleSupportPrompt(
                  () => controller.maybeAfterGameFinished(
                    context,
                    finalScore: 3,
                  ),
                ),
                child: const Text('finish'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('finish'));
        await tester.pump(const Duration(milliseconds: 650));
        expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();

        expect(find.text('Obrigado por apoiar o PokeData'), findsOneWidget);
        expect(
          prefs.getString(SupportPromptPolicy.lastShownDateKey),
          SupportPromptPolicy.localDayKey(now),
        );
      },
    );

    testWidgets(
      'maybeAfterGameFinished skips dialog and cooldown if canPresent is false',
      (tester) async {
        var allowed = true;
        await pumpLocalizedApp(
          tester,
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => scheduleSupportPrompt(
                  () => controller.maybeAfterGameFinished(
                    context,
                    finalScore: 4,
                    canPresent: () => allowed,
                  ),
                ),
                child: const Text('finish'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('finish'));
        await tester.pump(const Duration(milliseconds: 300));
        allowed = false;
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Obrigado por apoiar o PokeData'), findsNothing);
        expect(prefs.getString(SupportPromptPolicy.lastShownDateKey), isNull);
      },
    );
  });
}
