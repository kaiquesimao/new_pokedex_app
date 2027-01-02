import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/core/utils/pokemon_formatters.dart';
import 'package:pokedex_app/features/pokemon/presentation/navigation/open_pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/features/reference_dex/presentation/widgets/reference_dex_quick_chips.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_floating_header.dart';
import 'package:pokedex_app/shared/widgets/detail_surface_card.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';

/// Detail page for a Pokémon item showing sprite, category, cost, effect, and holders.
class const ItemDetailPage({
  required final String itemSlug,
  super.key,
  final ReferenceDexLabels? labels,
  final void Function(BuildContext context, ReferencePokemonRef pokemon)?
  onPokemonTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = labels ?? const ReferenceDexLabels();
    final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
    final detailAsync = ref.watch(referenceItemDetailProvider(itemSlug));
    final formattedFallback = formatReferenceSlug(itemSlug);
    final loadedName = detailAsync.asData?.value.name;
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
          : copy.itemsTitle;
    } else {
      title = formattedFallback;
    }

    return AppFloatingHeaderScaffold(
      title: title,
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          final l10n = AppLocalizations.of(context);
          return OfflineEmptyState(
            message: friendlyErrorMessage(l10n, error),
            isConnectivityFailure: isConnectivityFailure(error),
            onRetry: () =>
                ref.invalidate(referenceItemDetailProvider(itemSlug)),
          );
        },
        data: (detail) => _ItemDetailBody(
          detail: detail,
          labels: copy,
          onPokemonTap: onPokemonTap,
        ),
      ),
    );
  }
}

class const _ItemDetailBody({
  required final ReferenceItemDetail detail,
  required final ReferenceDexLabels labels,
  final void Function(BuildContext context, ReferencePokemonRef pokemon)?
  onPokemonTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasEffect =
        (detail.shortEffect?.isNotEmpty ?? false) ||
        (detail.effect?.isNotEmpty ?? false);
    final costValue = detail.cost <= 0 ? labels.freeLabel : '${detail.cost}';

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount:
          2 +
          (hasEffect ? 1 : 0) +
          (detail.heldByPokemon.isEmpty ? 1 : detail.heldByPokemon.length),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return DetailSurfaceCard(
            child: Row(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(
                      alpha: 0.6,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: colors.outline.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Center(
                    child: detail.spriteUrl != null
                        ? CachedNetworkImage(
                            imageUrl: detail.spriteUrl!,
                            width: 48,
                            height: 48,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.none,
                            errorWidget: (_, _, _) => Icon(
                              Icons.backpack_outlined,
                              size: 32,
                              color: colors.onSurfaceVariant,
                            ),
                          )
                        : Icon(
                            Icons.backpack_outlined,
                            size: 32,
                            color: colors.onSurfaceVariant,
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          if (detail.category != null &&
                              detail.category!.isNotEmpty)
                            _MetaBadge(
                              icon: Icons.category_outlined,
                              label: detail.category!,
                              color: colors.primary,
                            ),
                          _MetaBadge(
                            icon: Icons.payments_outlined,
                            label: '${labels.costLabel}: $costValue',
                            color: colors.secondary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        final effectOffset = hasEffect ? 1 : 0;
        if (hasEffect && index == 1) {
          return _ExpandableItemEffectCard(
            title: labels.effectTitle,
            shortEffect: detail.shortEffect,
            effect: detail.effect,
            showMoreLabel: labels.showMoreLabel,
            showLessLabel: labels.showLessLabel,
          );
        }

        if (index == 1 + effectOffset) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
            child: Row(
              children: [
                Text(
                  labels.heldByTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    child: Text(
                      '${detail.heldByPokemon.length}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        if (detail.heldByPokemon.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            child: Text(
              labels.noPokemonMessage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          );
        }

        final pokemon = detail.heldByPokemon[index - 2 - effectOffset];
        return _ItemPokemonRefTile(
          pokemon: pokemon,
          onTap: () {
            if (onPokemonTap != null) {
              onPokemonTap!(context, pokemon);
              return;
            }
            openPokemonDetail(
              context,
              PokemonDetailPreview(
                id: pokemon.id,
                displayName: pokemon.displayName,
                spriteUrl: pokemon.spriteUrl,
              ),
            );
          },
        );
      },
    );
  }
}

class const _MetaBadge({
  required final IconData icon,
  required final String label,
  required final Color color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _ExpandableItemEffectCard({
  required final String title,
  required final String showMoreLabel,
  required final String showLessLabel,
  final String? shortEffect,
  final String? effect,
}) extends StatefulWidget {
  @override
  State<_ExpandableItemEffectCard> createState() =>
      _ExpandableItemEffectCardState();
}

class _ExpandableItemEffectCardState extends State<_ExpandableItemEffectCard> {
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
            TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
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
          ],
        ],
      ),
    );
  }
}

class const _ItemPokemonRefTile({
  required final ReferencePokemonRef pokemon,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key('item_detail_pokemon_${pokemon.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colors.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: PokemonSpriteImage(
                  imageUrl: pokemon.spriteUrl,
                  width: 48,
                  height: 48,
                  errorIconSize: 28,
                  errorIconColor: colors.outline,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      PokemonFormatters.displayNumber(pokemon.id),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      pokemon.displayName,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
