import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

class const LeaderboardEntryTile({
  required final int rank,
  required final String playerName,
  required final int score,
  required final bool isCurrentUser,
  super.key,
  final bool isStreakScope = false,
  final int? bestStreak,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final name = playerName.trim().isEmpty
        ? l10n.leaderboardAnonymousTrainer
        : playerName;
    final scoreLabel = isStreakScope
        ? l10n.leaderboardStreakDays(score)
        : l10n.gameScore(score);
    // Current user uses brand blue fill → white ink; others sit on dark surface → blue accents.
    final nameColor = isCurrentUser ? colors.onPrimary : colors.onSurface;
    final scoreColor = isCurrentUser ? colors.onPrimary : colors.primary;
    final badgeColor = isCurrentUser
        ? colors.onPrimary.withValues(alpha: 0.85)
        : colors.primary;
    final subtitleColor = isCurrentUser
        ? colors.onPrimary.withValues(alpha: 0.8)
        : colors.onSurfaceVariant;

    return Semantics(
      label: '$rank. $name, $scoreLabel',
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isCurrentUser ? colors.primary : colors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Text(
                '#$rank',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: nameColor,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: isCurrentUser
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: nameColor,
                          ),
                        ),
                      ),
                      if (isCurrentUser) ...[
                        const SizedBox(width: 8),
                        Text(
                          l10n.leaderboardCurrentUser,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: badgeColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (isStreakScope && (bestStreak ?? 0) > 0)
                    Text(
                      l10n.leaderboardBestStreakSubtitle(bestStreak!),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: subtitleColor,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (isStreakScope)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_fire_department_rounded,
                    size: 16,
                    color: isCurrentUser
                        ? colors.onPrimary
                        : const Color(0xFFEF6C00),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    scoreLabel,
                    softWrap: false,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scoreColor,
                    ),
                  ),
                ],
              )
            else
              Text(
                scoreLabel,
                softWrap: false,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scoreColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
