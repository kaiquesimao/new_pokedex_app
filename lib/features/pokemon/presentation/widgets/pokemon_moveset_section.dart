import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_moves_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/detail_surface_card.dart';
import 'package:pokedex_app/shared/widgets/localized_reference_text.dart';
import 'package:pokedex_app/shared/widgets/pokemon_type_chip.dart';

/// Optional localized strings for [PokemonMovesetSection].
class const PokemonMovesetLabels({
  final String title = 'Moveset',
  final String allFilter = 'All',
  final String levelFilter = 'Level',
  final String machineFilter = 'TM/HM',
  final String eggFilter = 'Egg',
  final String tutorFilter = 'Tutor',
  final String zMoveFilter = 'Z-Move',
  final String gMaxFilter = 'G-Max',
  final String otherFilter = 'Other',
  final String levelBadgePrefix = 'Lv.',
  final String machineBadge = 'TM',
  final String eggBadge = 'Egg',
  final String tutorBadge = 'Tutor',
  final String zMoveBadge = 'Z-Move',
  final String gMaxBadge = 'G-Max',
  final String otherBadge = 'Other',
  final String powerLabel = 'Pow',
  final String accuracyLabel = 'Acc',
  final String ppLabel = 'PP',
  final String physicalLabel = 'Physical',
  final String specialLabel = 'Special',
  final String statusLabel = 'Status',
  final String showAllTemplate = 'Show all {count} moves',
  final String showLessLabel = 'Show fewer',
  final String searchHint = 'Search move...',
  final String emptySearchMessage = 'No moves match your search.',
  final String sortByLevelLabel = 'Level · A–Z',
  final String sortAlphaLabel = 'A–Z',
}) {
  String filterLabel(MoveLearnMethod? method) {
    return switch (method) {
      null => allFilter,
      MoveLearnMethod.levelUp => levelFilter,
      MoveLearnMethod.machine => machineFilter,
      MoveLearnMethod.egg => eggFilter,
      MoveLearnMethod.tutor => tutorFilter,
      MoveLearnMethod.zMove => zMoveFilter,
      MoveLearnMethod.gMax => gMaxFilter,
      MoveLearnMethod.other => otherFilter,
    };
  }

  String badgeText(PokemonMoveEntry entry) {
    return switch (entry.learnMethod) {
      MoveLearnMethod.levelUp =>
        entry.levelLearnedAt > 0
            ? '$levelBadgePrefix ${entry.levelLearnedAt}'
            : '$levelBadgePrefix —',
      MoveLearnMethod.machine => machineBadge,
      MoveLearnMethod.egg => eggBadge,
      MoveLearnMethod.tutor => tutorBadge,
      MoveLearnMethod.zMove => zMoveBadge,
      MoveLearnMethod.gMax => gMaxBadge,
      MoveLearnMethod.other => otherBadge,
    };
  }

  String damageClassLabel(MoveDamageClass damageClass) {
    return switch (damageClass) {
      MoveDamageClass.physical => physicalLabel,
      MoveDamageClass.special => specialLabel,
      MoveDamageClass.status => statusLabel,
    };
  }

  String showAll(int count) => showAllTemplate.replaceAll('{count}', '$count');
}

/// Collapsible moveset card with learn-method filters and lazy move details.
class const PokemonMovesetSection({
  required final List<PokemonMoveEntry> moves,
  final PokemonMovesetLabels? labels,
  final Color? accentColor,
  final ValueChanged<String>? onMoveTap,
  final bool initiallyExpanded = false,
  final int initialVisibleCount = 25,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<PokemonMovesetSection> createState() =>
      _PokemonMovesetSectionState();
}

class _PokemonMovesetSectionState extends ConsumerState<PokemonMovesetSection> {
  late bool _expanded;
  late final TextEditingController _searchController;
  MoveLearnMethod? _selectedMethod;
  bool _showAll = false;
  String _searchQuery = '';
  bool _sortAlphabetically = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  @override
  Widget build(BuildContext context) {
    if (widget.moves.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final labels = widget.labels ?? const PokemonMovesetLabels();
    final accent = widget.accentColor ?? theme.colorScheme.primary;
    final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
    final cache = ref.read(moveDetailMemoryCacheProvider);

    String resolveMoveName(PokemonMoveEntry move) {
      final cached = cache.get((slug: move.slug, targetLang: targetLang));
      if (cached != null && cached.name.isNotEmpty) {
        return cached.name;
      }
      return move.displayName;
    }

    final counts = <MoveLearnMethod, int>{};
    for (final move in widget.moves) {
      counts[move.learnMethod] = (counts[move.learnMethod] ?? 0) + 1;
    }

    final availableMethods = MoveLearnMethod.values
        .where((method) => (counts[method] ?? 0) > 0)
        .toList();

    final effectiveMethod =
        _selectedMethod != null && (counts[_selectedMethod] ?? 0) > 0
        ? _selectedMethod
        : null;

    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final hasSearch = normalizedQuery.isNotEmpty;

    final filteredMoves = widget.moves.where((move) {
      if (effectiveMethod != null && move.learnMethod != effectiveMethod) {
        return false;
      }
      if (!hasSearch) return true;
      if (move.slug.toLowerCase().contains(normalizedQuery)) return true;
      if (move.displayName.toLowerCase().contains(normalizedQuery)) return true;
      final cachedName = cache
          .get((slug: move.slug, targetLang: targetLang))
          ?.name;
      if (cachedName != null &&
          cachedName.toLowerCase().contains(normalizedQuery)) {
        return true;
      }
      return false;
    }).toList()
      ..sort((a, b) {
        final nameA = resolveMoveName(a).toLowerCase();
        final nameB = resolveMoveName(b).toLowerCase();
        if (_sortAlphabetically) {
          final byName = nameA.compareTo(nameB);
          if (byName != 0) return byName;
          final byMethod = a.learnMethod.index.compareTo(b.learnMethod.index);
          if (byMethod != 0) return byMethod;
          return a.levelLearnedAt.compareTo(b.levelLearnedAt);
        }
        final byMethod = a.learnMethod.index.compareTo(b.learnMethod.index);
        if (byMethod != 0) return byMethod;
        if (a.learnMethod == MoveLearnMethod.levelUp) {
          final byLevel = a.levelLearnedAt.compareTo(b.levelLearnedAt);
          if (byLevel != 0) return byLevel;
        }
        return nameA.compareTo(nameB);
      });

    final visibleLimit = (_showAll || hasSearch)
        ? filteredMoves.length
        : widget.initialVisibleCount;
    final visibleMoves = filteredMoves.length > visibleLimit
        ? filteredMoves.take(visibleLimit).toList()
        : filteredMoves;
    final hasOverflow =
        !hasSearch && filteredMoves.length > widget.initialVisibleCount;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DetailSurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              button: true,
              expanded: _expanded,
              label: '${labels.title}, ${widget.moves.length}',
              child: InkWell(
                key: const Key('moveset_section_header'),
                borderRadius: BorderRadius.vertical(
                  top: const Radius.circular(16),
                  bottom: _expanded ? Radius.zero : const Radius.circular(16),
                ),
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          labels.title,
                          style: DetailSurfaceCard.titleStyle(context),
                        ),
                      ),
                      Container(
                        key: const Key('moveset_total_count'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${widget.moves.length}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          Icons.expand_more,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_expanded) ...[
              Divider(
                height: 1,
                color: theme.dividerColor.withValues(alpha: 0.5),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('moveset_search_field'),
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        textInputAction: TextInputAction.search,
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: labels.searchHint,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            size: 20,
                          ),
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 38,
                            minHeight: 38,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  key: const Key('moveset_search_clear'),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  onPressed: _clearSearch,
                                )
                              : null,
                          suffixIconConstraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: theme.dividerColor.withValues(alpha: 0.7),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: theme.dividerColor.withValues(alpha: 0.7),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: accent, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _SortToggleButton(
                      key: const Key('moveset_sort_toggle'),
                      label: _sortAlphabetically
                          ? labels.sortAlphaLabel
                          : labels.sortByLevelLabel,
                      selected: _sortAlphabetically,
                      accentColor: accent,
                      onTap: () => setState(
                        () => _sortAlphabetically = !_sortAlphabetically,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _MethodFilterChip(
                        chipKey: const Key('moveset_filter_all'),
                        label: '${labels.filterLabel(null)} (${widget.moves.length})',
                        selected: effectiveMethod == null,
                        accentColor: accent,
                        onTap: () => setState(() {
                          _selectedMethod = null;
                          _showAll = false;
                        }),
                      ),
                      for (final method in availableMethods) ...[
                        const SizedBox(width: 8),
                        _MethodFilterChip(
                          chipKey: Key('moveset_filter_${method.name}'),
                          label:
                              '${labels.filterLabel(method)} (${counts[method]})',
                          selected: effectiveMethod == method,
                          accentColor: accent,
                          onTap: () => setState(() {
                            _selectedMethod = method;
                            _showAll = false;
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (visibleMoves.isEmpty)
                Padding(
                  key: const Key('moveset_empty_search'),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                  child: Center(
                    child: Text(
                      labels.emptySearchMessage,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.65,
                        ),
                      ),
                    ),
                  ),
                )
              else
                for (var i = 0; i < visibleMoves.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: theme.dividerColor.withValues(alpha: 0.4),
                    ),
                  _MoveRow(
                    entry: visibleMoves[i],
                    targetLang: targetLang,
                    labels: labels,
                    accentColor: accent,
                    onTap: widget.onMoveTap == null
                        ? null
                        : () => widget.onMoveTap!(visibleMoves[i].slug),
                  ),
                ],
              if (hasOverflow)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                  child: Center(
                    child: TextButton(
                      key: const Key('moveset_toggle_show_all'),
                      onPressed: () => setState(() => _showAll = !_showAll),
                      style: TextButton.styleFrom(foregroundColor: accent),
                      child: Text(
                        _showAll
                            ? labels.showLessLabel
                            : labels.showAll(filteredMoves.length),
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 6),
            ],
          ],
        ),
      ),
    );
  }
}

class const _SortToggleButton({
  required final String label,
  required final bool selected,
  required final Color accentColor,
  required final VoidCallback onTap,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = selected
        ? accentColor
        : theme.colorScheme.onSurface.withValues(alpha: 0.78);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: selected
                ? accentColor.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? accentColor.withValues(alpha: 0.55)
                  : theme.dividerColor.withValues(alpha: 0.7),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.sort_rounded, size: 16, color: foreground),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: foreground,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _MethodFilterChip({
  required final Key chipKey,
  required final String label,
  required final bool selected,
  required final Color accentColor,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ChoiceChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: accentColor.withValues(alpha: 0.18),
      checkmarkColor: accentColor,
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: selected
            ? accentColor
            : theme.colorScheme.onSurface.withValues(alpha: 0.78),
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      side: BorderSide(
        color: selected
            ? accentColor.withValues(alpha: 0.55)
            : theme.dividerColor.withValues(alpha: 0.6),
      ),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

class const _MoveRow({
  required final PokemonMoveEntry entry,
  required final String targetLang,
  required final PokemonMovesetLabels labels,
  required final Color accentColor,
  final VoidCallback? onTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final summaryAsync = ref.watch(
      moveDetailSummaryProvider((slug: entry.slug, targetLang: targetLang)),
    );
    final cachedSummary = ref
        .read(moveDetailMemoryCacheProvider)
        .get((slug: entry.slug, targetLang: targetLang));
    final summary = summaryAsync.asData?.value ?? cachedSummary;
    final showLoadingShimmer =
        targetLang != 'en' &&
        summaryAsync.isLoading &&
        (summary == null || summary.name.isEmpty);
    final translatingLabel = showLoadingShimmer
        ? Localizations.of<AppLocalizations>(
            context,
            AppLocalizations,
          )?.flavorTextTranslating
        : null;
    final displayName = summary != null && summary.name.isNotEmpty
        ? summary.name
        : entry.displayName;
    final damageClass = summary?.damageClass;

    final rowContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: showLoadingShimmer
                    ? LocalizedTextShimmerBar(
                        width: 110,
                        height: 15,
                        semanticsLabel: translatingLabel,
                      )
                    : Text(
                        displayName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
              const SizedBox(width: 8),
              _LearnBadge(
                text: labels.badgeText(entry),
                accentColor: accentColor,
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          if (showLoadingShimmer)
            const Row(
              children: [
                LocalizedTextShimmerBar(width: 48, height: 18, borderRadius: 9),
                SizedBox(width: 8),
                LocalizedTextShimmerBar(width: 56, height: 14),
                SizedBox(width: 8),
                LocalizedTextShimmerBar(width: 40, height: 12),
              ],
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (summary?.type != null)
                  SizedBox(
                    height: 24,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: PokemonTypeChip(type: summary!.type!),
                    ),
                  ),
                if (damageClass != null)
                  _DamageClassBadge(
                    damageClass: damageClass,
                    label: labels.damageClassLabel(damageClass),
                  ),
                _MoveStatPill(
                  label: labels.powerLabel,
                  value: summary?.power,
                ),
                _MoveStatPill(
                  label: labels.accuracyLabel,
                  value: summary?.accuracy,
                ),
                _MoveStatPill(
                  label: labels.ppLabel,
                  value: summary?.pp,
                ),
              ],
            ),
        ],
      ),
    );

    if (onTap == null) {
      return rowContent;
    }

    return InkWell(
      key: Key('moveset_row_${entry.slug}_${entry.learnMethod.name}'),
      onTap: onTap,
      child: rowContent,
    );
  }
}

class const _LearnBadge({
  required final String text,
  required final Color accentColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          color: accentColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class const _DamageClassBadge({
  required final MoveDamageClass damageClass,
  required final String label,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final (IconData icon, Color color) = switch (damageClass) {
      MoveDamageClass.physical => (
        Icons.bolt_rounded,
        isDark ? const Color(0xFFFF8A65) : const Color(0xFFD84315),
      ),
      MoveDamageClass.special => (
        Icons.auto_awesome_rounded,
        isDark ? const Color(0xFF64B5F6) : const Color(0xFF1565C0),
      ),
      MoveDamageClass.status => (
        Icons.shield_outlined,
        isDark ? const Color(0xFFB0BEC5) : const Color(0xFF546E7A),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class const _MoveStatPill({
  required final String label,
  required final int? value,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final displayValue = value == null ? '—' : '$value';
    return Text(
      '$label $displayValue',
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
