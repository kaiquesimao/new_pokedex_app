import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/utils/pokemon_formatters.dart';
import 'package:pokedex_app/features/pokemon/domain/utils/pokemon_search_matcher.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/pokemon_sprite_image.dart';

/// Search bar with immediate local autocomplete suggestions rendered in a
/// floating overlay directly below the field.
class const PokemonAutocompleteSearchBar({
  required final ValueChanged<String> onChanged,
  required final List<PokemonSearchCandidate> suggestionsSource,
  required final ValueChanged<PokemonSearchCandidate> onSuggestionSelected,
  super.key,
  final String initialValue = '',
  final int maxSuggestions = 8,
  final String? hintText,
  final bool showRegionalNumber = false,
  final bool showSuggestionsOverlay = true,
  final Widget? scopeTrailing,
}) extends StatefulWidget {
  @override
  State<PokemonAutocompleteSearchBar> createState() =>
      _PokemonAutocompleteSearchBarState();
}

class _PokemonAutocompleteSearchBarState
    extends State<PokemonAutocompleteSearchBar> {
  static const _debounceDuration = Duration(milliseconds: 250);
  static const _overlayMaxHeight = 280.0;
  static const _overlayGap = 6.0;
  static const _thumbnailSize = 32.0;

  final LayerLink _layerLink = LayerLink();
  final FocusNode _focusNode = FocusNode();
  late final TextEditingController _controller;

  Timer? _debounce;
  OverlayEntry? _overlayEntry;
  List<PokemonSearchCandidate> _suggestions = const [];
  double _fieldWidth = 0;
  bool _overlayUpdateScheduled = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant PokemonAutocompleteSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.suggestionsSource != widget.suggestionsSource ||
        oldWidget.maxSuggestions != widget.maxSuggestions ||
        oldWidget.showRegionalNumber != widget.showRegionalNumber ||
        oldWidget.showSuggestionsOverlay != widget.showSuggestionsOverlay) {
      _recomputeSuggestions();
      _syncOverlay(defer: true);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!mounted) return;
    if (!widget.showSuggestionsOverlay) return;
    if (_focusNode.hasFocus) {
      _recomputeSuggestions();
    }
    _syncOverlay();
  }

  void _onTextChanged(String value) {
    if (widget.showSuggestionsOverlay) {
      _recomputeSuggestions();
      _syncOverlay();
    }

    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () {
      if (!mounted) return;
      widget.onChanged(value);
    });
  }

  void _onSubmitted(String value) {
    _debounce?.cancel();
    _removeOverlay();
    _focusNode.unfocus();
    widget.onChanged(value);
  }

  void _onClearPressed() {
    _debounce?.cancel();
    _controller.clear();
    _suggestions = const [];
    _removeOverlay();
    widget.onChanged('');
  }

  void _onSuggestionTapped(PokemonSearchCandidate candidate) {
    _debounce?.cancel();
    final label = candidate.displayName;
    _controller.value = TextEditingValue(
      text: label,
      selection: TextSelection.collapsed(offset: label.length),
    );
    _suggestions = const [];
    _removeOverlay();
    _focusNode.unfocus();
    widget.onSuggestionSelected(candidate);
  }

  void _recomputeSuggestions() {
    if (!widget.showSuggestionsOverlay) {
      _suggestions = const [];
      return;
    }

    final query = _controller.text;
    if (query.trim().isEmpty) {
      _suggestions = const [];
      return;
    }

    _suggestions = PokemonSearchMatcher.suggest(
      candidates: widget.suggestionsSource,
      query: query,
      maxSuggestions: widget.maxSuggestions,
    );
  }

  bool get _shouldShowOverlay =>
      widget.showSuggestionsOverlay &&
      mounted &&
      _focusNode.hasFocus &&
      _controller.text.trim().isNotEmpty &&
      _suggestions.isNotEmpty;

  void _syncOverlay({bool defer = false}) {
    if (defer) {
      if (_overlayUpdateScheduled) return;
      _overlayUpdateScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _overlayUpdateScheduled = false;
        if (!mounted) return;
        _syncOverlayNow();
      });
      return;
    }
    _syncOverlayNow();
  }

  void _syncOverlayNow() {
    if (!_shouldShowOverlay) {
      _removeOverlay();
      return;
    }

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    if (_overlayEntry == null) {
      _overlayEntry = OverlayEntry(builder: _buildOverlayEntry);
      overlay.insert(_overlayEntry!);
    } else {
      _overlayEntry!.markNeedsBuild();
    }
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry?.dispose();
    _overlayEntry = null;
  }

  Widget _buildOverlayEntry(BuildContext overlayContext) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final query = _controller.text;
    final width = _fieldWidth > 0 ? _fieldWidth : null;

    return Positioned(
      width: width,
      child: CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        targetAnchor: Alignment.bottomLeft,
        offset: const Offset(0, _overlayGap),
        child: TextFieldTapRegion(
          child: Material(
            elevation: 6,
            color: colorScheme.surfaceContainerHigh,
            shadowColor: Colors.black.withValues(alpha: 0.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: colorScheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: _overlayMaxHeight),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 4),
                shrinkWrap: true,
                itemCount: _suggestions.length,
                separatorBuilder: (_, _) => Divider(
                  height: 1,
                  thickness: 0.5,
                  color: colorScheme.outlineVariant.withValues(alpha: 0.35),
                ),
                itemBuilder: (_, index) {
                  final candidate = _suggestions[index];
                  return _SuggestionRow(
                    candidate: candidate,
                    query: query,
                    showRegionalNumber: widget.showRegionalNumber,
                    thumbnailSize: _thumbnailSize,
                    onTap: () => _onSuggestionTapped(candidate),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.hintText ?? AppLocalizations.of(context).searchHint;

    return LayoutBuilder(
      builder: (context, constraints) {
        final newWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : 0.0;
        if ((newWidth - _fieldWidth).abs() > 0.5) {
          _fieldWidth = newWidth;
          if (_overlayEntry != null) {
            _syncOverlay(defer: true);
          }
        }

        final hasScope = widget.scopeTrailing != null;
        final colorScheme = Theme.of(context).colorScheme;
        final textField = TextField(
          controller: _controller,
          focusNode: _focusNode,
          textInputAction: TextInputAction.search,
          onChanged: _onTextChanged,
          onSubmitted: _onSubmitted,
          onTapOutside: (_) {
            _removeOverlay();
            _focusNode.unfocus();
          },
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: _onClearPressed,
                );
              },
            ),
            filled: !hasScope,
            fillColor: hasScope ? null : colorScheme.surface,
            border: hasScope
                ? InputBorder.none
                : OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
            enabledBorder: hasScope ? InputBorder.none : null,
            focusedBorder: hasScope ? InputBorder.none : null,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
          ),
        );

        final fieldWidget = hasScope
            ? Material(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: Row(
                  children: [
                    Expanded(child: textField),
                    Container(
                      height: 24,
                      width: 1,
                      color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                    widget.scopeTrailing!,
                  ],
                ),
              )
            : textField;

        return CompositedTransformTarget(
          link: _layerLink,
          child: fieldWidget,
        );
      },
    );
  }
}

class const _SuggestionRow({
  required final PokemonSearchCandidate candidate,
  required final String query,
  required final bool showRegionalNumber,
  required final double thumbnailSize,
  required final VoidCallback onTap,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final number = showRegionalNumber
        ? candidate.displayNumber
        : candidate.pokemonId;
    final numberLabel = PokemonFormatters.displayNumber(number);
    final spriteUrl = candidate.spriteUrl;
    final hasSprite = spriteUrl != null && spriteUrl.isNotEmpty;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: thumbnailSize,
              height: thumbnailSize,
              child: hasSprite
                  ? PokemonSpriteImage(
                      imageUrl: spriteUrl,
                      width: thumbnailSize,
                      height: thumbnailSize,
                      maxCachePixels: 96,
                      errorIconSize: 22,
                      errorIconColor: colorScheme.onSurface.withValues(
                        alpha: 0.45,
                      ),
                    )
                  : Icon(
                      Icons.catching_pokemon,
                      size: 22,
                      color: colorScheme.onSurface.withValues(alpha: 0.45),
                    ),
            ),
            const SizedBox(width: 10),
            Text(
              numberLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.65),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HighlightedName(
                name: candidate.displayName,
                query: query,
                baseStyle: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _HighlightedName({
  required final String name,
  required final String query,
  final TextStyle? baseStyle,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final span = _buildSpan();
    return Text.rich(
      span,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  TextSpan _buildSpan() {
    final trimmed = query.trim();
    if (trimmed.isEmpty ||
        PokemonSearchMatcher.parseNumericQuery(trimmed) != null) {
      return TextSpan(text: name, style: baseStyle);
    }

    final lowerMatch = name.toLowerCase().indexOf(trimmed.toLowerCase());
    if (lowerMatch >= 0) {
      final matchEnd = lowerMatch + trimmed.length;
      return _highlightedSpan(lowerMatch, matchEnd);
    }

    final normalizedQuery = PokemonSearchMatcher.normalizeText(trimmed);
    final normalizedName = PokemonSearchMatcher.normalizeText(name);
    if (normalizedQuery.isEmpty || normalizedName.length != name.length) {
      return TextSpan(text: name, style: baseStyle);
    }

    final matchIndex = normalizedName.indexOf(normalizedQuery);
    if (matchIndex < 0) {
      return TextSpan(text: name, style: baseStyle);
    }

    return _highlightedSpan(matchIndex, matchIndex + normalizedQuery.length);
  }

  TextSpan _highlightedSpan(int start, int end) {
    return TextSpan(
      style: baseStyle,
      children: [
        if (start > 0) TextSpan(text: name.substring(0, start)),
        TextSpan(
          text: name.substring(start, end),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        if (end < name.length) TextSpan(text: name.substring(end)),
      ],
    );
  }
}
