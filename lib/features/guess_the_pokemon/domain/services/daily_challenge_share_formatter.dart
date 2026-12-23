import 'package:pokedex_app/core/router/app_deep_links.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/daily_challenge.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Builds spoiler-free share text for a completed daily challenge result.
///
/// Never includes the Pokémon name so friends can play without spoilers.
String buildDailyChallengeShareText({
  required DailyChallengeStatusModel status,
  required AppLocalizations l10n,
}) {
  final attempt = status.attempt;
  if (attempt == null) {
    throw StateError('Cannot format share text without a completed attempt.');
  }

  const gameUrl = '${AppDeepLinks.webOrigin}/game';
  final streak = status.streak.currentStreak;
  return attempt.correct
      ? l10n.dailyChallengeShareWin(status.dateKey, streak, gameUrl)
      : l10n.dailyChallengeShareLoss(status.dateKey, gameUrl);
}
