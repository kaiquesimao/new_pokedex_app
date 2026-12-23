import 'package:pokedex_app/features/guess_the_pokemon/data/datasources/guess_the_pokemon_local_datasource.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/datasources/guess_the_pokemon_remote_datasource.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/models/game_api_models.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/daily_challenge.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/game_catalog_entry.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/repositories/guess_the_pokemon_repository.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/services/daily_challenge_picker.dart';

class GuessThePokemonRepositoryImpl implements GuessThePokemonRepository {
  new({
    required this._local,
    required this._remote,
    this.isAuthenticated,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final GuessThePokemonLocalDataSource _local;
  final GuessThePokemonRemoteDataSource _remote;
  final bool Function()? isAuthenticated;
  final DateTime Function() _clock;

  bool get _signedIn => isAuthenticated?.call() ?? (_local.scopeKey != 'guest');

  @override
  Future<GameSessionModel> startSession() async {
    final session = await _remote.startSession();
    await _local.saveSession(session);
    return session;
  }

  @override
  Future<AnswerResultModel> submitAnswer(
    AnswerSubmissionModel submission,
  ) => _remote.submitAnswer(submission);

  @override
  Future<LeaderboardPageModel> getLeaderboard({
    LeaderboardScope scope = LeaderboardScope.general,
    String? cursor,
  }) => _remote.getLeaderboard(scope: scope, cursor: cursor);

  @override
  Future<DailyChallengeStatusModel> getDailyChallenge(String dateKey) async {
    try {
      final status = await _remote.getDailyChallenge(dateKey: dateKey);
      if (_signedIn) {
        if (!status.alreadyPlayed) {
          final guestAttempt = await _local.readGuestDailyAttempt(dateKey);
          if (guestAttempt != null) {
            try {
              final synced = await _remote.submitDailyAnswer(
                dateKey: dateKey,
                optionId: guestAttempt.selectedOptionId,
              );
              final syncedAttempt = synced.attempt;
              if (syncedAttempt != null) {
                await _local.saveDailyAttempt(dateKey, syncedAttempt);
              }
              await _local.saveDailyStreak(synced.streak);
              return synced;
            } on Object {
              // Best-effort sync; keep returning remote status if sync fails.
            }
          }
        }
        final remoteAttempt = status.attempt;
        if (remoteAttempt != null) {
          await _local.saveDailyAttempt(dateKey, remoteAttempt);
        }
        await _local.saveDailyStreak(status.streak);
      } else {
        // Guests share the deterministic puzzle from the server when reachable,
        // while keeping attempt & streak purely local.
        final localAttempt = await _local.readDailyAttempt(dateKey);
        final localStreak = (await _local.readDailyStreak()).effectiveForDate(
          dateKey,
        );
        return DailyChallengeStatusModel(
          dateKey: status.dateKey,
          puzzle: status.puzzle,
          alreadyPlayed: localAttempt != null,
          attempt: localAttempt,
          streak: localStreak,
        );
      }
      return status;
    } on Object {
      return _buildLocalDailyStatus(dateKey);
    }
  }

  @override
  Future<DailyChallengeStatusModel> submitDailyAnswer({
    required String dateKey,
    required int optionId,
  }) async {
    if (_signedIn) {
      try {
        final status = await _remote.submitDailyAnswer(
          dateKey: dateKey,
          optionId: optionId,
        );
        final remoteAttempt = status.attempt;
        if (remoteAttempt != null) {
          await _local.saveDailyAttempt(dateKey, remoteAttempt);
        }
        await _local.saveDailyStreak(status.streak);
        return status;
      } on GuessThePokemonException catch (error) {
        // Fall back to local engine only when offline/API unavailable.
        final canFallback =
            error.code == GuessThePokemonErrorCode.network ||
            error.code == GuessThePokemonErrorCode.serviceUnavailable ||
            error.code == GuessThePokemonErrorCode.unavailable;
        if (!canFallback) rethrow;
      }
    }
    return _submitLocalDailyAnswer(dateKey: dateKey, optionId: optionId);
  }

  Future<DailyChallengeStatusModel> _buildLocalDailyStatus(
    String dateKey,
  ) async {
    final catalog = await _local.loadCatalog();
    final selection = chooseDailyChallenge(dateKey, catalog);
    final attempt = await _local.readDailyAttempt(dateKey);
    final streak = (await _local.readDailyStreak()).effectiveForDate(dateKey);
    return DailyChallengeStatusModel(
      dateKey: dateKey,
      puzzle: _toPuzzle(selection),
      alreadyPlayed: attempt != null,
      attempt: attempt,
      streak: streak,
    );
  }

  Future<DailyChallengeStatusModel> _submitLocalDailyAnswer({
    required String dateKey,
    required int optionId,
  }) async {
    final catalog = await _local.loadCatalog();
    final selection = chooseDailyChallenge(dateKey, catalog);
    final existing = await _local.readDailyAttempt(dateKey);
    final storedStreak = await _local.readDailyStreak();

    if (existing != null) {
      return DailyChallengeStatusModel(
        dateKey: dateKey,
        puzzle: _toPuzzle(selection),
        alreadyPlayed: true,
        attempt: existing,
        streak: storedStreak.effectiveForDate(dateKey),
      );
    }

    if (!selection.options.any((option) => option.speciesId == optionId)) {
      throw const GuessThePokemonException(
        GuessThePokemonErrorCode.api,
        'Invalid daily challenge option',
      );
    }

    final isCorrect = optionId == selection.target.speciesId;
    final attempt = DailyAttemptModel(
      selectedOptionId: optionId,
      correct: isCorrect,
      correctPokemonId: selection.target.speciesId,
      correctPokemonName: selection.target.name,
      correctSpriteUrl: selection.target.spriteUrl ?? '',
      answeredAt: _clock().toUtc().toIso8601String(),
    );
    final nextStreak = storedStreak.applyResult(
      dateKey: dateKey,
      correct: isCorrect,
    );
    await _local.saveDailyAttempt(dateKey, attempt);
    await _local.saveDailyStreak(nextStreak);

    return DailyChallengeStatusModel(
      dateKey: dateKey,
      puzzle: _toPuzzle(selection),
      alreadyPlayed: true,
      attempt: attempt,
      streak: nextStreak,
    );
  }

  DailyChallengePuzzleModel _toPuzzle(DailyChallengeSelection selection) {
    return DailyChallengePuzzleModel(
      silhouetteUrl: selection.target.spriteUrl ?? '',
      options: selection.options
          .map(
            (option) => DailyChallengeOptionModel(
              id: option.speciesId,
              name: option.name,
              spriteUrl: option.spriteUrl,
            ),
          )
          .toList(),
    );
  }

  @override
  Future<PublicationStateModel> publishScore(String sessionId) async {
    final state = await _remote.publishScore(sessionId);
    await _local.savePublicationState(state);
    return state;
  }

  @override
  Future<void> abandonSession(String sessionId) =>
      _remote.abandonSession(sessionId);

  @override
  Future<int> getBestScore() => _local.getBestScore();

  @override
  Future<void> saveBestScore(int score) => _local.saveBestScore(score);

  @override
  Future<bool> getPublicProfilePreference() => _readPublicProfilePreference();

  Future<bool> _readPublicProfilePreference() async {
    try {
      final value = await _remote.getGameProfilePreference();
      await _local.savePublicProfilePreference(value: value);
      return value;
    } on Object {
      return _local.getPublicProfilePreference();
    }
  }

  @override
  Future<void> savePublicProfilePreference({required bool value, String? displayName}) async {
    await _remote.updateGameProfile(
      isAnonymous: !value,
      displayName: value ? displayName : null,
    );
    await _local.savePublicProfilePreference(value: value);
  }

  @override
  Future<GameSessionModel?> readCachedSession() => _local.readSession();

  @override
  Future<PublicationStateModel?> readCachedPublicationState() =>
      _local.readPublicationState();

  @override
  Future<void> savePublicationState(PublicationStateModel state) =>
      _local.savePublicationState(state);

  @override
  Future<List<GameCatalogEntry>> loadLocalCatalog() => _local.loadCatalog();
}
