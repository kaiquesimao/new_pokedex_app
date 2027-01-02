import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/core/utils/image_cache_dimensions.dart';
import 'package:pokedex_app/core/utils/pokemon_formatters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/evolution_chain.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';
import 'package:pokedex_app/shared/widgets/pokemon_type_icon.dart';

class const EvolutionChainNodeCard({
  required final EvolutionChainNode node,
  required final bool isCurrent,
  super.key,
  final bool isFinalStage = false,
  final VoidCallback? onTap,
}) extends StatelessWidget {
  static const double _cardHeight = 96;
  static const double _spritePanelWidth = 108;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final spriteHeight = isFinalStage ? 80.0 : 72.0;
    final fallbackIconColor = theme.colorScheme.onSurface.withValues(
      alpha: 0.45,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          height: _cardHeight,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isDark
                  ? theme.dividerColor
                  : AppColorsLight.textSecondary.withValues(alpha: 0.25),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: _spritePanelWidth,
                child: Center(
                  child: node.spriteUrl != null
                      ? PokemonSpriteImage(
                          imageUrl: node.spriteUrl!,
                          height: spriteHeight,
                          maxCachePixels: PokemonSpriteCachePresets.evolution,
                          errorIconColor: fallbackIconColor,
                        )
                      : Icon(
                          Icons.catching_pokemon,
                          size: isFinalStage ? 64 : 48,
                          color: fallbackIconColor,
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      node.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (node.speciesId != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        PokemonFormatters.displayNumber(
                          node.pokemonId ?? node.speciesId!,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColorsLight.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    if (node.types.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: node.types
                            .map((type) => _EvolutionTypeBadge(type: type))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _EvolutionTypeBadge({required final PokemonType type})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = PokemonTypeColors.forType(type, isDark: isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: ColorFiltered(
        colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        child: PokemonTypeIcon(assetPath: type.assetPath, size: 14),
      ),
    );
  }
}

class const EvolutionChainConnector({
  super.key,
  final String? label,
  final List<String> labels = const [],
}) extends StatelessWidget {
  String get _effectiveLabel {
    final nonEmpty = labels.where((e) => e.isNotEmpty).toList();
    if (nonEmpty.isNotEmpty) return nonEmpty.join(' / ');
    return label ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final text = _effectiveLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.arrow_downward_rounded,
            color: AppColorsLight.primary,
            size: 28,
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                softWrap: true,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColorsLight.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class const EvolutionChainTree({
  required final EvolutionChainNode root,
  required final int currentSpeciesId,
  super.key,
  final ValueChanged<EvolutionChainNode>? onNodeTap,
  final bool embedded = false,
  final EvolutionTriggerLabels? triggerLabels,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final content = _buildNode(context, root);
    if (embedded) return content;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: content,
    );
  }

  Widget _buildNode(BuildContext context, EvolutionChainNode node) {
    final l10n = AppLocalizations.of(context);
    final children = node.evolvesTo;
    final isFinalStage = children.isEmpty;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        EvolutionChainNodeCard(
          node: node,
          isCurrent: node.speciesId == currentSpeciesId,
          isFinalStage: isFinalStage,
          onTap: node.speciesId == null ? null : () => onNodeTap?.call(node),
        ),
        if (children.length == 1) ...[
          EvolutionChainConnector(
            labels: children.first.displayTriggerLabels(
              l10n,
              labels: triggerLabels,
            ),
          ),
          _buildNode(context, children.first),
        ] else if (children.length > 1) ...[
          const EvolutionChainConnector(),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children.map((child) {
                final childLabel = child.displayTriggerLabel(
                  l10n,
                  labels: triggerLabels,
                );
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    children: [
                      if (childLabel.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 220),
                            child: Text(
                              childLabel,
                              textAlign: TextAlign.center,
                              softWrap: true,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColorsLight.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ),
                      _buildNode(context, child),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}
