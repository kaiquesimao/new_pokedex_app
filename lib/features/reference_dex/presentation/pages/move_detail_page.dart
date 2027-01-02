import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/locale/game_text_resolver_provider.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/core/utils/pokemon_formatters.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon_move.dart';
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
import 'package:pokedex_app/shared/widgets/pokemon_type_chip.dart';

/// Detail page for a Pokémon move showing stats, effect, and learners.
class const MoveDetailPage({
  required final String moveSlug,
  super.key,
  final ReferenceDexLabels? labels,
  final void Function(BuildContext context, ReferencePokemonRef pokemon)?
  onPokemonTap,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = labels ?? const ReferenceDexLabels();
    final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
    final detailAsync = ref.watch(referenceMoveDetailProvider(moveSlug));
    final formattedFallback = formatReferenceSlug(moveSlug);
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
          : copy.movesTitle;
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
                ref.invalidate(referenceMoveDetailProvider(moveSlug)),
          );
        },
        data: (detail) => _MoveDetailBody(
          detail: detail,
          labels: copy,
          onPokemonTap: onPokemonTap,
        ),
      ),
    );
  }
}

class const _MoveDetailBody({
  required final ReferenceMoveDetail detail,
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
    final damageClass = detail.damageClass;
    final priorityText = detail.priority > 0
        ? '+${detail.priority}'
        : '${detail.priority}';

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount:
          2 +
          (hasEffect ? 1 : 0) +
          (detail.learnedByPokemon.isEmpty ? 1 : detail.learnedByPokemon.length),
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DetailSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (detail.type != null || damageClass != null) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (detail.type != null)
                            PokemonTypeChip(type: detail.type!),
                          if (damageClass != null)
                            _DamageClassBadge(
                              damageClass: damageClass,
                              label: switch (damageClass) {
                                MoveDamageClass.physical =>
                                  labels.physicalLabel,
                                MoveDamageClass.special => labels.specialLabel,
                                MoveDamageClass.status => labels.statusLabel,
                              },
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: labels.powerLabel,
                      value: detail.power == null ? '—' : '${detail.power}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      label: labels.accuracyLabel,
                      value: detail.accuracy == null
                          ? '—'
                          : '${detail.accuracy}%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: labels.ppLabel,
                      value: detail.pp == null ? '—' : '${detail.pp}',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatTile(
                      label: labels.priorityLabel,
                      value: priorityText,
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        final effectOffset = hasEffect ? 1 : 0;
        if (hasEffect && index == 1) {
          return _ExpandableEffectCard(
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
                  labels.learnedByTitle,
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
                      '${detail.learnedByPokemon.length}',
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

        if (detail.learnedByPokemon.isEmpty) {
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

        final pokemon = detail.learnedByPokemon[index - 2 - effectOffset];
        return _PokemonRefTile(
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

class const _StatTile({
  required final String label,
  required final String value,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return DetailSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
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

class const _ExpandableEffectCard({
  required final String title,
  required final String showMoreLabel,
  required final String showLessLabel,
  final String? shortEffect,
  final String? effect,
}) extends StatefulWidget {
  @override
  State<_ExpandableEffectCard> createState() => _ExpandableEffectCardState();
}

class _ExpandableEffectCardState extends State<_ExpandableEffectCard> {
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

class const _PokemonRefTile({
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
        key: Key('move_detail_pokemon_${pokemon.id}'),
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
