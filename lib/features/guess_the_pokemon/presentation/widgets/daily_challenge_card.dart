import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/features/guess_the_pokemon/domain/entities/daily_challenge.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/providers/daily_challenge_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';

/// Compact card displayed on the game start view inviting players to today's
/// shared daily challenge or showing the completed result + countdown.
class const DailyChallengeCard({
  required final VoidCallback onOpen,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<DailyChallengeCard> createState() => _DailyChallengeCardState();
}

class _DailyChallengeCardState extends ConsumerState<DailyChallengeCard> {
  Timer? _countdownTimer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateRemaining();
    _countdownTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      _updateRemaining();
      unawaited(ref.read(dailyChallengeProvider.notifier).refreshIfNewDay());
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _updateRemaining() {
    final now = ref.read(dailyChallengeClockProvider)();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    final diff = nextMidnight.difference(now);
    final clamped = diff.isNegative ? Duration.zero : diff;
    if (mounted) {
      setState(() => _remaining = clamped);
    } else {
      _remaining = clamped;
    }
  }

  String _formatCountdown(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    return '${hours}h ${minutes}m';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dailyChallengeProvider);
    final status = state.status;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (status == null && state.phase == DailyChallengePhase.error) {
      return const SizedBox.shrink();
    }

    final streak = state.streak;
    final attempt = status?.attempt;
    final alreadyPlayed = status?.alreadyPlayed ?? false;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: alreadyPlayed
              ? (attempt?.correct == true
                    ? colors.primary.withValues(alpha: 0.45)
                    : colors.error.withValues(alpha: 0.4))
              : colors.primary.withValues(alpha: 0.35),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: status == null ? null : widget.onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              _LeadingBadge(attempt: attempt, alreadyPlayed: alreadyPlayed),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.dailyChallengeTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StreakPill(
                          currentStreak: streak.currentStreak,
                          label: l10n.dailyChallengeStreakShort(
                            streak.currentStreak,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    if (alreadyPlayed && attempt != null)
                      Text(
                        '${attempt.correct ? l10n.dailyChallengeWinBadge : l10n.dailyChallengeLossBadge} · ${attempt.correctPokemonName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: attempt.correct
                              ? colors.primary
                              : colors.error,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    else
                      Text(
                        l10n.dailyChallengeSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      alreadyPlayed
                          ? l10n.dailyChallengeNextIn(
                              _formatCountdown(_remaining),
                            )
                          : l10n.dailyChallengeBestStreak(streak.bestStreak),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (status == null)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                )
              else if (alreadyPlayed)
                Icon(
                  attempt?.correct == true
                      ? Icons.check_circle
                      : Icons.cancel_outlined,
                  color: attempt?.correct == true
                      ? colors.primary
                      : colors.error,
                )
              else
                FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  onPressed: widget.onOpen,
                  child: Text(l10n.whatsNewPlayButton),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _LeadingBadge({
  required final DailyAttemptModel? attempt,
  required final bool alreadyPlayed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final currentAttempt = attempt;
    if (alreadyPlayed &&
        currentAttempt != null &&
        currentAttempt.correctSpriteUrl.isNotEmpty) {
      final spriteUrl = PokemonSpriteUrls.highQualitySpriteUrl(
        currentAttempt.correctSpriteUrl,
        speciesId: currentAttempt.correctPokemonId,
      );
      return Container(
        width: 48,
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: PokemonSpriteImage(
          imageUrl: spriteUrl,
          width: 40,
          height: 40,
          maxCachePixels: 160,
          semanticLabel: currentAttempt.correctPokemonName,
        ),
      );
    }
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.calendar_today_rounded,
        color: colors.onPrimaryContainer,
        size: 22,
      ),
    );
  }
}

class const _StreakPill({
  required final int currentStreak,
  required final String label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final active = currentStreak > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: active
            ? const Color(0xFFFF8F00).withValues(alpha: 0.18)
            : colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 13,
            color: active
                ? const Color(0xFFEF6C00)
                : colors.onSurfaceVariant,
          ),
          const SizedBox(width: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: active
                  ? const Color(0xFFEF6C00)
                  : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
