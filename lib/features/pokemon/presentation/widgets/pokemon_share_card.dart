import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/core/utils/pokemon_formatters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/pokemon_primary_type_backdrop.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';
import 'package:pokedex_app/shared/widgets/pokemon_type_chip.dart';

/// Collectible Pokémon card rendered for live preview and PNG export.
class const PokemonShareCard({
  required final PokemonDetail pokemon,
  final double width = 340,
  final Widget? artworkOverride,
  super.key,
}) extends StatelessWidget {
  static const List<String> _canonicalStatOrder = [
    'hp',
    'attack',
    'defense',
    'special-attack',
    'special-defense',
    'speed',
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primaryType = pokemon.types.isNotEmpty ? pokemon.types.first : null;
    final baseColor = primaryType != null
        ? PokemonTypeColors.forType(primaryType)
        : AppColorsLight.primary;
    final gradientStart = Color.lerp(baseColor, Colors.white, 0.14) ?? baseColor;
    final gradientEnd = Color.lerp(baseColor, Colors.black, 0.22) ?? baseColor;
    final numberLabel = PokemonFormatters.displayNumber(pokemon.id);
    final spriteUrl = (pokemon.spriteUrl != null && pokemon.spriteUrl!.isNotEmpty)
        ? pokemon.spriteUrl!
        : PokemonSpriteUrls.officialArtworkForId(pokemon.id);
    final stats = _orderedStats(pokemon.stats, l10n);
    final totalStats = pokemon.stats.fold<int>(
      0,
      (sum, stat) => sum + stat.baseStat,
    );

    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gradientStart, baseColor, gradientEnd],
          stops: const [0.0, 0.52, 1.0],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: baseColor.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26.5),
        child: Stack(
          children: [
            if (primaryType != null)
              Positioned(
                top: -12,
                right: -28,
                child: PokemonPrimaryTypeBackdrop(
                  type: primaryType,
                  size: 210,
                  opacity: 0.22,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          numberLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.catching_pokemon,
                        size: 22,
                        color: Colors.white70,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 136,
                    child: Center(
                      child:
                          artworkOverride ??
                          PokemonSpriteImage(
                            imageUrl: spriteUrl,
                            fallbackImageUrl:
                                PokemonSpriteUrls.officialArtworkForId(
                                  pokemon.id,
                                ),
                            height: 132,
                            maxCachePixels: 512,
                            errorIconColor: Colors.white,
                            errorIconSize: 80,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          pokemon.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColorsLight.textPrimary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        if (pokemon.types.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 6,
                            children: pokemon.types
                                .map((type) => PokemonTypeChip(type: type))
                                .toList(),
                          ),
                        ],
                        if (stats.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          _ShareCardStatsStrip(
                            stats: stats,
                            totalLabel: l10n.pokemonShareStatTotal,
                            totalValue: totalStats,
                            accentColor: baseColor,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.catching_pokemon,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          l10n.pokemonShareBranding,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.95),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_CardStatEntry> _orderedStats(
    List<PokemonStat> rawStats,
    AppLocalizations l10n,
  ) {
    final byName = {for (final stat in rawStats) stat.name: stat.baseStat};
    final ordered = <_CardStatEntry>[];
    for (final key in _canonicalStatOrder) {
      final value = byName[key];
      if (value != null) {
        ordered.add(_CardStatEntry(label: _shortLabel(l10n, key), value: value));
      }
    }
    if (ordered.isEmpty) {
      for (final stat in rawStats.take(6)) {
        ordered.add(
          _CardStatEntry(
            label: _shortLabel(l10n, stat.name),
            value: stat.baseStat,
          ),
        );
      }
    }
    return ordered;
  }

  String _shortLabel(AppLocalizations l10n, String statName) {
    return switch (statName) {
      'hp' => l10n.pokemonShareStatHp,
      'attack' => l10n.pokemonShareStatAtk,
      'defense' => l10n.pokemonShareStatDef,
      'special-attack' => l10n.pokemonShareStatSpAtk,
      'special-defense' => l10n.pokemonShareStatSpDef,
      'speed' => l10n.pokemonShareStatSpeed,
      _ => statName.toUpperCase(),
    };
  }
}

class const _CardStatEntry({
  required final String label,
  required final int value,
});

class const _ShareCardStatsStrip({
  required final List<_CardStatEntry> stats,
  required final String totalLabel,
  required final int totalValue,
  required final Color accentColor,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: AppColorsLight.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final stat in stats)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stat.label,
                    maxLines: 1,
                    style: const TextStyle(
                      color: AppColorsLight.textSecondary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${stat.value}',
                    maxLines: 1,
                    style: const TextStyle(
                      color: AppColorsLight.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          Container(
            width: 1,
            height: 24,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            color: Colors.black.withValues(alpha: 0.12),
          ),
          Expanded(
            flex: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  totalLabel,
                  maxLines: 1,
                  style: TextStyle(
                    color: Color.lerp(accentColor, Colors.black, 0.2) ??
                        accentColor,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$totalValue',
                  maxLines: 1,
                  style: TextStyle(
                    color: Color.lerp(accentColor, Colors.black, 0.25) ??
                        accentColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
