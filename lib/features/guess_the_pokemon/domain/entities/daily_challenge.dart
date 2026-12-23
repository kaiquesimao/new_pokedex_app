import 'package:flutter/foundation.dart';

/// Formats a [DateTime] as a local calendar date key `YYYY-MM-DD`.
String formatLocalDateKey(DateTime date) {
  final local = date.toLocal();
  final y = local.year.toString().padLeft(4, '0');
  final m = local.month.toString().padLeft(2, '0');
  final d = local.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Returns the calendar day immediately preceding [dateKey] (`YYYY-MM-DD`).
String previousDateKey(String dateKey) {
  final parts = dateKey.split('-');
  if (parts.length != 3) {
    throw FormatException('Invalid date key', dateKey);
  }
  final year = int.parse(parts[0]);
  final month = int.parse(parts[1]);
  final day = int.parse(parts[2]);
  final utc = DateTime.utc(year, month, day).subtract(const Duration(days: 1));
  final y = utc.year.toString().padLeft(4, '0');
  final m = utc.month.toString().padLeft(2, '0');
  final d = utc.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

@immutable
class DailyStreakModel {
  const new({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.totalWins = 0,
    this.lastCompletedDate,
  });

  factory fromJson(Map<String, dynamic> json) {
    return DailyStreakModel(
      currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
      bestStreak: (json['bestStreak'] as num?)?.toInt() ?? 0,
      totalWins: (json['totalWins'] as num?)?.toInt() ?? 0,
      lastCompletedDate: json['lastCompletedDate'] as String?,
    );
  }

  final int currentStreak;
  final int bestStreak;
  final int totalWins;
  final String? lastCompletedDate;

  /// Returns a view with `currentStreak` zeroed when the streak is stale for
  /// [dateKey] while preserving `bestStreak` and `totalWins`.
  DailyStreakModel effectiveForDate(String dateKey) {
    final last = lastCompletedDate;
    if (last == null || currentStreak <= 0) {
      return DailyStreakModel(
        bestStreak: bestStreak,
        totalWins: totalWins,
        lastCompletedDate: last,
      );
    }
    final isAlive = last == dateKey || last == previousDateKey(dateKey);
    return isAlive
        ? this
        : DailyStreakModel(
            bestStreak: bestStreak,
            totalWins: totalWins,
            lastCompletedDate: last,
          );
  }

  /// Applies a completed daily result for [dateKey] using the same rules as
  /// the Worker (`submitDailyChallengeAnswer`).
  DailyStreakModel applyResult({
    required String dateKey,
    required bool correct,
  }) {
    if (!correct) {
      return DailyStreakModel(
        bestStreak: bestStreak,
        totalWins: totalWins,
        lastCompletedDate: dateKey,
      );
    }
    final isConsecutive = lastCompletedDate == previousDateKey(dateKey);
    final nextCurrent = isConsecutive ? currentStreak + 1 : 1;
    final nextBest = nextCurrent > bestStreak ? nextCurrent : bestStreak;
    return DailyStreakModel(
      currentStreak: nextCurrent,
      bestStreak: nextBest,
      totalWins: totalWins + 1,
      lastCompletedDate: dateKey,
    );
  }

  Map<String, dynamic> toJson() => {
    'currentStreak': currentStreak,
    'bestStreak': bestStreak,
    'totalWins': totalWins,
    'lastCompletedDate': lastCompletedDate,
  };

  @override
  bool operator ==(Object other) =>
      other is DailyStreakModel &&
      other.currentStreak == currentStreak &&
      other.bestStreak == bestStreak &&
      other.totalWins == totalWins &&
      other.lastCompletedDate == lastCompletedDate;

  @override
  int get hashCode =>
      Object.hash(currentStreak, bestStreak, totalWins, lastCompletedDate);
}

@immutable
class DailyAttemptModel {
  const new({
    required this.selectedOptionId,
    required this.correct,
    required this.correctPokemonId,
    required this.correctPokemonName,
    required this.correctSpriteUrl,
    required this.answeredAt,
  });

  factory fromJson(Map<String, dynamic> json) {
    final selectedOptionId = json['selectedOptionId'];
    final correct = json['correct'];
    final correctPokemonId = json['correctPokemonId'];
    final correctPokemonName = json['correctPokemonName'];
    final correctSpriteUrl = json['correctSpriteUrl'];
    final answeredAt = json['answeredAt'];
    if (selectedOptionId is! int ||
        correct is! bool ||
        correctPokemonId is! int ||
        correctPokemonName is! String ||
        correctSpriteUrl is! String ||
        answeredAt is! String) {
      throw const FormatException('Invalid daily attempt');
    }
    return DailyAttemptModel(
      selectedOptionId: selectedOptionId,
      correct: correct,
      correctPokemonId: correctPokemonId,
      correctPokemonName: correctPokemonName,
      correctSpriteUrl: correctSpriteUrl,
      answeredAt: answeredAt,
    );
  }

  final int selectedOptionId;
  final bool correct;
  final int correctPokemonId;
  final String correctPokemonName;
  final String correctSpriteUrl;
  final String answeredAt;

  Map<String, dynamic> toJson() => {
    'selectedOptionId': selectedOptionId,
    'correct': correct,
    'correctPokemonId': correctPokemonId,
    'correctPokemonName': correctPokemonName,
    'correctSpriteUrl': correctSpriteUrl,
    'answeredAt': answeredAt,
  };

  @override
  bool operator ==(Object other) =>
      other is DailyAttemptModel &&
      other.selectedOptionId == selectedOptionId &&
      other.correct == correct &&
      other.correctPokemonId == correctPokemonId &&
      other.correctPokemonName == correctPokemonName &&
      other.correctSpriteUrl == correctSpriteUrl &&
      other.answeredAt == answeredAt;

  @override
  int get hashCode => Object.hash(
    selectedOptionId,
    correct,
    correctPokemonId,
    correctPokemonName,
    correctSpriteUrl,
    answeredAt,
  );
}

@immutable
class DailyChallengeOptionModel {
  const new({
    required this.id,
    required this.name,
    this.spriteUrl,
  });

  factory fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['label'] ?? json['name'];
    if (id is! int || name is! String) {
      throw const FormatException('Invalid daily challenge option');
    }
    return DailyChallengeOptionModel(
      id: id,
      name: name,
      spriteUrl: json['spriteUrl'] as String?,
    );
  }

  final int id;
  final String name;
  final String? spriteUrl;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (spriteUrl != null) 'spriteUrl': spriteUrl,
  };

  @override
  bool operator ==(Object other) =>
      other is DailyChallengeOptionModel &&
      other.id == id &&
      other.name == name &&
      other.spriteUrl == spriteUrl;

  @override
  int get hashCode => Object.hash(id, name, spriteUrl);
}

@immutable
class DailyChallengePuzzleModel {
  new({
    required this.silhouetteUrl,
    required List<DailyChallengeOptionModel> options,
  }) : options = List.unmodifiable(options);

  factory fromJson(Map<String, dynamic> json) {
    final silhouetteUrl = json['silhouetteUrl'];
    final options = json['options'];
    if (silhouetteUrl is! String || options is! List) {
      throw const FormatException('Invalid daily challenge puzzle');
    }
    return DailyChallengePuzzleModel(
      silhouetteUrl: silhouetteUrl,
      options: options
          .map(
            (item) => DailyChallengeOptionModel.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }

  final String silhouetteUrl;
  final List<DailyChallengeOptionModel> options;

  Map<String, dynamic> toJson() => {
    'silhouetteUrl': silhouetteUrl,
    'options': options.map((o) => o.toJson()).toList(),
  };

  @override
  bool operator ==(Object other) =>
      other is DailyChallengePuzzleModel &&
      other.silhouetteUrl == silhouetteUrl &&
      listEquals(other.options, options);

  @override
  int get hashCode => Object.hash(silhouetteUrl, Object.hashAll(options));
}

@immutable
class DailyChallengeStatusModel {
  const new({
    required this.dateKey,
    required this.puzzle,
    required this.alreadyPlayed,
    required this.streak,
    this.attempt,
  });

  factory fromJson(Map<String, dynamic> json) {
    final dateKey = json['dateKey'];
    final puzzle = json['puzzle'];
    final alreadyPlayed = json['alreadyPlayed'];
    final streak = json['streak'];
    final attempt = json['attempt'];
    if (dateKey is! String ||
        puzzle is! Map<String, dynamic> ||
        alreadyPlayed is! bool ||
        streak is! Map<String, dynamic>) {
      throw const FormatException('Invalid daily challenge status');
    }
    return DailyChallengeStatusModel(
      dateKey: dateKey,
      puzzle: DailyChallengePuzzleModel.fromJson(puzzle),
      alreadyPlayed: alreadyPlayed,
      attempt: attempt is Map<String, dynamic>
          ? DailyAttemptModel.fromJson(attempt)
          : null,
      streak: DailyStreakModel.fromJson(streak),
    );
  }

  final String dateKey;
  final DailyChallengePuzzleModel puzzle;
  final bool alreadyPlayed;
  final DailyAttemptModel? attempt;
  final DailyStreakModel streak;

  Map<String, dynamic> toJson() => {
    'dateKey': dateKey,
    'puzzle': puzzle.toJson(),
    'alreadyPlayed': alreadyPlayed,
    'attempt': attempt?.toJson(),
    'streak': streak.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is DailyChallengeStatusModel &&
      other.dateKey == dateKey &&
      other.puzzle == puzzle &&
      other.alreadyPlayed == alreadyPlayed &&
      other.attempt == attempt &&
      other.streak == streak;

  @override
  int get hashCode =>
      Object.hash(dateKey, puzzle, alreadyPlayed, attempt, streak);
}
