import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/repositories/guess_the_pokemon_repository.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/services/daily_challenge_share_formatter.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/leaderboard_page.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/providers/daily_challenge_provider.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/widgets/game_option_button.dart';
import 'package:pokedex_app/features/notifications/presentation/widgets/daily_notification_opt_in_dialog.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';
import 'package:pokedex_app/shared/widgets/responsive_content_frame.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';
import 'package:share_plus/share_plus.dart';

/// Full-screen route for playing or reviewing today's daily challenge.
class const DailyChallengeDialog({
  super.key,
  final Future<void> Function(String text)? onShareResult,
}) extends ConsumerWidget {
  static Future<void> open(BuildContext context) {
    return Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const DailyChallengeDialog(),
      ),
    );
  }

  Future<void> _shareResult(
    BuildContext context,
    AppLocalizations l10n,
    String text,
  ) async {
    final shareFn = onShareResult;
    if (shareFn != null) {
      await shareFn(text);
      return;
    }

    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final result = await SharePlus.instance.share(ShareParams(text: text));
      if (result.status != ShareResultStatus.unavailable) return;
    } on Object {
      // Fall back to clipboard when Web Share or native share sheet fails.
    }

    await Clipboard.setData(ClipboardData(text: text));
    messenger?.showSnackBar(
      SnackBar(content: Text(l10n.dailyChallengeShareCopied)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<DailyChallengeState>(dailyChallengeProvider, (previous, next) {
      final justCompleted =
          previous != null &&
          previous.status != null &&
          !previous.alreadyPlayed &&
          next.alreadyPlayed;
      if (justCompleted) {
        scheduleDailyNotificationOptIn(context, ref);
      }
    });

    final state = ref.watch(dailyChallengeProvider);
    final isAuthenticated = ref.watch(authProvider).isAuthenticated;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final status = state.status;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dailyChallengeTitle)),
      body: SafePageBody.belowAppBar(
        child: ResponsiveContentFrame(
          expandHeight: true,
          child: switch (status) {
            null when state.phase == DailyChallengePhase.error => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.dailyChallengeLoadError,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => unawaited(
                        ref
                            .read(dailyChallengeProvider.notifier)
                            .load(force: true),
                      ),
                      icon: const Icon(Icons.refresh),
                      label: Text(l10n.gameRetryButton),
                    ),
                  ],
                ),
              ),
            ),
            null => const Center(child: CircularProgressIndicator.adaptive()),
            _ => _buildContent(
              context,
              ref,
              state,
              isAuthenticated: isAuthenticated,
              isDark: isDark,
              colors: colors,
              theme: theme,
              l10n: l10n,
            ),
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    DailyChallengeState state, {
    required bool isAuthenticated,
    required bool isDark,
    required ColorScheme colors,
    required ThemeData theme,
    required AppLocalizations l10n,
  }) {
    final status = state.status!;
    final attempt = status.attempt;
    final showReveal = status.alreadyPlayed && attempt != null;
    final isSubmitting = state.phase == DailyChallengePhase.submitting;
    final rawSpriteUrl = showReveal
        ? attempt.correctSpriteUrl
        : status.puzzle.silhouetteUrl;
    final speciesId = showReveal
        ? attempt.correctPokemonId
        : PokemonSpriteUrls.idFromSpriteUrl(rawSpriteUrl);
    final spriteUrl = PokemonSpriteUrls.highQualitySpriteUrl(
      rawSpriteUrl,
      speciesId: speciesId,
    );
    final silhouetteColor = isDark
        ? const Color(0xFFF2F2F2)
        : const Color(0xFF1B1B1B);
    final streak = status.streak;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _StatChip(
                icon: Icons.local_fire_department_rounded,
                label: l10n.dailyChallengeCurrentStreakResult(
                  streak.currentStreak,
                ),
                highlighted: streak.currentStreak > 0,
              ),
              const SizedBox(width: 8),
              _StatChip(
                icon: Icons.emoji_events_rounded,
                label: l10n.dailyChallengeBestStreak(streak.bestStreak),
                highlighted: false,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Card(
              color: isDark
                  ? colors.surfaceContainerHigh
                  : colors.surfaceContainerLowest,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: showReveal
                    ? PokemonSpriteImage(
                        imageUrl: spriteUrl,
                        width: 180,
                        height: 180,
                        maxCachePixels: 768,
                        semanticLabel: attempt.correctPokemonName,
                      )
                    : ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          silhouetteColor,
                          BlendMode.srcIn,
                        ),
                        child: PokemonSpriteImage(
                          imageUrl: spriteUrl,
                          width: 180,
                          height: 180,
                          maxCachePixels: 768,
                          semanticLabel: l10n.dailyChallengeTitle,
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (state.error != null) ...[
            Text(
              l10n.dailyChallengeSubmitError,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.error),
            ),
            const SizedBox(height: 12),
          ],
          if (showReveal) ...[
            Text(
              attempt.correct
                  ? l10n.gameAnswerCorrect
                  : l10n.gameAnswerWrong,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: attempt.correct ? colors.primary : colors.error,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.gameCorrectWas(attempt.correctPokemonName),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.dailyChallengeTotalWins(streak.totalWins),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ] else
            Text(
              l10n.gameRoundPrompt,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final optionWidth = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: status.puzzle.options.map((option) {
                  final isSelected = showReveal
                      ? attempt.selectedOptionId == option.id
                      : state.selectedOptionId == option.id;
                  final isCorrect = showReveal
                      ? option.id == attempt.correctPokemonId
                      : null;
                  return SizedBox(
                    width: optionWidth,
                    child: GameOptionButton(
                      name: option.name,
                      selected: isSelected,
                      correct: isCorrect,
                      onPressed: showReveal || isSubmitting
                          ? null
                          : () => unawaited(
                              ref
                                  .read(dailyChallengeProvider.notifier)
                                  .submitAnswer(option.id),
                            ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          if (!isAuthenticated) ...[
            const SizedBox(height: 16),
            Text(
              l10n.dailyChallengeSignInHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
          if (showReveal) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('daily_challenge_share_button'),
              onPressed: () {
                final text = buildDailyChallengeShareText(
                  status: status,
                  l10n: l10n,
                );
                unawaited(_shareResult(context, l10n, text));
              },
              icon: const Icon(Icons.share_rounded),
              label: Text(l10n.dailyChallengeShareButton),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('daily_challenge_view_entry_button'),
              onPressed: () {
                final pokemonId = attempt.correctPokemonId;
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.go('/pokemon/$pokemonId');
              },
              icon: const Icon(Icons.catching_pokemon),
              label: Text(
                l10n.dailyChallengeViewEntryButton(attempt.correctPokemonName),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).pushReplacement<void, void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const LeaderboardPage(
                      initialScope: LeaderboardScope.dailyStreak,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.local_fire_department_rounded),
              label: Text(l10n.dailyChallengeViewLeaderboardButton),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.dailyChallengeDoneButton),
            ),
          ],
        ],
      ),
    );
  }
}

class const _StatChip({
  required final IconData icon,
  required final String label,
  required final bool highlighted,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = highlighted
        ? const Color(0xFFEF6C00)
        : colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted
            ? const Color(0xFFFF8F00).withValues(alpha: 0.16)
            : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: accent),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
