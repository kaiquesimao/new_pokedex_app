import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/network/guess_the_pokemon_api_client.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/datasources/guess_the_pokemon_local_datasource.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/datasources/guess_the_pokemon_remote_datasource.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/models/game_api_models.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/repositories/guess_the_pokemon_repository_impl.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/daily_challenge.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/game_catalog_entry.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/repositories/guess_the_pokemon_repository.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/services/daily_challenge_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final sampleCatalog = [
    for (var i = 1; i <= 12; i++)
      GameCatalogEntry(
        speciesId: i,
        name: 'Pokemon $i',
        difficulty: i <= 4
            ? DifficultyBand.easy
            : i <= 8
            ? DifficultyBand.medium
            : DifficultyBand.hard,
        spriteUrl: 'https://example.com/$i.png',
      ),
  ];

  group('local daily challenge streaks', () {
    late SharedPreferences prefs;
    late _TestLocalDataSource local;
    late _StubRemoteDataSource remote;
    late GuessThePokemonRepositoryImpl repo;
    var now = DateTime.utc(2026, 10, 10, 12);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      local = _TestLocalDataSource(prefs, sampleCatalog);
      remote = _StubRemoteDataSource(failAll: true);
      now = DateTime.utc(2026, 10, 10, 12);
      repo = GuessThePokemonRepositoryImpl(
        local: local,
        remote: remote,
        isAuthenticated: () => false,
        clock: () => now,
      );
    });

    test('increments streak on consecutive wins and stays idempotent per day', () async {
      final day1Target = chooseDailyChallenge('2026-10-10', sampleCatalog).target;
      final res1 = await repo.submitDailyAnswer(
        dateKey: '2026-10-10',
        optionId: day1Target.speciesId,
      );
      expect(res1.alreadyPlayed, isTrue);
      expect(res1.attempt?.correct, isTrue);
      expect(res1.streak.currentStreak, 1);
      expect(res1.streak.bestStreak, 1);
      expect(res1.streak.totalWins, 1);

      // Duplicate attempt with a wrong option must keep original attempt & streak
      final wrong1 = chooseDailyChallenge('2026-10-10', sampleCatalog)
          .options
          .firstWhere((o) => o.speciesId != day1Target.speciesId);
      final dup = await repo.submitDailyAnswer(
        dateKey: '2026-10-10',
        optionId: wrong1.speciesId,
      );
      expect(dup.attempt?.correct, isTrue);
      expect(dup.streak.currentStreak, 1);
      expect(dup.streak.totalWins, 1);

      // Consecutive day win
      now = DateTime.utc(2026, 10, 11, 12);
      final day2Target = chooseDailyChallenge('2026-10-11', sampleCatalog).target;
      final res2 = await repo.submitDailyAnswer(
        dateKey: '2026-10-11',
        optionId: day2Target.speciesId,
      );
      expect(res2.streak.currentStreak, 2);
      expect(res2.streak.bestStreak, 2);
      expect(res2.streak.totalWins, 2);
    });

    test('resets currentStreak on missed-day gap while preserving bestStreak', () async {
      await repo.submitDailyAnswer(
        dateKey: '2026-10-10',
        optionId: chooseDailyChallenge('2026-10-10', sampleCatalog).target.speciesId,
      );
      await repo.submitDailyAnswer(
        dateKey: '2026-10-11',
        optionId: chooseDailyChallenge('2026-10-11', sampleCatalog).target.speciesId,
      );

      // Skip 2026-10-12
      final stale = await repo.getDailyChallenge('2026-10-13');
      expect(stale.streak.currentStreak, 0);
      expect(stale.streak.bestStreak, 2);
      expect(stale.streak.totalWins, 2);

      final rebound = await repo.submitDailyAnswer(
        dateKey: '2026-10-13',
        optionId: chooseDailyChallenge('2026-10-13', sampleCatalog).target.speciesId,
      );
      expect(rebound.streak.currentStreak, 1);
      expect(rebound.streak.bestStreak, 2);
      expect(rebound.streak.totalWins, 3);
    });

    test('resets currentStreak to 0 on wrong answer while preserving bestStreak and totalWins', () async {
      await repo.submitDailyAnswer(
        dateKey: '2026-10-10',
        optionId: chooseDailyChallenge('2026-10-10', sampleCatalog).target.speciesId,
      );
      final day2 = chooseDailyChallenge('2026-10-11', sampleCatalog);
      final wrong = day2.options.firstWhere((o) => o.speciesId != day2.target.speciesId);
      final loss = await repo.submitDailyAnswer(
        dateKey: '2026-10-11',
        optionId: wrong.speciesId,
      );
      expect(loss.attempt?.correct, isFalse);
      expect(loss.streak.currentStreak, 0);
      expect(loss.streak.bestStreak, 1);
      expect(loss.streak.totalWins, 1);
    });
  });

  group('remote-first authenticated sync & offline fallback', () {
    test('uses remote status and caches attempt/streak locally', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final local = _TestLocalDataSource(prefs, sampleCatalog, scopeKey: 'user-1');
      final remoteStatus = DailyChallengeStatusModel(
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
        alreadyPlayed: true,
        attempt: const DailyAttemptModel(
          selectedOptionId: 25,
          correct: true,
          correctPokemonId: 25,
          correctPokemonName: 'Pikachu',
          correctSpriteUrl: 'https://example.com/25.png',
          answeredAt: '2026-10-10T12:00:00.000Z',
        ),
        streak: const DailyStreakModel(
          currentStreak: 4,
          bestStreak: 6,
          totalWins: 10,
          lastCompletedDate: '2026-10-10',
        ),
      );
      final remote = _StubRemoteDataSource(cannedStatus: remoteStatus);
      final repo = GuessThePokemonRepositoryImpl(
        local: local,
        remote: remote,
        isAuthenticated: () => true,
      );

      final result = await repo.submitDailyAnswer(
        dateKey: '2026-10-10',
        optionId: 25,
      );
      expect(result, remoteStatus);
      expect(await local.readDailyAttempt('2026-10-10'), remoteStatus.attempt);
      expect(await local.readDailyStreak(), remoteStatus.streak);
    });

    test('falls back to local engine when offline for authenticated user', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final local = _TestLocalDataSource(prefs, sampleCatalog, scopeKey: 'user-1');
      final remote = _StubRemoteDataSource(
        errorToThrow: const GuessThePokemonException(
          GuessThePokemonErrorCode.network,
        ),
      );
      final repo = GuessThePokemonRepositoryImpl(
        local: local,
        remote: remote,
        isAuthenticated: () => true,
      );

      final target = chooseDailyChallenge('2026-10-10', sampleCatalog).target;
      final result = await repo.submitDailyAnswer(
        dateKey: '2026-10-10',
        optionId: target.speciesId,
      );
      expect(result.alreadyPlayed, isTrue);
      expect(result.attempt?.correct, isTrue);
      expect(result.streak.currentStreak, 1);
    });

    test('auto-syncs guest attempt when authenticated user loads unplayed day', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final guestLocal = _TestLocalDataSource(prefs, sampleCatalog);
      await guestLocal.saveDailyAttempt(
        '2026-10-10',
        const DailyAttemptModel(
          selectedOptionId: 25,
          correct: true,
          correctPokemonId: 25,
          correctPokemonName: 'Pikachu',
          correctSpriteUrl: 'https://example.com/25.png',
          answeredAt: '2026-10-10T10:00:00.000Z',
        ),
      );

      final userLocal = _TestLocalDataSource(
        prefs,
        sampleCatalog,
        scopeKey: 'user-1',
      );
      final puzzle = DailyChallengePuzzleModel(
        silhouetteUrl: 'https://example.com/25.png',
        options: const [
          DailyChallengeOptionModel(id: 25, name: 'Pikachu'),
          DailyChallengeOptionModel(id: 1, name: 'Bulbasaur'),
          DailyChallengeOptionModel(id: 4, name: 'Charmander'),
          DailyChallengeOptionModel(id: 7, name: 'Squirtle'),
        ],
      );
      final unplayedRemote = DailyChallengeStatusModel(
        dateKey: '2026-10-10',
        puzzle: puzzle,
        alreadyPlayed: false,
        streak: const DailyStreakModel(),
      );
      final syncedRemote = DailyChallengeStatusModel(
        dateKey: '2026-10-10',
        puzzle: puzzle,
        alreadyPlayed: true,
        attempt: const DailyAttemptModel(
          selectedOptionId: 25,
          correct: true,
          correctPokemonId: 25,
          correctPokemonName: 'Pikachu',
          correctSpriteUrl: 'https://example.com/25.png',
          answeredAt: '2026-10-10T12:00:00.000Z',
        ),
        streak: const DailyStreakModel(
          currentStreak: 1,
          bestStreak: 1,
          totalWins: 1,
          lastCompletedDate: '2026-10-10',
        ),
      );
      final remote = _StubRemoteDataSource(
        getStatus: unplayedRemote,
        submitStatus: syncedRemote,
      );
      final repo = GuessThePokemonRepositoryImpl(
        local: userLocal,
        remote: remote,
        isAuthenticated: () => true,
      );

      final result = await repo.getDailyChallenge('2026-10-10');
      expect(remote.submittedOptionId, 25);
      expect(result.alreadyPlayed, isTrue);
      expect(result.streak.currentStreak, 1);
      expect(await userLocal.readDailyAttempt('2026-10-10'), syncedRemote.attempt);
    });
  });

  group('remote leaderboard scope mapping', () {
    test('maps dailyStreak to daily_streak query param and parses best_streak', () async {
      String? capturedScope;
      final dio = Dio(BaseOptions(baseUrl: 'https://test.local'));
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedScope = options.queryParameters['scope'] as String?;
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                data: {
                  'entries': [
                    {
                      'rank': 1,
                      'score': 5,
                      'best_streak': 9,
                      'player_name': 'Ash',
                      'completed_at': '2026-10-10T12:00:00.000Z',
                      'is_current_user': true,
                    },
                  ],
                  'next_cursor': null,
                },
              ),
            );
          },
        ),
      );

      final remote = GuessThePokemonRemoteDataSource(GuessThePokemonApiClient(dio));
      final page = await remote.getLeaderboard(scope: LeaderboardScope.dailyStreak);
      expect(capturedScope, 'daily_streak');
      expect(page.entries.single.score, 5);
      expect(page.entries.single.bestStreak, 9);
      expect(page.entries.single.isCurrentUser, isTrue);
    });
  });
}

class _TestLocalDataSource extends GuessThePokemonLocalDataSource {
  new(super._prefs, this._catalog, {super.scopeKey});

  final List<GameCatalogEntry> _catalog;

  @override
  Future<List<GameCatalogEntry>> loadCatalog() async => _catalog;
}

class _StubRemoteDataSource extends GuessThePokemonRemoteDataSource {
  new({
    this.cannedStatus,
    this.getStatus,
    this.submitStatus,
    this.errorToThrow,
    this.failAll = false,
  }) : super(GuessThePokemonApiClient(Dio()));

  final DailyChallengeStatusModel? cannedStatus;
  final DailyChallengeStatusModel? getStatus;
  final DailyChallengeStatusModel? submitStatus;
  final GuessThePokemonException? errorToThrow;
  final bool failAll;
  int? submittedOptionId;

  @override
  Future<DailyChallengeStatusModel> getDailyChallenge({
    required String dateKey,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    if (failAll) {
      throw const GuessThePokemonException(GuessThePokemonErrorCode.network);
    }
    return getStatus ?? cannedStatus!;
  }

  @override
  Future<DailyChallengeStatusModel> submitDailyAnswer({
    required String dateKey,
    required int optionId,
  }) async {
    submittedOptionId = optionId;
    if (errorToThrow != null) throw errorToThrow!;
    if (failAll) {
      throw const GuessThePokemonException(GuessThePokemonErrorCode.network);
    }
    return submitStatus ?? cannedStatus!;
  }
}
