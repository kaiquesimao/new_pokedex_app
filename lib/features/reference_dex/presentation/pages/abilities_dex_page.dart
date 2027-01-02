import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/features/reference_dex/domain/entities/reference_dex_entities.dart';
import 'package:pokedex_app/features/reference_dex/presentation/providers/reference_dex_providers.dart';
import 'package:pokedex_app/features/reference_dex/presentation/widgets/reference_dex_quick_chips.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_floating_header.dart';
import 'package:pokedex_app/shared/widgets/localized_reference_text.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';

/// Searchable index page listing Pokémon abilities (opens `/abilities/:slug`).
class const AbilitiesDexPage({
  super.key,
  final ReferenceDexLabels? labels,
  final ValueChanged<String>? onItemTap,
  final String initialQuery = '',
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<AbilitiesDexPage> createState() => _AbilitiesDexPageState();
}

class _AbilitiesDexPageState extends ConsumerState<AbilitiesDexPage> {
  late final TextEditingController _searchController;
  late String _query;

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
    final targetLang = ref.watch(appLocaleProvider).pokeApiCode;
    final cachedTranslationsAsync = ref.watch(
      cachedTranslationsMapProvider(targetLang),
    );
    final cachedTranslations =
        cachedTranslationsAsync.asData?.value ?? const <String, String>{};
    final listAsync = ref.watch(
      referenceDexListProvider(ReferenceDexCategory.abilities),
    );
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final waitingForCache =
        targetLang != 'en' && cachedTranslationsAsync.isLoading;

    return AppFloatingHeaderScaffold(
      title: copy.abilitiesTitle,
      body: waitingForCache
          ? const Center(child: CircularProgressIndicator())
          : listAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) {
              final l10n = AppLocalizations.of(context);
              return OfflineEmptyState(
                message: friendlyErrorMessage(l10n, error),
                isConnectivityFailure: isConnectivityFailure(error),
                onRetry: () => ref.invalidate(
                  referenceDexListProvider(ReferenceDexCategory.abilities),
                ),
              );
            },
            data: (items) {
              final normalized = _query.trim().toLowerCase();
              final filtered = normalized.isEmpty
                  ? items
                  : items
                        .where(
                          (item) {
                            final translated =
                                cachedTranslations[item.displayName] ?? '';
                            return item.displayName.toLowerCase().contains(
                                  normalized,
                                ) ||
                                item.slug.toLowerCase().contains(normalized) ||
                                translated.toLowerCase().contains(normalized);
                          },
                        )
                        .toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: TextField(
                      key: const Key('abilities_dex_search_field'),
                      controller: _searchController,
                      onChanged: (value) => setState(() => _query = value),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: copy.searchAbilitiesHint,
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
                              return _AbilityIndexRow(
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
                                      '/abilities/${Uri.encodeComponent(item.slug)}',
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

class const _AbilityIndexRow({
  required final ReferenceListItem item,
  required final String targetLang,
  required final VoidCallback onTap,
  final Map<String, String> cachedTranslations = const {},
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key('abilities_dex_row_${item.slug}'),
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
                  color: colors.tertiary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.bolt_rounded,
                  size: 18,
                  color: colors.tertiary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LocalizedReferenceText(
                  fallbackName: item.displayName,
                  targetLang: targetLang,
                  cachedTranslations: cachedTranslations,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  shimmerWidth: 140,
                  shimmerHeight: 16,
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
