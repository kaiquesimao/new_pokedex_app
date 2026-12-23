import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_session_effects_provider.dart';
import 'package:pokedex_app/features/auth/presentation/providers/register_flow_provider.dart';
import 'package:pokedex_app/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/models/game_api_models.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/daily_challenge.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/game_catalog_entry.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/repositories/guess_the_pokemon_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/firebase_test_overrides.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('clears local favorites and register draft on sign out', () async {
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer.test(
      overrides: [
        firebaseUnavailableOverride,
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(
            isInitialized: true,
            isAuthenticated: true,
            uid: 'user-1',
            email: 'ash@pokemon.com',
            displayName: 'Ash',
          ),
        ),
      ],
    );

    final localFavorites = container.read(localFavoritesRepositoryProvider);
    container
      ..read(authSessionEffectsProvider)
      ..read(registerFlowProvider.notifier).submitEmail('draft@pokemon.com');

    await localFavorites.toggleFavorite(25);
    expect(
      await localFavorites.getFavoriteIds(),
      {25},
    );

    await container.read(authProvider.notifier).signOut();
    await Future<void>.delayed(Duration.zero);

    expect(
      await localFavorites.getFavoriteIds(),
      isEmpty,
    );
    expect(container.read(registerFlowProvider).email, isEmpty);
  });

  test('switching Firebase users scopes game recovery to the new user', () async {
    final prefs = await SharedPreferences.getInstance();
    var uid = 'user-1';
    final container = ProviderContainer.test(
      overrides: [
        firebaseUnavailableOverride,
        sharedPreferencesProvider.overrideWithValue(prefs),
        authProvider.overrideWithBuild(
          (ref, notifier) => AuthState(
            isInitialized: true,
            isAuthenticated: true,
            uid: uid,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.read(authSessionEffectsProvider);

    final firstDataSource = container.read(
      guessThePokemonLocalDataSourceProvider,
    );
    await firstDataSource.savePublicationState(
      const PublicationStateModel(
        state: PublicationState.failed,
        sessionId: 'user-1-session',
      ),
    );
    expect(await firstDataSource.readPublicationState(), isNotNull);

    uid = 'user-2';
    container.invalidate(authProvider);
    await Future<void>.delayed(Duration.zero);

    final secondDataSource = container.read(
      guessThePokemonLocalDataSourceProvider,
    );
    expect(secondDataSource.scopeKey, 'user-2');
    expect(await secondDataSource.readPublicationState(), isNull);
  });

  test(
    'swallows network errors when syncing public profile preference on sign-in',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final uncaught = <Object>[];
      var authenticated = false;
      final fakeRepo = _FailingProfileGuessRepository();

      await runZonedGuarded(
        () async {
          final container = ProviderContainer.test(
            overrides: [
              firebaseUnavailableOverride,
              sharedPreferencesProvider.overrideWithValue(prefs),
              guessThePokemonRepositoryProvider.overrideWithValue(fakeRepo),
              authProvider.overrideWithBuild(
                (ref, notifier) => AuthState(
                  isInitialized: true,
                  isAuthenticated: authenticated,
                  uid: authenticated ? 'user-1' : null,
                  displayName: authenticated ? 'Ash' : null,
                ),
              ),
            ],
          );
          addTearDown(container.dispose);

          container.read(authSessionEffectsProvider);

          authenticated = true;
          container
            ..invalidate(authProvider)
            ..read(authProvider);
          await Future<void>.delayed(Duration.zero);
          await Future<void>.delayed(Duration.zero);
        },
        (error, _) => uncaught.add(error),
      );

      expect(fakeRepo.saveCalls, 1);
      expect(uncaught, isEmpty);
    },
  );
}

class _FailingProfileGuessRepository implements GuessThePokemonRepository {
  int saveCalls = 0;

  @override
  Future<void> savePublicProfilePreference({
    required bool value,
    String? displayName,
  }) async {
    saveCalls++;
    throw const GuessThePokemonException(GuessThePokemonErrorCode.network);
  }

  @override
  Future<void> abandonSession(String sessionId) => Future.value();

  @override
  Future<int> getBestScore() async => 0;

  @override
  Future<LeaderboardPageModel> getLeaderboard({
    LeaderboardScope scope = LeaderboardScope.general,
    String? cursor,
  }) => throw UnimplementedError();

  @override
  Future<DailyChallengeStatusModel> getDailyChallenge(String dateKey) =>
      throw UnimplementedError();

  @override
  Future<DailyChallengeStatusModel> submitDailyAnswer({
    required String dateKey,
    required int optionId,
  }) => throw UnimplementedError();

  @override
  Future<bool> getPublicProfilePreference() async => false;

  @override
  Future<List<GameCatalogEntry>> loadLocalCatalog() async => const [];

  @override
  Future<PublicationStateModel> publishScore(String sessionId) =>
      throw UnimplementedError();

  @override
  Future<PublicationStateModel?> readCachedPublicationState() async => null;

  @override
  Future<GameSessionModel?> readCachedSession() async => null;

  @override
  Future<void> saveBestScore(int score) => Future.value();

  @override
  Future<void> savePublicationState(PublicationStateModel state) =>
      Future.value();

  @override
  Future<GameSessionModel> startSession() => throw UnimplementedError();

  @override
  Future<AnswerResultModel> submitAnswer(AnswerSubmissionModel submission) =>
      throw UnimplementedError();
}
