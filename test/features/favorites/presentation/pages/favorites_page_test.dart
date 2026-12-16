import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/support/support_prompt_controller.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/favorites/presentation/pages/favorites_page.dart';
import 'package:pokedex_app/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_filters.dart';
import 'package:pokedex_app/features/pokemon/domain/repositories/pokemon_repository.dart';
import 'package:pokedex_app/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:pokedex_app/shared/widgets/empty_state_illustration.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/firebase_test_overrides.dart';
import '../../../../helpers/l10n_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('favorites page shows login CTA for guests', (tester) async {
    await pumpLocalizedApp(
      tester,
      child: const FavoritesPage(),
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    expect(
      find.text('Você precisa entrar em uma conta para fazer isso.'),
      findsOneWidget,
    );
    expect(find.text('Entre ou Cadastre-se'), findsOneWidget);
    expect(find.text('Você não favoritou nenhum Pokémon :('), findsNothing);
  });

  testWidgets('guest favorites empty state fits phone viewport without scroll', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpLocalizedApp(
      tester,
      child: const FavoritesPage(),
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    expect(find.byType(EmptyStateIllustration), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(EmptyStateIllustration),
        matching: find.byType(SingleChildScrollView),
      ),
      findsNothing,
    );

    final page = tester.getRect(find.byType(FavoritesPage));
    final cta = tester.getRect(find.text('Entre ou Cadastre-se'));
    expect(cta.bottom, lessThanOrEqualTo(page.bottom + 0.5));
    expect(cta.top, greaterThanOrEqualTo(page.top - 0.5));
  });

  testWidgets('authenticated empty favorites shows soft support CTA', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime(2026, 10, 22, 15);
    final support = SupportPromptController(
      prefs: prefs,
      clock: () => now,
      // Inside grace so auto-popup does not steal focus from the soft CTA.
      startedAt: now.subtract(const Duration(seconds: 10)),
    );

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await pumpLocalizedApp(
      tester,
      child: const FavoritesPage(),
      overrides: [
        firebaseUnavailableOverride,
        sharedPreferencesProvider.overrideWithValue(prefs),
        supportPromptControllerProvider.overrideWithValue(support),
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(
            isInitialized: true,
            isAuthenticated: true,
            uid: 'user-1',
            email: 'a@b.com',
            displayName: 'Trainer',
          ),
        ),
        favoritesProvider.overrideWith(_EmptyFavoritesNotifier.new),
      ],
    );

    expect(find.text('Você não favoritou nenhum Pokémon :('), findsOneWidget);
    expect(find.text('Apoie com um café'), findsOneWidget);

    await tester.tap(find.text('Apoie com um café'));
    await tester.pumpAndSettle();
    expect(find.text('Obrigado por apoiar o PokeData'), findsOneWidget);
  });

  testWidgets(
    'authenticated favorites loads summaries once via getSummariesByIds without getPokemonDetail',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = _RecordingFavoritesPokemonRepository();

      await pumpLocalizedApp(
        tester,
        child: const FavoritesPage(),
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          pokemonRepositoryProvider.overrideWithValue(repo),
          authProvider.overrideWithBuild(
            (ref, notifier) => const AuthState(
              isInitialized: true,
              isAuthenticated: true,
              uid: 'user-1',
              email: 'a@b.com',
              displayName: 'Trainer',
            ),
          ),
          favoritesProvider.overrideWith(_PopulatedFavoritesNotifier.new),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Pikachu'), findsOneWidget);
      expect(repo.getSummariesCalls, 1);
      expect(repo.getDetailCalls, 0);

      // Trigger an unrelated rebuild via profileSettingsProvider (notify toggle).
      await tester.runAsync(() async {
        final element = tester.element(find.byType(FavoritesPage));
        final container = ProviderScope.containerOf(element);
        await container
            .read(profileSettingsProvider.notifier)
            .setNotifyNewPokemon(value: false);
      });
      await tester.pumpAndSettle();

      expect(repo.getSummariesCalls, 1);
      expect(repo.getDetailCalls, 0);
    },
  );
}

class _EmptyFavoritesNotifier extends FavoritesNotifier {
  @override
  Set<int> build() => {};
}

class _PopulatedFavoritesNotifier extends FavoritesNotifier {
  @override
  Set<int> build() => {25};
}

class _RecordingFavoritesPokemonRepository implements PokemonRepository {
  int getSummariesCalls = 0;
  int getDetailCalls = 0;

  @override
  Future<List<PokemonSummary>> getSummariesByIds(
    List<int> ids, {
    PokemonListFilters? filters,
    Set<PokemonType>? weakToTypes,
  }) async {
    getSummariesCalls++;
    return ids
        .map(
          (id) => PokemonSummary(
            id: id,
            slug: 'pikachu',
            name: 'Pikachu',
            types: const [PokemonType.electric],
          ),
        )
        .toList();
  }

  @override
  Future<PokemonDetail> getPokemonDetail(int id) async {
    getDetailCalls++;
    throw StateError('getPokemonDetail should not be called by FavoritesPage');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
