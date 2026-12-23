import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/providers/home_tutorial_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HomeTutorialStepId metadata', () {
    test('maps shell branch indices and detail route requirements', () {
      expect(HomeTutorialStepId.values, hasLength(8));

      expect(HomeTutorialStepId.searchAndFilters.shellBranchIndex, 0);
      expect(HomeTutorialStepId.searchAndFilters.requiresDetailRoute, isFalse);

      expect(HomeTutorialStepId.discovery.shellBranchIndex, 0);
      expect(HomeTutorialStepId.discovery.requiresDetailRoute, isFalse);

      expect(HomeTutorialStepId.detailCry.shellBranchIndex, 0);
      expect(HomeTutorialStepId.detailCry.requiresDetailRoute, isTrue);

      expect(HomeTutorialStepId.detailAudioAndInfo.shellBranchIndex, 0);
      expect(HomeTutorialStepId.detailAudioAndInfo.requiresDetailRoute, isTrue);

      expect(HomeTutorialStepId.regions.shellBranchIndex, 1);
      expect(HomeTutorialStepId.regions.requiresDetailRoute, isFalse);

      expect(HomeTutorialStepId.game.shellBranchIndex, 2);
      expect(HomeTutorialStepId.game.requiresDetailRoute, isFalse);

      expect(HomeTutorialStepId.favorites.shellBranchIndex, 3);
      expect(HomeTutorialStepId.favorites.requiresDetailRoute, isFalse);

      expect(HomeTutorialStepId.settings.shellBranchIndex, 4);
      expect(HomeTutorialStepId.settings.requiresDetailRoute, isFalse);
    });
  });

  group('HomeTutorialNotifier', () {
    test('readHomeTutorialCompleted returns false by default', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      expect(readHomeTutorialCompleted(prefs), isFalse);
    });

    test('tryAutoStart activates only when not completed', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );

      expect(container.read(homeTutorialActiveStepProvider), isNull);

      container.read(homeTutorialProvider.notifier).tryAutoStart();

      final state = container.read(homeTutorialProvider);
      expect(state.isActive, isTrue);
      expect(state.stepIndex, 0);
      expect(state.isFirstStep, isTrue);
      expect(state.currentStep, HomeTutorialStepId.searchAndFilters);
      expect(
        container.read(homeTutorialActiveStepProvider),
        HomeTutorialStepId.searchAndFilters,
      );
    });

    test('tryAutoStart is a no-op when already completed', () async {
      SharedPreferences.setMockInitialValues({
        homeTutorialCompletedKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );

      container.read(homeTutorialProvider.notifier).tryAutoStart();

      expect(container.read(homeTutorialProvider).isActive, isFalse);
      expect(container.read(homeTutorialProvider).completed, isTrue);
      expect(container.read(homeTutorialActiveStepProvider), isNull);
    });

    test('next advances steps, syncs active step, then completes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      final notifier = container.read(homeTutorialProvider.notifier)
        ..tryAutoStart();

      for (var i = 0; i < HomeTutorialStepId.values.length - 1; i++) {
        await notifier.next();
        expect(container.read(homeTutorialProvider).stepIndex, i + 1);
        expect(
          container.read(homeTutorialActiveStepProvider),
          HomeTutorialStepId.values[i + 1],
        );
      }

      expect(container.read(homeTutorialProvider).isLastStep, isTrue);
      await notifier.next();

      expect(container.read(homeTutorialProvider).isActive, isFalse);
      expect(container.read(homeTutorialProvider).completed, isTrue);
      expect(container.read(homeTutorialActiveStepProvider), isNull);
      expect(readHomeTutorialCompleted(prefs), isTrue);
    });

    test('previous decrements stepIndex and is a no-op on step 0', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      final notifier = container.read(homeTutorialProvider.notifier)
        ..tryAutoStart()
        ..previous();
      expect(container.read(homeTutorialProvider).stepIndex, 0);
      expect(
        container.read(homeTutorialActiveStepProvider),
        HomeTutorialStepId.searchAndFilters,
      );

      await notifier.next();
      expect(container.read(homeTutorialProvider).stepIndex, 1);
      expect(
        container.read(homeTutorialActiveStepProvider),
        HomeTutorialStepId.discovery,
      );

      notifier.previous();
      expect(container.read(homeTutorialProvider).stepIndex, 0);
      expect(
        container.read(homeTutorialActiveStepProvider),
        HomeTutorialStepId.searchAndFilters,
      );
    });

    test('skip marks tutorial completed and clears active step', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      container.read(homeTutorialProvider.notifier).tryAutoStart();

      await container.read(homeTutorialProvider.notifier).skip();

      expect(container.read(homeTutorialProvider).completed, isTrue);
      expect(container.read(homeTutorialProvider).isActive, isFalse);
      expect(container.read(homeTutorialActiveStepProvider), isNull);
      expect(readHomeTutorialCompleted(prefs), isTrue);
    });

    test('replay clears completed, restarts tour, and syncs active step', () async {
      SharedPreferences.setMockInitialValues({
        homeTutorialCompletedKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );

      await container.read(homeTutorialProvider.notifier).replay();

      final state = container.read(homeTutorialProvider);
      expect(state.completed, isFalse);
      expect(state.isActive, isTrue);
      expect(state.stepIndex, 0);
      expect(
        container.read(homeTutorialActiveStepProvider),
        HomeTutorialStepId.searchAndFilters,
      );
      expect(readHomeTutorialCompleted(prefs), isFalse);
    });
  });
}
