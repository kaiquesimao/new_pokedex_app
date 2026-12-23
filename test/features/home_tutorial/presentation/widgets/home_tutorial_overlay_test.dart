import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/providers/home_tutorial_provider.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_overlay.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_target.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/l10n_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('skip completes tutorial and hides overlay', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    late ProviderContainer container;
    await pumpLocalizedApp(
      tester,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return const Stack(
            children: [
              Scaffold(
                body: HomeTutorialTarget(
                  step: HomeTutorialStepId.searchAndFilters,
                  child: SizedBox(width: 200, height: 48),
                ),
              ),
              HomeTutorialOverlayHost(),
            ],
          );
        },
      ),
    );

    container.read(homeTutorialProvider.notifier).tryAutoStart();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Buscar, filtrar e formas'), findsOneWidget);
    expect(find.text('Pular'), findsOneWidget);
    expect(find.text('Voltar'), findsNothing);

    await tester.tap(find.text('Pular'));
    await tester.pumpAndSettle();

    expect(find.text('Buscar, filtrar e formas'), findsNothing);
    expect(container.read(homeTutorialProvider).completed, isTrue);
    expect(container.read(homeTutorialActiveStepProvider), isNull);
  });

  testWidgets('next advances to discovery and back returns to first step', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    late ProviderContainer container;
    await pumpLocalizedApp(
      tester,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return const Stack(
            children: [
              Scaffold(
                body: Column(
                  children: [
                    HomeTutorialTarget(
                      step: HomeTutorialStepId.searchAndFilters,
                      child: SizedBox(width: 200, height: 48),
                    ),
                    HomeTutorialTarget(
                      step: HomeTutorialStepId.discovery,
                      child: SizedBox(width: 200, height: 100),
                    ),
                  ],
                ),
              ),
              HomeTutorialOverlayHost(),
            ],
          );
        },
      ),
    );

    container.read(homeTutorialProvider.notifier).tryAutoStart();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();

    expect(find.text('Descoberta diária'), findsOneWidget);
    expect(find.text('Voltar'), findsOneWidget);
    expect(container.read(homeTutorialProvider).stepIndex, 1);

    await tester.tap(find.text('Voltar'));
    await tester.pumpAndSettle();

    expect(find.text('Buscar, filtrar e formas'), findsOneWidget);
    expect(find.text('Voltar'), findsNothing);
    expect(container.read(homeTutorialProvider).stepIndex, 0);
  });

  testWidgets('advances through all steps and finishes with Entendi', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    late ProviderContainer container;
    await pumpLocalizedApp(
      tester,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return const Stack(
            children: [
              Scaffold(body: SizedBox.expand()),
              HomeTutorialOverlayHost(),
            ],
          );
        },
      ),
    );

    container.read(homeTutorialProvider.notifier).tryAutoStart();
    await tester.pumpAndSettle();

    for (var i = 0; i < HomeTutorialStepId.values.length - 1; i++) {
      expect(find.text('Próximo'), findsOneWidget);
      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Ajustes e novidades'), findsOneWidget);
    expect(find.text('Entendi'), findsOneWidget);

    await tester.tap(find.text('Entendi'));
    await tester.pumpAndSettle();

    expect(find.text('Ajustes e novidades'), findsNothing);
    expect(container.read(homeTutorialProvider).completed, isTrue);
    expect(container.read(homeTutorialProvider).isActive, isFalse);
  });

  testWidgets('renders tooltip cleanly when target is not mounted', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    late ProviderContainer container;
    await pumpLocalizedApp(
      tester,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return const Stack(
            children: [
              Scaffold(body: SizedBox.shrink()),
              HomeTutorialOverlayHost(),
            ],
          );
        },
      ),
    );

    container.read(homeTutorialProvider.notifier).tryAutoStart();
    await tester.pumpAndSettle();

    expect(find.text('Buscar, filtrar e formas'), findsOneWidget);
    expect(find.text('Passo 1 de 8'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
