import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_stat_calculator.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_stats_radar_chart.dart';
import 'package:pokedex_app/shared/widgets/detail_surface_card.dart';
import 'package:pokedex_app/shared/widgets/pokemon_stat_bar.dart';

/// Visualization mode inside [PokemonStatsSection].
enum PokemonStatsViewMode { bars, radar }

/// Localized copy bundle for [PokemonStatsSection].
///
/// Defaults to concise English strings so the widget compiles and tests
/// standalone before ARB keys are wired in the host page.
class const PokemonStatsLabels({
  final String title = 'Stats',
  final String totalLabel = 'Total',
  final String viewBars = 'Bars',
  final String viewRadar = 'Radar',
  final String levelBase = 'Base',
  final String level50 = 'Lv. 50',
  final String level100 = 'Lv. 100',
  final String assumptionsCaption =
      'Min: 0 IV, 0 EV · Max: 31 IV, 252 EV · Neutral nature',
  final String hp = 'HP',
  final String attack = 'Attack',
  final String defense = 'Defense',
  final String specialAttack = 'Sp. Atk',
  final String specialDefense = 'Sp. Def',
  final String speed = 'Speed',
}) {
  String statLabel(String apiName) => switch (apiName) {
    'hp' => hp,
    'attack' => attack,
    'defense' => defense,
    'special-attack' => specialAttack,
    'special-defense' => specialDefense,
    'speed' => speed,
    _ => _formatFallback(apiName),
  };

  static String _formatFallback(String value) {
    return value
        .split('-')
        .map((part) {
          if (part.isEmpty) return part;
          return part[0].toUpperCase() + part.substring(1);
        })
        .join(' ');
  }
}

/// Collapsible Pokémon stats section supporting Bars/Radar views and
/// Base / Lv. 50 / Lv. 100 neutral-nature min–max ranges.
class const PokemonStatsSection({
  required final PokemonDetail pokemon,
  super.key,
  final Color? accentColor,
  final PokemonStatsLabels? labels,
  final bool initiallyExpanded = true,
  final bool includeOuterPadding = true,
}) extends StatefulWidget {
  @override
  State<PokemonStatsSection> createState() => _PokemonStatsSectionState();
}

class _PokemonStatsSectionState extends State<PokemonStatsSection> {
  late bool _expanded;
  PokemonStatsViewMode _viewMode = PokemonStatsViewMode.bars;
  PokemonStatLevelMode _levelMode = PokemonStatLevelMode.base;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = widget.labels ?? const PokemonStatsLabels();
    final accent = widget.accentColor ?? theme.colorScheme.primary;
    final total = calculateBst(widget.pokemon.stats);
    final maxValue = statDisplayMaxForLevel(_levelMode);
    final level = _levelMode.level;

    final card = DetailSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            child: InkWell(
              key: const Key('pokemon_stats_header_toggle'),
              onTap: () => setState(() => _expanded = !_expanded),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        labels.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: DetailSurfaceCard.titleStyle(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${labels.totalLabel} ',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$total',
                      style: DetailSurfaceCard.titleStyle(context)?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded) ...[
            const SizedBox(height: 12),
            _SegmentedPillGroup<PokemonStatLevelMode>(
              accentColor: accent,
              selected: _levelMode,
              onChanged: (mode) => setState(() => _levelMode = mode),
              items: [
                _SegmentItem(
                  key: const Key('pokemon_stats_level_base'),
                  value: PokemonStatLevelMode.base,
                  label: labels.levelBase,
                ),
                _SegmentItem(
                  key: const Key('pokemon_stats_level_50'),
                  value: PokemonStatLevelMode.level50,
                  label: labels.level50,
                ),
                _SegmentItem(
                  key: const Key('pokemon_stats_level_100'),
                  value: PokemonStatLevelMode.level100,
                  label: labels.level100,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _SegmentedPillGroup<PokemonStatsViewMode>(
              accentColor: accent,
              selected: _viewMode,
              onChanged: (mode) => setState(() => _viewMode = mode),
              items: [
                _SegmentItem(
                  key: const Key('pokemon_stats_view_bars'),
                  value: PokemonStatsViewMode.bars,
                  label: labels.viewBars,
                  icon: Icons.bar_chart_rounded,
                ),
                _SegmentItem(
                  key: const Key('pokemon_stats_view_radar'),
                  value: PokemonStatsViewMode.radar,
                  label: labels.viewRadar,
                  icon: Icons.hexagon_outlined,
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_viewMode == PokemonStatsViewMode.bars)
              _buildBars(
                labels: labels,
                accentColor: accent,
                maxValue: maxValue,
                level: level,
              )
            else
              _buildRadar(
                labels: labels,
                accentColor: accent,
                maxValue: maxValue,
                level: level,
              ),
            if (level != null) ...[
              const SizedBox(height: 10),
              Row(
                key: const Key('pokemon_stats_assumptions_caption'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 14,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      labels.assumptionsCaption,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.65,
                        ),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );

    if (!widget.includeOuterPadding) {
      return card;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: card,
    );
  }

  Widget _buildBars({
    required PokemonStatsLabels labels,
    required Color accentColor,
    required int maxValue,
    required int? level,
  }) {
    if (level == null) {
      return Column(
        children: [
          for (final stat in widget.pokemon.stats)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: PokemonStatBar(
                label: labels.statLabel(stat.name),
                value: stat.baseStat,
                maxValue: maxValue,
                color: widget.accentColor,
              ),
            ),
        ],
      );
    }

    return Column(
      children: [
        for (final stat in widget.pokemon.stats)
          _PokemonStatRangeBar(
            label: labels.statLabel(stat.name),
            range: calculateStatRange(
              statName: stat.name,
              baseStat: stat.baseStat,
              level: level,
            ),
            maxValue: maxValue,
            color: accentColor,
          ),
      ],
    );
  }

  Widget _buildRadar({
    required PokemonStatsLabels labels,
    required Color accentColor,
    required int maxValue,
    required int? level,
  }) {
    final ordered = orderedCanonicalStats(widget.pokemon.stats);
    final entries = ordered.map((stat) {
      final statLabel = labels.statLabel(stat.name);
      if (level == null) {
        return PokemonRadarStatEntry(
          apiName: stat.name,
          label: statLabel,
          value: stat.baseStat,
          valueText: '${stat.baseStat}',
        );
      }
      final range = calculateStatRange(
        statName: stat.name,
        baseStat: stat.baseStat,
        level: level,
      );
      return PokemonRadarStatEntry(
        apiName: stat.name,
        label: statLabel,
        value: range.max,
        minValue: range.min,
        valueText: range.isSingleValue
            ? '${range.max}'
            : '${range.min}–${range.max}',
      );
    }).toList();

    return Center(
      child: PokemonStatsRadarChart(
        key: const Key('pokemon_stats_radar_chart'),
        entries: entries,
        maxValue: maxValue,
        accentColor: accentColor,
      ),
    );
  }
}

class const _PokemonStatRangeBar({
  required final String label,
  required final CalculatedStatRange range,
  required final int maxValue,
  required final Color color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final safeMax = maxValue <= 0 ? 1 : maxValue;
    final minFraction = (range.min / safeMax).clamp(0.0, 1.0);
    final maxFraction = (range.max / safeMax).clamp(0.0, 1.0);
    final valueText = range.isSingleValue
        ? '${range.max}'
        : '${range.min} – ${range.max}';

    return Semantics(
      label: range.isSingleValue
          ? '$label: ${range.max}'
          : '$label: ${range.min} to ${range.max}',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              SizedBox(
                width: 78,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 74,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    valueText,
                    maxLines: 1,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final trackWidth = constraints.maxWidth;
                    final minWidth = trackWidth * minFraction;
                    final maxWidth = trackWidth * maxFraction;
                    final rangeWidth = (maxWidth - minWidth).clamp(
                      0.0,
                      trackWidth,
                    );
                    final visibleFloorWidth = range.isSingleValue && maxWidth < 4
                        ? 4.0
                        : minWidth;

                    return ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        height: 8,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ColoredBox(
                                color: color.withValues(alpha: 0.16),
                              ),
                            ),
                            if (visibleFloorWidth > 0)
                              Positioned(
                                left: 0,
                                top: 0,
                                bottom: 0,
                                width: visibleFloorWidth.clamp(0.0, trackWidth),
                                child: ColoredBox(
                                  color: range.isSingleValue
                                      ? color
                                      : color.withValues(alpha: 0.38),
                                ),
                              ),
                            if (!range.isSingleValue && rangeWidth > 0)
                              Positioned(
                                left: minWidth,
                                top: 0,
                                bottom: 0,
                                width: rangeWidth.clamp(3.0, trackWidth - minWidth),
                                child: ColoredBox(color: color),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _SegmentItem<T>({
  required final Key key,
  required final T value,
  required final String label,
  final IconData? icon,
});

class const _SegmentedPillGroup<T>({
  required final List<_SegmentItem<T>> items,
  required final T selected,
  required final ValueChanged<T> onChanged,
  required final Color accentColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final containerColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.black.withValues(alpha: 0.05);
    final activeTextColor =
        ThemeData.estimateBrightnessForColor(accentColor) == Brightness.dark
        ? Colors.white
        : Colors.black87;
    final inactiveTextColor = theme.colorScheme.onSurface.withValues(
      alpha: 0.78,
    );

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: item.value == selected,
                child: InkWell(
                  key: item.key,
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onChanged(item.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: item.value == selected
                          ? accentColor
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (item.icon != null) ...[
                          Icon(
                            item.icon,
                            size: 15,
                            color: item.value == selected
                                ? activeTextColor
                                : inactiveTextColor,
                          ),
                          const SizedBox(width: 5),
                        ],
                        Flexible(
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: item.value == selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: item.value == selected
                                  ? activeTextColor
                                  : inactiveTextColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
