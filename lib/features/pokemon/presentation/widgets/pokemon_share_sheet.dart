import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/services/pokemon_share_service.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_share_card.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

Future<void> showPokemonShareSheet(
  BuildContext context, {
  required PokemonDetail pokemon,
  required VoidCallback? onShared,
  Widget? cardArtworkOverride,
  bool? showDownloadOption,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => PokemonShareSheet(
      pokemon: pokemon,
      onShared: onShared,
      cardArtworkOverride: cardArtworkOverride,
      showDownloadOption: showDownloadOption ?? kIsWeb,
    ),
  );
}

class const PokemonShareSheet({
  required final PokemonDetail pokemon,
  required final VoidCallback? onShared,
  final Widget? cardArtworkOverride,
  final bool showDownloadOption = kIsWeb,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<PokemonShareSheet> createState() => _PokemonShareSheetState();
}

class _PokemonShareSheetState extends ConsumerState<PokemonShareSheet> {
  final GlobalKey _cardBoundaryKey = GlobalKey();
  var _busyMode = false;
  var _isSharingCard = false;
  var _isSharingLink = false;
  var _isDownloadingCard = false;
  String? _errorMessage;

  Future<void> _waitForCardArtworkReady() async {
    if (widget.cardArtworkOverride != null || !mounted) return;
    final spriteUrl =
        (widget.pokemon.spriteUrl != null &&
            widget.pokemon.spriteUrl!.isNotEmpty)
        ? widget.pokemon.spriteUrl!
        : PokemonSpriteUrls.officialArtworkForId(widget.pokemon.id);
    if (spriteUrl.isEmpty) return;

    try {
      await precacheImage(NetworkImage(spriteUrl), context).timeout(
        const Duration(milliseconds: 2500),
      );
      if (mounted) {
        await WidgetsBinding.instance.endOfFrame;
      }
    } on Object {
      // Proceed gracefully if image precache times out or fails offline.
    }
  }

  Future<void> _shareCard() async {
    if (_busyMode) return;
    final l10n = AppLocalizations.of(context);
    final shareService = ref.read(pokemonShareServiceProvider);
    final analytics = ref.read(appAnalyticsProvider);
    final navigator = Navigator.of(context);

    setState(() {
      _busyMode = true;
      _isSharingCard = true;
      _errorMessage = null;
    });

    try {
      await _waitForCardArtworkReady();
      if (!mounted) return;
      await shareService.sharePokemonCard(
        pokemon: widget.pokemon,
        l10n: l10n,
        boundaryKey: _cardBoundaryKey,
      );
      analytics.pokemonShared(
        pokemonId: widget.pokemon.id,
        name: widget.pokemon.displayName,
        method: PokemonShareMode.card.name,
      );
      widget.onShared?.call();
      if (mounted && navigator.canPop()) {
        navigator.pop();
      }
    } on Object {
      if (mounted) {
        setState(() => _errorMessage = l10n.pokemonShareError);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busyMode = false;
          _isSharingCard = false;
        });
      }
    }
  }

  Future<void> _downloadCard() async {
    if (_busyMode) return;
    final l10n = AppLocalizations.of(context);
    final shareService = ref.read(pokemonShareServiceProvider);
    final analytics = ref.read(appAnalyticsProvider);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);

    setState(() {
      _busyMode = true;
      _isDownloadingCard = true;
      _errorMessage = null;
    });

    try {
      await _waitForCardArtworkReady();
      if (!mounted) return;
      final downloaded = await shareService.downloadPokemonCard(
        pokemon: widget.pokemon,
        boundaryKey: _cardBoundaryKey,
      );
      if (!downloaded) {
        if (mounted) {
          setState(() => _errorMessage = l10n.pokemonShareError);
        }
        return;
      }
      analytics.pokemonShared(
        pokemonId: widget.pokemon.id,
        name: widget.pokemon.displayName,
        method: PokemonShareMode.download.name,
      );
      widget.onShared?.call();
      if (mounted && navigator.canPop()) {
        navigator.pop();
      }
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.pokemonShareCardDownloaded)),
      );
    } on Object {
      if (mounted) {
        setState(() => _errorMessage = l10n.pokemonShareError);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busyMode = false;
          _isDownloadingCard = false;
        });
      }
    }
  }

  Future<void> _shareLink() async {
    if (_busyMode) return;
    final l10n = AppLocalizations.of(context);
    final shareService = ref.read(pokemonShareServiceProvider);
    final analytics = ref.read(appAnalyticsProvider);
    final navigator = Navigator.of(context);

    setState(() {
      _busyMode = true;
      _isSharingLink = true;
      _errorMessage = null;
    });

    try {
      await shareService.sharePokemonLink(
        pokemon: widget.pokemon,
        l10n: l10n,
      );
      analytics.pokemonShared(
        pokemonId: widget.pokemon.id,
        name: widget.pokemon.displayName,
        method: PokemonShareMode.link.name,
      );
      widget.onShared?.call();
      if (mounted && navigator.canPop()) {
        navigator.pop();
      }
    } on Object {
      if (mounted) {
        setState(() => _errorMessage = l10n.pokemonShareError);
      }
    } finally {
      if (mounted) {
        setState(() {
          _busyMode = false;
          _isSharingLink = false;
        });
      }
    }
  }

  Future<void> _copyLink() async {
    if (_busyMode) return;
    final l10n = AppLocalizations.of(context);
    final shareService = ref.read(pokemonShareServiceProvider);
    final analytics = ref.read(appAnalyticsProvider);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final navigator = Navigator.of(context);

    setState(() {
      _busyMode = true;
      _errorMessage = null;
    });

    try {
      await shareService.copyPokemonLink(pokemon: widget.pokemon);
      analytics.pokemonShared(
        pokemonId: widget.pokemon.id,
        name: widget.pokemon.displayName,
        method: PokemonShareMode.copy.name,
      );
      widget.onShared?.call();
      if (mounted && navigator.canPop()) {
        navigator.pop();
      }
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.pokemonShareLinkCopied)),
      );
    } on Object {
      if (mounted) {
        setState(() => _errorMessage = l10n.pokemonShareError);
      }
    } finally {
      if (mounted) {
        setState(() => _busyMode = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.pokemonShareSheetTitle,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: RepaintBoundary(
                key: _cardBoundaryKey,
                child: PokemonShareCard(
                  pokemon: widget.pokemon,
                  artworkOverride: widget.cardArtworkOverride,
                ),
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('pokemon_share_card_button'),
            onPressed: _busyMode ? null : _shareCard,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: const StadiumBorder(),
            ),
            icon: _isSharingCard
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.image_outlined),
            label: Text(l10n.pokemonShareCardAction),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('pokemon_share_link_button'),
            onPressed: _busyMode ? null : _shareLink,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: const StadiumBorder(),
            ),
            icon: _isSharingLink
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: theme.colorScheme.primary,
                    ),
                  )
                : const Icon(Icons.share_outlined),
            label: Text(l10n.pokemonShareLinkAction),
          ),
          if (widget.showDownloadOption) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const Key('pokemon_share_download_button'),
              onPressed: _busyMode ? null : _downloadCard,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                shape: const StadiumBorder(),
              ),
              icon: _isDownloadingCard
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: theme.colorScheme.primary,
                      ),
                    )
                  : const Icon(Icons.download_rounded),
              label: Text(l10n.pokemonShareDownloadAction),
            ),
          ],
          const SizedBox(height: 2),
          TextButton.icon(
            key: const Key('pokemon_share_copy_button'),
            onPressed: _busyMode ? null : _copyLink,
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(42),
            ),
            icon: const Icon(Icons.link_rounded),
            label: Text(l10n.pokemonShareCopyLinkAction),
          ),
        ],
      ),
    );
  }
}
