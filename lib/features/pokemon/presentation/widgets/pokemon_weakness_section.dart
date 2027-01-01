import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/locale/pokemon_type_l10n.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/type_effectiveness_utils.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/detail_surface_card.dart';
import 'package:pokedex_app/shared/widgets/pokemon_type_chip.dart';

/// Optional localized copy for [PokemonWeaknessSection].
///
/// Defaults keep the widget self-contained until wired with [AppLocalizations].
class const TypeEffectivenessLabels({
  final String? title,
  final String quadWeak = 'Super weak',
  final String doubleWeak = 'Weak',
  final String halfResist = 'Resistant',
  final String quarterResist = 'Very resistant',
  final String immune = 'Immune',
});

/// Defensive type effectiveness matrix card for the Pokémon detail page.
class const PokemonWeaknessSection({
  required final List<PokemonType> types,
  final TypeEffectivenessLabels? labels,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final matrix = typeEffectivenessFor(types);
    if (matrix.isEmpty || matrix.hasNoModifiers) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final resolvedLabels = labels ?? const TypeEffectivenessLabels();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = Theme.of(context).dividerColor;

    List<PokemonType> sorted(List<PokemonType> list) =>
        list.toList()..sort((a, b) => a.label(l10n).compareTo(b.label(l10n)));

    final buckets = [
      _EffectivenessBucket(
        multiplierLabel: '4×',
        label: resolvedLabels.quadWeak,
        types: sorted(matrix.quadWeak),
        style: _BadgeStyle.quadWeak(isDark: isDark),
      ),
      _EffectivenessBucket(
        multiplierLabel: '2×',
        label: resolvedLabels.doubleWeak,
        types: sorted(matrix.doubleWeak),
        style: _BadgeStyle.doubleWeak(isDark: isDark),
      ),
      _EffectivenessBucket(
        multiplierLabel: '0.5×',
        label: resolvedLabels.halfResist,
        types: sorted(matrix.halfResist),
        style: _BadgeStyle.halfResist(isDark: isDark),
      ),
      _EffectivenessBucket(
        multiplierLabel: '0.25×',
        label: resolvedLabels.quarterResist,
        types: sorted(matrix.quarterResist),
        style: _BadgeStyle.quarterResist(isDark: isDark),
      ),
      _EffectivenessBucket(
        multiplierLabel: '0×',
        label: resolvedLabels.immune,
        types: sorted(matrix.immune),
        style: _BadgeStyle.immune(isDark: isDark),
      ),
    ].where((bucket) => bucket.types.isNotEmpty).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DetailSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              resolvedLabels.title ?? l10n.pokemonDetailWeaknesses,
              style: DetailSurfaceCard.titleStyle(context),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < buckets.length; i++) ...[
              if (i > 0) Divider(height: 24, thickness: 1, color: dividerColor),
              _EffectivenessBucketRow(bucket: buckets[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class const _EffectivenessBucket({
  required final String multiplierLabel,
  required final String label,
  required final List<PokemonType> types,
  required final _BadgeStyle style,
});

class const _BadgeStyle({
  required final Color background,
  required final Color border,
  required final Color foreground,
}) {
  factory quadWeak({required bool isDark}) => isDark
      ? _BadgeStyle(
          background: const Color(0xFF4A1C1C),
          border: const Color(0xFFF97066).withValues(alpha: 0.45),
          foreground: const Color(0xFFFECACA),
        )
      : _BadgeStyle(
          background: const Color(0xFFFDE8E8),
          border: const Color(0xFFD92D20).withValues(alpha: 0.35),
          foreground: const Color(0xFF912018),
        );

  factory doubleWeak({required bool isDark}) => isDark
      ? _BadgeStyle(
          background: const Color(0xFF462712),
          border: const Color(0xFFFDBA74).withValues(alpha: 0.45),
          foreground: const Color(0xFFFED7AA),
        )
      : _BadgeStyle(
          background: const Color(0xFFFEF0E1),
          border: const Color(0xFFD97706).withValues(alpha: 0.35),
          foreground: const Color(0xFF9A3412),
        );

  factory halfResist({required bool isDark}) => isDark
      ? _BadgeStyle(
          background: const Color(0xFF143524),
          border: const Color(0xFF4ADE80).withValues(alpha: 0.4),
          foreground: const Color(0xFFBBF7D0),
        )
      : _BadgeStyle(
          background: const Color(0xFFE6F6EC),
          border: const Color(0xFF15803D).withValues(alpha: 0.35),
          foreground: const Color(0xFF166534),
        );

  factory quarterResist({required bool isDark}) => isDark
      ? _BadgeStyle(
          background: const Color(0xFF113331),
          border: const Color(0xFF2DD4BF).withValues(alpha: 0.4),
          foreground: const Color(0xFF99F6E4),
        )
      : _BadgeStyle(
          background: const Color(0xFFE0F2F1),
          border: const Color(0xFF0F766E).withValues(alpha: 0.35),
          foreground: const Color(0xFF115E59),
        );

  factory immune({required bool isDark}) => isDark
      ? _BadgeStyle(
          background: const Color(0xFF272D36),
          border: const Color(0xFF94A3B8).withValues(alpha: 0.4),
          foreground: const Color(0xFFE2E8F0),
        )
      : _BadgeStyle(
          background: const Color(0xFFEEF2F6),
          border: const Color(0xFF475569).withValues(alpha: 0.35),
          foreground: const Color(0xFF334155),
        );
}

class const _EffectivenessBucketRow({
  required final _EffectivenessBucket bucket,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final labelColor = Theme.of(context).colorScheme.onSurface.withValues(
      alpha: 0.78,
    );

    return Column(
      key: ValueKey('type_effectiveness_bucket_${bucket.multiplierLabel}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          label: '${bucket.label} ${bucket.multiplierLabel}',
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MultiplierBadge(
                  text: bucket.multiplierLabel,
                  style: bucket.style,
                ),
                const SizedBox(width: 8),
                Text(
                  bucket.label,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: labelColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: bucket.types
              .map((type) => PokemonTypeChip(type: type))
              .toList(),
        ),
      ],
    );
  }
}

class const _MultiplierBadge({
  required final String text,
  required final _BadgeStyle style,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 46),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: style.border),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: style.foreground,
          height: 1.2,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
