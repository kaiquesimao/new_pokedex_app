import 'dart:async' show unawaited;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Optional localized labels shared across Reference Dex chips and pages.
class const ReferenceDexLabels({
  final String movesTitle = 'Moves',
  final String itemsTitle = 'Items',
  final String abilitiesTitle = 'Abilities',
  final String searchMovesHint = 'Search moves...',
  final String searchItemsHint = 'Search items...',
  final String searchAbilitiesHint = 'Search abilities...',
  final String emptySearchMessage = 'No results match your search.',
  final String emptyListMessage = 'No entries found.',
  final String effectTitle = 'Effect',
  final String powerLabel = 'Power',
  final String accuracyLabel = 'Accuracy',
  final String ppLabel = 'PP',
  final String priorityLabel = 'Priority',
  final String physicalLabel = 'Physical',
  final String specialLabel = 'Special',
  final String statusLabel = 'Status',
  final String learnedByTitle = 'Learned by',
  final String heldByTitle = 'Held by',
  final String costLabel = 'Cost',
  final String categoryLabel = 'Category',
  final String freeLabel = 'Free',
  final String noPokemonMessage = 'No Pokémon found.',
  final String showMoreLabel = 'Show more',
  final String showLessLabel = 'Show less',
});

/// Compact horizontal row of pill chips navigating to Moves, Items, and Abilities.
class const ReferenceDexQuickChips({
  super.key,
  final ReferenceDexLabels? labels,
  final VoidCallback? onMovesTap,
  final VoidCallback? onItemsTap,
  final VoidCallback? onAbilitiesTap,
  final EdgeInsetsGeometry padding = const EdgeInsets.symmetric(horizontal: 16),
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final copy = labels ?? const ReferenceDexLabels();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          _QuickChip(
            chipKey: const Key('reference_dex_chip_moves'),
            icon: Icons.flash_on_rounded,
            label: copy.movesTitle,
            onTap: onMovesTap ?? () => unawaited(context.push('/moves')),
          ),
          const SizedBox(width: 8),
          _QuickChip(
            chipKey: const Key('reference_dex_chip_items'),
            icon: Icons.backpack_outlined,
            label: copy.itemsTitle,
            onTap: onItemsTap ?? () => unawaited(context.push('/items')),
          ),
          const SizedBox(width: 8),
          _QuickChip(
            chipKey: const Key('reference_dex_chip_abilities'),
            icon: Icons.bolt_rounded,
            label: copy.abilitiesTitle,
            onTap:
                onAbilitiesTap ?? () => unawaited(context.push('/abilities')),
          ),
        ],
      ),
    );
  }
}

class const _QuickChip({
  required final Key chipKey,
  required final IconData icon,
  required final String label,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: chipKey,
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Ink(
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(
                alpha: isDark ? 0.55 : 0.72,
              ),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: colors.outline.withValues(alpha: isDark ? 0.35 : 0.24),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: colors.primary),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
