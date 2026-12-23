import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/daily_challenge.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/services/daily_challenge_share_formatter.dart';
import 'package:pokedex_app/l10n/generated/app_localizations_en.dart';
import 'package:pokedex_app/l10n/generated/app_localizations_pt.dart';

DailyChallengeStatusModel _status({required bool correct, int streak = 5}) {
  return DailyChallengeStatusModel(
    dateKey: '2026-12-23',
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
    attempt: DailyAttemptModel(
      selectedOptionId: correct ? 25 : 1,
      correct: correct,
      correctPokemonId: 25,
      correctPokemonName: 'Pikachu',
      correctSpriteUrl: 'https://example.com/25.png',
      answeredAt: '2026-12-23T12:00:00.000Z',
    ),
    streak: DailyStreakModel(
      currentStreak: streak,
      bestStreak: streak,
      totalWins: streak,
      lastCompletedDate: '2026-12-23',
    ),
  );
}

void main() {
  test('formats spoiler-free win share text in PT and EN', () {
    final pt = buildDailyChallengeShareText(
      status: _status(correct: true, streak: 7),
      l10n: AppLocalizationsPt(),
    );
    expect(pt, contains('2026-12-23'));
    expect(pt, contains('7d'));
    expect(pt, contains('https://pokedata.kaique.site/game'));
    expect(pt.toLowerCase(), isNot(contains('pikachu')));

    final en = buildDailyChallengeShareText(
      status: _status(correct: true, streak: 7),
      l10n: AppLocalizationsEn(),
    );
    expect(en, contains('2026-12-23'));
    expect(en, contains('7d'));
    expect(en, contains('https://pokedata.kaique.site/game'));
    expect(en.toLowerCase(), isNot(contains('pikachu')));
  });

  test('formats spoiler-free loss share text in PT and EN', () {
    final pt = buildDailyChallengeShareText(
      status: _status(correct: false, streak: 0),
      l10n: AppLocalizationsPt(),
    );
    expect(pt, contains('2026-12-23'));
    expect(pt, contains('https://pokedata.kaique.site/game'));
    expect(pt.toLowerCase(), isNot(contains('pikachu')));

    final en = buildDailyChallengeShareText(
      status: _status(correct: false, streak: 0),
      l10n: AppLocalizationsEn(),
    );
    expect(en, contains('2026-12-23'));
    expect(en, contains('https://pokedata.kaique.site/game'));
    expect(en.toLowerCase(), isNot(contains('pikachu')));
  });
}
