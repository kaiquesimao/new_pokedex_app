import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/models/game_api_models.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/daily_challenge.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/game_catalog_entry.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/repositories/guess_the_pokemon_repository.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/daily_challenge_dialog.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/leaderboard_page.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/providers/daily_challenge_provider.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/widgets/daily_challenge_card.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

import '../../helpers/firebase_test_overrides.dart';
import '../../helpers/l10n_test_helper.dart';

void main() {
  DailyChallengeStatusModel buildStatus({
    required bool alreadyPlayed,
    bool correct = true,
    int currentStreak = 3,
    int bestStreak = 5,
  }) {
    return DailyChallengeStatusModel(
      dateKey: '2026-10-10',
      puzzle: DailyChallengePuzzleModel(
        silhouetteUrl: 'https://example.com/25.png',
        options: const [
          DailyChallengeOptionModel(id: 25, name: 'Pikachu'),
          DailyChallengeOptionModel(id: 1, name: 'Bulbasaur'),
          DailyChallengeOptionModel(id: 4, name: 'Charmander'),
          DailyChallengeOptionModel(id: 7, name: 'Squirtle'),
        ],
      ),
      alreadyPlayed: alreadyPlayed,
      attempt: alreadyPlayed
          ? DailyAttemptModel(
              selectedOptionId: correct ? 25 : 1,
              correct: correct,
              correctPokemonId: 25,
              correctPokemonName: 'Pikachu',
              correctSpriteUrl: 'https://example.com/25.png',
              answeredAt: '2026-10-10T12:00:00.000Z',
            )
          : null,
      streak: DailyStreakModel(
        currentStreak: currentStreak,
        bestStreak: bestStreak,
        totalWins: 7,
        lastCompletedDate: alreadyPlayed ? '2026-10-10' : '2026-10-09',
      ),
    );
  }

  testWidgets('DailyChallengeCard renders unplayed state and updates completedTodayProvider', (
    tester,
  ) async {
    var opened = false;
    final repo = _FakeDailyRepo(buildStatus(alreadyPlayed: false));
    final container = ProviderContainer(
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
        dailyChallengeClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 10, 14, 30),
        ),
        guessThePokemonRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    await pumpLocalizedApp(
      tester,
      child: UncontrolledProviderScope(
        container: container,
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: DailyChallengeCard(onOpen: () => opened = true),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Desafio diário'), findsOneWidget);
    expect(find.text('3d'), findsOneWidget);
    expect(find.text('Recorde: 5d'), findsOneWidget);
    expect(find.text('Jogar'), findsOneWidget);
    expect(container.read(dailyChallengeCompletedTodayProvider), isFalse);

    await tester.tap(find.text('Jogar'));
    expect(opened, isTrue);
  });

  testWidgets('DailyChallengeCard renders already-played state with reveal and countdown', (
    tester,
  ) async {
    final repo = _FakeDailyRepo(buildStatus(alreadyPlayed: true));
    final container = ProviderContainer(
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
        dailyChallengeClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 10, 20, 15),
        ),
        guessThePokemonRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('pt'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: _CardHost(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('Acertou! · Pikachu'), findsOneWidget);
    expect(find.text('Próximo em 03h 45m'), findsOneWidget);
    expect(container.read(dailyChallengeCompletedTodayProvider), isTrue);
  });

  testWidgets('LeaderboardPage supports dailyStreak scope tab', (tester) async {
    final repo = _FakeDailyRepo(buildStatus(alreadyPlayed: true));
    await pumpLocalizedApp(
      tester,
      child: const LeaderboardPage(),
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(
            isInitialized: true,
            isAuthenticated: true,
          ),
        ),
        guessThePokemonRepositoryProvider.overrideWithValue(repo),
      ],
    );

    expect(find.text('Sequência'), findsOneWidget);
    await tester.tap(find.text('Sequência'));
    await tester.pump();
    await tester.pump();

    expect(repo.lastScope, LeaderboardScope.dailyStreak);
    expect(find.text('5d'), findsOneWidget);
    expect(find.text('Recorde: 9d'), findsOneWidget);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
  });

  testWidgets('DailyChallengeDialog shows spoiler-free share and Pokédex entry shortcut after reveal', (
    tester,
  ) async {
    String? sharedText;
    final repo = _FakeDailyRepo(buildStatus(alreadyPlayed: true));
    final container = ProviderContainer(
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
        dailyChallengeClockProvider.overrideWithValue(
          () => DateTime(2026, 10, 10, 14, 30),
        ),
        guessThePokemonRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('pt'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: DailyChallengeDialog(
            onShareResult: (text) async => sharedText = text,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('daily_challenge_share_button')), findsOneWidget);
    expect(find.text('Ver ficha de Pikachu'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const Key('daily_challenge_share_button')),
    );
    await tester.tap(find.byKey(const Key('daily_challenge_share_button')));
    await tester.pump();

    expect(sharedText, isNotNull);
    expect(sharedText!.toLowerCase(), isNot(contains('pikachu')));
    expect(sharedText, contains('https://pokedata.kaique.site/game'));
  });
}

class const _CardHost() extends StatelessWidget {
  @override
  Widget build(BuildContext context) => DailyChallengeCard(onOpen: () {});
}

class _FakeDailyRepo implements GuessThePokemonRepository {
  new(this.status);

  final DailyChallengeStatusModel status;
  LeaderboardScope? lastScope;

  @override
  Future<DailyChallengeStatusModel> getDailyChallenge(String dateKey) async =>
      status;

  @override
  Future<DailyChallengeStatusModel> submitDailyAnswer({
    required String dateKey,
    required int optionId,
  }) async => status;

  @override
  Future<LeaderboardPageModel> getLeaderboard({
    LeaderboardScope scope = LeaderboardScope.general,
    String? cursor,
  }) async {
    lastScope = scope;
    return LeaderboardPageModel(
      entries: [
        LeaderboardEntryModel(
          rank: 1,
          playerName: 'Misty',
          score: scope == LeaderboardScope.dailyStreak ? 5 : 10,
          bestStreak: scope == LeaderboardScope.dailyStreak ? 9 : null,
          completedAt: DateTime.utc(2026, 10, 10),
        ),
      ],
    );
  }

  @override
  Future<void> abandonSession(String sessionId) async {}

  @override
  Future<int> getBestScore() async => 0;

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
  Future<void> saveBestScore(int score) async {}

  @override
  Future<void> savePublicProfilePreference({
    required bool value,
    String? displayName,
  }) async {}

  @override
  Future<void> savePublicationState(PublicationStateModel state) async {}

  @override
  Future<GameSessionModel> startSession() => throw UnimplementedError();

  @override
  Future<AnswerResultModel> submitAnswer(AnswerSubmissionModel submission) =>
      throw UnimplementedError();
}
