import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/features/pokemon/data/special_moves_catalog.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/features/reference_dex/presentation/widgets/reference_dex_quick_chips.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_floating_header.dart';
import 'package:pokedex_app/shared/widgets/localized_reference_text.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';

/// Searchable index page listing Pokémon moves.
class const MovesDexPage({
  super.key,
  final ReferenceDexLabels? labels,
  final ValueChanged<String>? onItemTap,
  final String initialQuery = '',
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<MovesDexPage> createState() => _MovesDexPageState();
}

class _MovesDexPageState extends ConsumerState<MovesDexPage> {
  late final TextEditingController _searchController;
  late String _query;
  SpecialMoveCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.labels ?? const ReferenceDexLabels();
    final l10n = AppLocalizations.of(context);
    final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
    final cachedTranslationsAsync = ref.watch(
      cachedTranslationsMapProvider(targetLang),
    );
    final waitingForCache =
        targetLang != 'en' && cachedTranslationsAsync.isLoading;
    final cachedTranslations =
        cachedTranslationsAsync.asData?.value ?? const <String, String>{};
    final listAsync = ref.watch(
      referenceDexListProvider(ReferenceDexCategory.moves),
    );
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppFloatingHeaderScaffold(
      title: copy.movesTitle,
      body: waitingForCache
          ? const Center(child: CircularProgressIndicator())
          : listAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) {
              return OfflineEmptyState(
                message: friendlyErrorMessage(l10n, error),
                isConnectivityFailure: isConnectivityFailure(error),
                onRetry: () => ref.invalidate(
                  referenceDexListProvider(ReferenceDexCategory.moves),
                ),
              );
            },
            data: (items) {
              final normalized = _query.trim().toLowerCase();
              final filtered = items.where((item) {
                if (_selectedCategory != null &&
                    categoryForMoveSlug(item.slug) != _selectedCategory) {
                  return false;
                }
                if (normalized.isEmpty) return true;
                final curatedName =
                    curatedSpecialMoveBySlug(
                      item.slug,
                    )?.localizedName(targetLang) ??
                    '';
                final translated = cachedTranslations[item.displayName] ?? '';
                return item.displayName.toLowerCase().contains(normalized) ||
                    item.slug.toLowerCase().contains(normalized) ||
                    curatedName.toLowerCase().contains(normalized) ||
                    translated.toLowerCase().contains(normalized);
              }).toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      key: const Key('moves_dex_search_field'),
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: copy.searchMovesHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        isDense: true,
                      ),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Row(
                      children: [
                        _MoveCategoryChip(
                          chipKey: const Key('moves_dex_filter_all'),
                          label: l10n.movesDexCategoryAll,
                          selected: _selectedCategory == null,
                          onTap: () => setState(() => _selectedCategory = null),
                        ),
                        const SizedBox(width: 8),
                        _MoveCategoryChip(
                          chipKey: const Key('moves_dex_filter_z_move'),
                          label: l10n.movesDexCategoryZMoves,
                          selected:
                              _selectedCategory == SpecialMoveCategory.zMove,
                          onTap: () => setState(
                            () => _selectedCategory = SpecialMoveCategory.zMove,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _MoveCategoryChip(
                          chipKey: const Key('moves_dex_filter_g_max'),
                          label: l10n.movesDexCategoryGMax,
                          selected:
                              _selectedCategory == SpecialMoveCategory.gMax,
                          onTap: () => setState(
                            () => _selectedCategory = SpecialMoveCategory.gMax,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _MoveCategoryChip(
                          chipKey: const Key('moves_dex_filter_max_move'),
                          label: l10n.movesDexCategoryMax,
                          selected:
                              _selectedCategory == SpecialMoveCategory.maxMove,
                          onTap: () => setState(
                            () =>
                                _selectedCategory = SpecialMoveCategory.maxMove,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 44,
                                    color: colors.outline,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    items.isEmpty
                                        ? copy.emptyListMessage
                                        : copy.emptySearchMessage,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              return _MoveIndexRow(
                                item: item,
                                targetLang: targetLang,
                                cachedTranslations: cachedTranslations,
                                onTap: () {
                                  if (widget.onItemTap != null) {
                                    widget.onItemTap!(item.slug);
                                    return;
                                  }
                                  unawaited(
                                    context.push(
                                      '/moves/${Uri.encodeComponent(item.slug)}',
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
    );
  }
}

class const _MoveCategoryChip({
  required final Key chipKey,
  required final String label,
  required final bool selected,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ChoiceChip(
      key: chipKey,
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
      selectedColor: colors.primaryContainer,
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        color: selected ? colors.onPrimaryContainer : colors.onSurfaceVariant,
      ),
    );
  }
}

class const _MoveIndexRow({
  required final ReferenceListItem item,
  required final String targetLang,
  required final Map<String, String> cachedTranslations,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final curated = curatedSpecialMoveBySlug(item.slug);
    final category = categoryForMoveSlug(item.slug);
    final textStyle = theme.textTheme.bodyLarge?.copyWith(
      fontWeight: FontWeight.w600,
    );

    final badgeLabel = switch (category) {
      SpecialMoveCategory.zMove => 'Z-Move',
      SpecialMoveCategory.gMax => 'G-Max',
      SpecialMoveCategory.maxMove => 'Max',
      SpecialMoveCategory.standard => null,
    };

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key('moves_dex_row_${item.slug}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colors.outline.withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.flash_on_rounded,
                  size: 18,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: curated != null
                    ? Text(
                        curated.localizedName(targetLang),
                        style: textStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : LocalizedReferenceText(
                        fallbackName: item.displayName,
                        targetLang: targetLang,
                        cachedTranslations: cachedTranslations,
                        style: textStyle,
                        shimmerWidth: 140,
                      ),
              ),
              if (badgeLabel != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 4),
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
