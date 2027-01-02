import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokedex_catalog_filter_engine.dart';
import 'package:pokedex_app/shared/widgets/localized_reference_text.dart';

/// Optional localized copy for the ability picker modal bottom sheet.
///
/// Defaults keep the widget self-contained until wired with `AppLocalizations`.
class const AbilityPickerLabels({
  final String title = 'Ability',
  final String searchHint = 'Search ability...',
  final String clearLabel = 'Clear',
  final String emptyMessage = 'No abilities found',
});

/// Opens a searchable modal bottom sheet listing [abilities].
///
/// Calls [onSelected] with the tapped ability slug, or `null` when the user
/// taps the Clear button. Dismissing the sheet does not invoke [onSelected].
Future<void> showAbilityPickerSheet(
  BuildContext context, {
  required List<String> abilities,
  required ValueChanged<String?> onSelected,
  String? selectedAbility,
  AbilityPickerLabels? labels,
  Map<String, String> localizedNames = const {},
  String? targetLang,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _AbilityPickerSheet(
      abilities: abilities,
      selectedAbility: selectedAbility,
      onSelected: onSelected,
      labels: labels ?? const AbilityPickerLabels(),
      localizedNames: localizedNames,
      targetLang: targetLang,
    ),
  );
}

class const _AbilityPickerSheet({
  required final List<String> abilities,
  required final ValueChanged<String?> onSelected,
  required final AbilityPickerLabels labels,
  final Map<String, String> localizedNames = const {},
  final String? selectedAbility,
  final String? targetLang,
}) extends StatefulWidget {
  @override
  State<_AbilityPickerSheet> createState() => _AbilityPickerSheetState();
}

class _AbilityPickerSheetState extends State<_AbilityPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _displayNameFor(String slug) {
    final formatted = PokedexCatalogFilterEngine.formatSlugLabel(slug);
    return widget.localizedNames[formatted] ?? formatted;
  }

  List<String> get _filteredAbilities {
    final normalizedQuery = _query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return widget.abilities;
    }

    return widget.abilities
        .where((slug) {
          final lowerSlug = slug.toLowerCase();
          final formatted = PokedexCatalogFilterEngine.formatSlugLabel(
            slug,
          ).toLowerCase();
          final localized = _displayNameFor(slug).toLowerCase();
          return lowerSlug.contains(normalizedQuery) ||
              formatted.contains(normalizedQuery) ||
              localized.contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  void _selectAndClose(String? value) {
    widget.onSelected(value);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredAbilities;
    final normalizedSelected = widget.selectedAbility?.trim().toLowerCase();
    final colorScheme = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.labels.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const ValueKey('ability_picker_clear_button'),
                    onPressed: () => _selectAndClose(null),
                    child: Text(widget.labels.clearLabel),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                key: const ValueKey('ability_picker_search_field'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: widget.labels.searchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          widget.labels.emptyMessage,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final slug = filtered[index];
                        final formatted =
                            PokedexCatalogFilterEngine.formatSlugLabel(slug);
                        final shouldLocalize =
                            widget.targetLang != null &&
                            widget.targetLang != 'en';
                        final isSelected =
                            normalizedSelected != null &&
                            normalizedSelected == slug.toLowerCase();
                        return ListTile(
                          key: ValueKey('ability_picker_item_$slug'),
                          title: shouldLocalize
                              ? LocalizedReferenceText(
                                  fallbackName: formatted,
                                  targetLang: widget.targetLang!,
                                  cachedTranslations: widget.localizedNames,
                                  shimmerWidth: 130,
                                  shimmerHeight: 15,
                                )
                              : Text(_displayNameFor(slug)),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_circle,
                                  color: colorScheme.primary,
                                )
                              : null,
                          onTap: () => _selectAndClose(slug),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
