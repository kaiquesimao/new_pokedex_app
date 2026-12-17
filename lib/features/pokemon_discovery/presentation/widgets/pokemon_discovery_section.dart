import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/core/theme/skeleton_shimmer_colors.dart';
import 'package:pokedex_app/core/utils/image_cache_dimensions.dart';
import 'package:pokedex_app/core/utils/pokemon_formatters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/navigation/open_pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_filters_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_list_provider.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/pokemon_of_the_day.dart';
import 'package:pokedex_app/features/pokemon_discovery/domain/random_pokemon_picker.dart';
import 'package:pokedex_app/features/pokemon_discovery/presentation/providers/pokemon_discovery_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';
import 'package:pokedex_app/shared/widgets/pokemon_type_chip.dart';
import 'package:shimmer/shimmer.dart';

/// Compact home discovery section showing today's Pokémon of the Day and a
/// "Surprise me" random Pokémon CTA.
class const PokemonDiscoverySection({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<PokemonDiscoverySection> createState() =>
      _PokemonDiscoverySectionState();
}

class _PokemonDiscoverySectionState
    extends ConsumerState<PokemonDiscoverySection> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _handleResume);
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  void _handleResume() {
    if (!mounted) return;
    ref.read(pokemonOfTheDayPickProvider.notifier).refreshIfDayChanged();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<bool>>(connectivityStatusProvider, (_, next) {
      if (next.value != true) return;
      final current = ref.read(pokemonOfTheDaySummaryProvider);
      if (current.asData?.value == null) {
        ref.invalidate(pokemonOfTheDaySummaryProvider);
      }
    });

    final filters = ref.watch(pokemonFiltersProvider);
    final listState = ref.watch(pokemonListProvider);
    final l10n = AppLocalizations.of(context);

    if (filters.hasSearch) return const SizedBox.shrink();

    if (filters.hasStructuralFilters) {
      final isOnline = ref.read(connectivityServiceProvider).isOnline;
      final selection = resolveRandomPokemonCandidates(
        filters: filters,
        listState: listState,
        isOnline: isOnline,
      );
      if (selection.candidateIds.length <= 1) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: Alignment.centerLeft,
          child: _SurpriseMeButton(
            label: l10n.surpriseMeFilteredButton,
            semanticLabel: l10n.surpriseMeFilteredSemantics,
            onTap: () => _openRandom(context),
          ),
        ),
      );
    }

    if (filters.hasActiveFilters) return const SizedBox.shrink();

    final pick = ref.watch(pokemonOfTheDayPickProvider);
    final summaryAsync = ref.watch(pokemonOfTheDaySummaryProvider);

    if (summaryAsync.isLoading && !summaryAsync.hasValue) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: _PokemonOfTheDaySkeleton(),
      );
    }

    final summary = summaryAsync.asData?.value;
    if (summary == null) {
      final isOnline = ref.read(connectivityServiceProvider).isOnline;
      if (!isOnline && listState.items.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Align(
          alignment: Alignment.centerLeft,
          child: _SurpriseMeButton(
            label: l10n.surpriseMeButton,
            semanticLabel: l10n.surpriseMeSemantics,
            onTap: () => _openRandom(context),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _PokemonOfTheDayCard(
        summary: summary,
        onTapPokemon: () => _openDaily(context, summary, pick),
        onTapSurpriseMe: () => _openRandom(context),
      ),
    );
  }

  void _openDaily(
    BuildContext context,
    PokemonSummary summary,
    DailyPokemonPick pick,
  ) {
    ref
        .read(appAnalyticsProvider)
        .pokemonOfTheDayOpened(
          pokemonId: summary.id,
          dateKey: pick.dateKey,
        );
    openPokemonDetail(
      context,
      PokemonDetailPreview(
        id: summary.id,
        displayName: summary.displayName,
        spriteUrl: summary.spriteUrl,
        types: summary.types,
      ),
    );
  }

  void _openRandom(BuildContext context) {
    final choice = ref.read(randomPokemonPickerProvider.notifier).pickNext();
    if (choice == null) return;

    ref
        .read(appAnalyticsProvider)
        .randomPokemonOpened(
          pokemonId: choice.pokemonId,
          filtered: choice.isFiltered,
        );

    final filters = ref.read(pokemonFiltersProvider);
    final items = ref.read(pokemonListProvider).items;
    PokemonSummary? match;
    for (final item in items) {
      if (item.id == choice.pokemonId) {
        match = item;
        break;
      }
    }

    if (match != null) {
      final spriteUrl = filters.showShiny
          ? (match.shinySpriteUrl ?? match.spriteUrl)
          : match.spriteUrl;
      openPokemonDetail(
        context,
        PokemonDetailPreview(
          id: match.id,
          displayName: match.displayName,
          spriteUrl: spriteUrl,
          types: match.types,
        ),
      );
      return;
    }

    unawaited(context.push('/pokemon/${choice.pokemonId}'));
  }
}

class const _PokemonOfTheDayCard({
  required final PokemonSummary summary,
  required final VoidCallback onTapPokemon,
  required final VoidCallback onTapSurpriseMe,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final primaryType = summary.types.isNotEmpty
        ? summary.types.first
        : PokemonType.normal;
    final typeColor = PokemonTypeColors.forType(primaryType, isDark: isDark);
    final cardFill = Color.alphaBlend(
      typeColor.withValues(alpha: isDark ? 0.34 : 0.22),
      theme.colorScheme.surface,
    );
    final spriteUrl = summary.spriteUrl;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cardFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: typeColor.withValues(alpha: isDark ? 0.4 : 0.28),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface.withValues(
                        alpha: isDark ? 0.55 : 0.78,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 14,
                          color: typeColor,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.pokemonOfTheDayBadge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _SurpriseMeButton(
                  label: l10n.surpriseMeButton,
                  semanticLabel: l10n.surpriseMeSemantics,
                  onTap: onTapSurpriseMe,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              excludeSemantics: true,
              label: l10n.pokemonOfTheDayOpenSemantics(summary.displayName),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTapPokemon,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                PokemonFormatters.displayNumber(summary.id),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.65,
                                  ),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                summary.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (summary.types.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: summary.types
                                      .map((type) => PokemonTypeChip(type: type))
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (spriteUrl != null && spriteUrl.isNotEmpty)
                          PokemonSpriteImage(
                            imageUrl: spriteUrl,
                            width: 72,
                            height: 72,
                            maxCachePixels: PokemonSpriteCachePresets.listRow,
                            errorIconSize: 40,
                            errorIconColor: typeColor,
                          )
                        else
                          Icon(
                            Icons.catching_pokemon,
                            size: 48,
                            color: typeColor,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _SurpriseMeButton({
  required final String label,
  required final String semanticLabel,
  required final VoidCallback onTap,
  final bool compact = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fill = isDark
        ? theme.colorScheme.surfaceContainerHighest
        : AppColorsLight.sortPillDark;
    final foreground = isDark ? theme.colorScheme.onSurface : Colors.white;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: semanticLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Ink(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : 14,
                vertical: compact ? 6 : 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.casino_outlined,
                    size: 16,
                    color: foreground,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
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

class const _PokemonOfTheDaySkeleton() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final base = SkeletonShimmerColors.base(context);
    final highlight = SkeletonShimmerColors.highlight(context);

    return Shimmer.fromColors(
      baseColor: base,
      highlightColor: highlight,
      child: Container(
        height: 116,
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
