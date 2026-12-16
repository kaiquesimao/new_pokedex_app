import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/support/android_web_install_prompt.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';

import '../../helpers/l10n_test_helper.dart';

void main() {
  testWidgets('does not show install dialog when not on Android Web', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      overrides: [isAndroidWebBrowserProvider.overrideWithValue(false)],
      child: const Scaffold(
        body: AndroidWebInstallPromptHost(delay: Duration.zero),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PokeData na Play Store'), findsNothing);
  });

  testWidgets('shows install dialog on Android Web and opens store on CTA', (
    tester,
  ) async {
    var storeOpens = 0;

    await pumpLocalizedApp(
      tester,
      overrides: [isAndroidWebBrowserProvider.overrideWithValue(true)],
      child: Scaffold(
        body: AndroidWebInstallPromptHost(
          delay: const Duration(milliseconds: 50),
          openStore: () async {
            storeOpens++;
            return true;
          },
        ),
      ),
    );

    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();

    expect(find.text('PokeData na Play Store'), findsOneWidget);
    expect(
      find.textContaining('Você está usando a versão web em um Android'),
      findsOneWidget,
    );
    expect(find.text('Instalar na Play Store'), findsOneWidget);
    expect(find.text('Continuar na web'), findsOneWidget);

    await tester.tap(find.text('Instalar na Play Store'));
    await tester.pumpAndSettle();

    expect(storeOpens, 1);
    expect(find.text('PokeData na Play Store'), findsNothing);
  });

  testWidgets('continue on web dismisses dialog without opening store', (
    tester,
  ) async {
    var storeOpens = 0;

    await pumpLocalizedApp(
      tester,
      overrides: [isAndroidWebBrowserProvider.overrideWithValue(true)],
      child: Scaffold(
        body: AndroidWebInstallPromptHost(
          delay: Duration.zero,
          openStore: () async {
            storeOpens++;
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continuar na web'));
    await tester.pumpAndSettle();

    expect(storeOpens, 0);
    expect(find.text('PokeData na Play Store'), findsNothing);
  });
}
