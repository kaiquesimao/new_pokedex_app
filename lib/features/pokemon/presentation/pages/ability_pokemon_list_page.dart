import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/core/utils/image_cache_dimensions.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/ability_detail.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/navigation/open_pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/ability_detail_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_floating_header.dart';
import 'package:pokedex_app/shared/widgets/detail_surface_card.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_row_card.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_row_skeleton.dart';
import 'package:pokedex_app/shared/widgets/pokemon_list_skeleton.dart';

/// Optional localized copy overrides for [AbilityPokemonListPage].
class const AbilityPokemonListLabels({
  final String effectTitle = 'Effect',
  final String hiddenBadge = 'Hidden',
  final String pokemonCountTemplate = '{count} Pokémon',
  final String loadMore = 'Load more',
  final String emptyMessage = 'No Pokémon found for this ability.',
  final String showMore = 'Show more',
  final String showLess = 'Show less',
}) {
  String formatPokemonCount(int count) =>
      pokemonCountTemplate.replaceAll('{count}', '$count');
}

/// Lists all Pokémon that can have the given ability, along with its effect.
class const AbilityPokemonListPage({
  required final String abilitySlug,
  super.key,
  final AbilityPokemonListLabels? labels,
  final void Function(BuildContext context, PokemonDetailPreview preview)?
  onPokemonTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = labels ?? const AbilityPokemonListLabels();
    final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
    final detailAsync = ref.watch(abilityDetailProvider(abilitySlug));
    final formattedFallback = AbilityDetail.formatSlug(abilitySlug);
    final loadedName = detailAsync.asData?.value.displayName;
    final String title;
    if (loadedName != null && loadedName.isNotEmpty) {
      title = loadedName;
    } else if (detailAsync.isLoading && targetLang != 'en') {
      final cached = ref
          .read(machineTranslationBackendProvider)
          .getCachedSync(
            text: formattedFallback,
            fromLang: 'en',
            toLang: targetLang,
          );
      title = (cached != null && cached.trim().isNotEmpty)
          ? cached.trim()
          : AppLocalizations.of(context).referenceDexAbilitiesTitle;
    } else {
      title = formattedFallback;
    }

    return AppFloatingHeaderScaffold(
      title: title,
      body: detailAsync.when(
        loading: () => const PokemonListSkeleton(),
        error: (error, _) {
          final l10n = AppLocalizations.of(context);
          return OfflineEmptyState(
            message: friendlyErrorMessage(l10n, error),
            isConnectivityFailure: isConnectivityFailure(error),
            onRetry: () => ref.invalidate(abilityDetailProvider(abilitySlug)),
          );
        },
        data: (detail) => _AbilityDetailBody(
          abilitySlug: abilitySlug,
          detail: detail,
          labels: copy,
          onPokemonTap: onPokemonTap,
        ),
      ),
    );
  }
}

class const _AbilityDetailBody({
  required final String abilitySlug,
  required final AbilityDetail detail,
  required final AbilityPokemonListLabels labels,
  final void Function(BuildContext context, PokemonDetailPreview preview)?
  onPokemonTap,
}) extends ConsumerWidget {
  static const double _scrollLoadThreshold = 200;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summariesState = ref.watch(
      abilityPokemonSummariesProvider(abilitySlug),
    );
    final hasEffect =
        (detail.shortEffect?.isNotEmpty ?? false) ||
        (detail.effect?.isNotEmpty ?? false);

    final visibleCount = math.min(
      detail.pokemon.length,
      summariesState.requestedCount > 0
          ? summariesState.requestedCount
          : math.min(detail.pokemon.length, abilityPokemonBatchSize),
    );

    final showEmpty = detail.pokemon.isEmpty;
    final showFooter = summariesState.hasMore && detail.pokemon.isNotEmpty;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (showFooter &&
            !summariesState.isLoading &&
            !summariesState.isLoadingMore &&
            notification.metrics.pixels >=
                notification.metrics.maxScrollExtent - _scrollLoadThreshold) {
          unawaited(
            ref
                .read(abilityPokemonSummariesProvider(abilitySlug).notifier)
                .loadMore(),
          );
        }
        return false;
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: 1 + (showEmpty ? 1 : visibleCount) + (showFooter ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _AbilityHeader(
              detail: detail,
              hasEffect: hasEffect,
              labels: labels,
            );
          }

          if (showEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
              child: Text(
                labels.emptyMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }

          final entryIndex = index - 1;
          if (entryIndex >= visibleCount) {
            return _LoadMoreFooter(
              isLoading: summariesState.isLoadingMore,
              label: labels.loadMore,
              onPressed: () => unawaited(
                ref
                    .read(abilityPokemonSummariesProvider(abilitySlug).notifier)
                    .loadMore(),
              ),
            );
          }

          final entry = detail.pokemon[entryIndex];
          final summary = summariesState.byId[entry.pokemonId];
          final attempted = summariesState.attemptedIds.contains(
            entry.pokemonId,
          );

          if (summary == null && !attempted && (summariesState.isLoading || summariesState.isLoadingMore)) {
            return const PokemonListRowSkeleton();
          }

          return _AbilityPokemonRow(
            entry: entry,
            summary: summary,
            hiddenLabel: labels.hiddenBadge,
            onTap: () {
              final preview = PokemonDetailPreview(
                id: entry.pokemonId,
                displayName: summary?.displayName ?? entry.displayName,
                spriteUrl: summary?.spriteUrl,
                types: summary?.types ?? const [],
              );
              if (onPokemonTap != null) {
                onPokemonTap!(context, preview);
                return;
              }
              openPokemonDetail(context, preview);
            },
          );
        },
      ),
    );
  }
}

class const _AbilityHeader({
  required final AbilityDetail detail,
  required final bool hasEffect,
  required final AbilityPokemonListLabels labels,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasEffect) ...[
          _AbilityEffectCard(
            title: labels.effectTitle,
            shortEffect: detail.shortEffect,
            effect: detail.effect,
            showMoreLabel: labels.showMore,
            showLessLabel: labels.showLess,
          ),
          const SizedBox(height: 16),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            labels.formatPokemonCount(detail.pokemon.length),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class const _AbilityEffectCard({
  required final String title,
  required final String showMoreLabel,
  required final String showLessLabel,
  final String? shortEffect,
  final String? effect,
}) extends StatefulWidget {
  @override
  State<_AbilityEffectCard> createState() => _AbilityEffectCardState();
}

class _AbilityEffectCardState extends State<_AbilityEffectCard> {
  static const int _collapsibleCharLimit = 180;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final shortText = widget.shortEffect?.trim();
    final fullText = widget.effect?.trim();
    final hasLongerFullText =
        fullText != null &&
        fullText.isNotEmpty &&
        shortText != null &&
        shortText.isNotEmpty &&
        fullText != shortText;
    final hasLongSingleText =
        !hasLongerFullText &&
        (fullText ?? shortText ?? '').length > _collapsibleCharLimit;
    final canToggle = hasLongerFullText || hasLongSingleText;

    final collapsedText = (shortText != null && shortText.isNotEmpty)
        ? shortText
        : (fullText ?? '');
    final expandedText = (fullText != null && fullText.isNotEmpty)
        ? fullText
        : (shortText ?? '');
    final displayedText = _expanded ? expandedText : collapsedText;

    final theme = Theme.of(context);

    return DetailSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.title, style: DetailSurfaceCard.titleStyle(context)),
          const SizedBox(height: 8),
          Text(
            displayedText,
            style: DetailSurfaceCard.bodyStyle(context),
            maxLines: (!canToggle || _expanded || hasLongerFullText) ? null : 4,
            overflow: (!canToggle || _expanded || hasLongerFullText)
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
          ),
          if (canToggle) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 2,
                  ),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded ? widget.showLessLabel : widget.showMoreLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class const _AbilityPokemonRow({
  required final AbilityPokemonEntry entry,
  required final String hiddenLabel,
  required final VoidCallback onTap,
  final PokemonSummary? summary,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final row = PokemonListRowCard(
      number: entry.pokemonId,
      name: summary?.displayName ?? entry.displayName,
      types: summary?.types ?? const [],
      spriteUrl: summary?.spriteUrl,
      heroPokemonId: entry.pokemonId,
      useHero: true,
      onTap: onTap,
    );

    if (!entry.isHidden) return row;

    return Stack(
      children: [
        row,
        Positioned(
          top: 10,
          right: PokemonSpriteLayoutSizes.listRowPanelWidth + 10,
          child: IgnorePointer(
            child: _HiddenBadge(label: hiddenLabel),
          ),
        ),
      ],
    );
  }
}

class const _HiddenBadge({required final String label}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colors.outline.withValues(alpha: 0.28),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSecondaryContainer,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class const _LoadMoreFooter({
  required final bool isLoading,
  required final String label,
  required final VoidCallback onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : OutlinedButton(
                onPressed: onPressed,
                child: Text(label),
              ),
      ),
    );
  }
}
