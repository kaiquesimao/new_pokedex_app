import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/network/network_errors.dart';
import 'package:pokedex_app/core/providers/connectivity_provider.dart';
import 'package:pokedex_app/core/router/navigation_helpers.dart';
import 'package:pokedex_app/core/support/support_prompt_controller.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/widgets/login_required_bottom_sheet.dart';
import 'package:pokedex_app/features/favorites/presentation/favorite_toggle.dart';
import 'package:pokedex_app/features/favorites/presentation/providers/favorites_provider.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/providers/home_tutorial_provider.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_target.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/evolution_chain.dart';
import 'package:pokedex_app/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex_app/features/pokemon/presentation/navigation/open_pokemon_detail.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_cry_player_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_description_tts_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_detail_bundle_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_detail_about_section.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_detail_header.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_detail_sprite_carousel.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_moveset_section.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_share_sheet.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_stats_section.dart';
import 'package:pokedex_app/features/pokemon/presentation/widgets/pokemon_weakness_section.dart';
import 'package:pokedex_app/features/recent_pokemon/presentation/providers/recent_pokemon_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/detail_surface_card.dart';
import 'package:pokedex_app/shared/widgets/evolution_chain_node.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';
import 'package:pokedex_app/shared/widgets/pokemon_detail_skeleton.dart';
import 'package:pokedex_app/shared/widgets/responsive_content_frame.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';
import 'package:pokedex_app/shared/widgets/wide_viewport_backdrop.dart';

class const PokemonDetailPage({required final int pokemonId, super.key})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<bool>>(connectivityStatusProvider, (previous, next) {
      if (next.value != true) return;

      final current = ref.read(pokemonDetailBundleProvider(pokemonId));
      if (!shouldReloadPokemonDetailOnConnectivityRestore(current)) return;

      unawaited(() async {
        await ref.read(connectivityServiceProvider).refresh();
        ref.invalidate(pokemonDetailBundleProvider(pokemonId));
      }());
    });

    final bundleAsync = ref.watch(pokemonDetailBundleProvider(pokemonId));

    return bundleAsync.when(
      loading: () => Scaffold(
        backgroundColor: wideViewportAwareScaffoldColor(context),
        body: const SafePageBody(
          child: ResponsiveContentFrame(
            expandHeight: true,
            child: PokemonDetailSkeleton(),
          ),
        ),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => popOrGoHome(context)),
        ),
        body: SafePageBody.belowAppBar(
          child: OfflineEmptyState(
            message: friendlyErrorMessage(AppLocalizations.of(context), error),
            isConnectivityFailure: isConnectivityFailure(error),
            onRetry: () =>
                ref.invalidate(pokemonDetailBundleProvider(pokemonId)),
          ),
        ),
      ),
      data: (bundle) => _PokemonDetailContent(
        pokemonId: pokemonId,
        pokemon: bundle.detail,
        evolution: bundle.evolution,
        flavorTextEntries: bundle.flavorTextEntries,
      ),
    );
  }
}

bool shouldReloadPokemonDetailOnConnectivityRestore(
  AsyncValue<PokemonDetailBundle> current,
) {
  return current.hasError
      ? isConnectivityFailure(current.error!)
      : current.hasValue && current.requireValue.isOfflineMode;
}

class const _PokemonDetailContent({
  required final int pokemonId,
  required final PokemonDetail pokemon,
  required final EvolutionChain evolution,
  final List<dynamic> flavorTextEntries = const [],
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<_PokemonDetailContent> createState() =>
      _PokemonDetailContentState();
}

class _PokemonDetailContentState extends ConsumerState<_PokemonDetailContent> {
  PokemonCryPlayerNotifier? _cryPlayer;
  PokemonDescriptionTtsNotifier? _descriptionTts;
  late int _activePokemonId;
  PokemonDetail? _lastLoadedFormDetail;
  List<dynamic>? _lastLoadedFlavorEntries;

  @override
  void initState() {
    super.initState();
    _activePokemonId = widget.pokemonId;
    _cryPlayer = ref.read(pokemonCryPlayerProvider.notifier);
    _descriptionTts = ref.read(pokemonDescriptionTtsProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(homeTutorialActiveStepProvider) != null) return;
      ref
          .read(appAnalyticsProvider)
          .pokemonViewed(
            pokemonId: widget.pokemon.id,
            name: widget.pokemon.displayName,
          );
      unawaited(
        ref.read(recentPokemonProvider.notifier).record(widget.pokemon.id),
      );
      _recordSupportPromptDetailOpen();
    });
  }

  @override
  void didUpdateWidget(covariant _PokemonDetailContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pokemonId != widget.pokemonId) {
      _activePokemonId = widget.pokemonId;
      _lastLoadedFormDetail = null;
      _lastLoadedFlavorEntries = null;
      unawaited(_cryPlayer?.stop());
      unawaited(_descriptionTts?.stop());
      final pokemonId = widget.pokemon.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (ref.read(homeTutorialActiveStepProvider) != null) return;
        unawaited(ref.read(recentPokemonProvider.notifier).record(pokemonId));
        _recordSupportPromptDetailOpen();
      });
    }
  }

  void _onVariantChanged(int newPokemonId) {
    if (newPokemonId == _activePokemonId) return;
    final currentBundle = _activePokemonId == widget.pokemonId
        ? null
        : ref.read(pokemonDetailBundleProvider(_activePokemonId)).asData?.value;
    setState(() {
      if (_activePokemonId == widget.pokemonId) {
        _lastLoadedFormDetail = widget.pokemon;
        _lastLoadedFlavorEntries = widget.flavorTextEntries;
      } else if (currentBundle != null) {
        _lastLoadedFormDetail = currentBundle.detail;
        _lastLoadedFlavorEntries = currentBundle.flavorTextEntries;
      }
      _activePokemonId = newPokemonId;
    });
  }

  void _recordSupportPromptDetailOpen() {
    scheduleSupportPrompt(
      () => ref
          .read(supportPromptControllerProvider)
          .onPokemonDetailOpened(context),
    );
  }

  @override
  void dispose() {
    unawaited(_cryPlayer?.stop());
    unawaited(_descriptionTts?.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(pokemonCryPlayerProvider)
      ..watch(pokemonDescriptionTtsProvider);
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.contains(widget.pokemonId);
    final isAlternateForm = _activePokemonId != widget.pokemonId;
    final formBundleAsync = isAlternateForm
        ? ref.watch(pokemonDetailBundleProvider(_activePokemonId))
        : null;
    final loadedFormBundle = formBundleAsync?.asData?.value;
    final activePokemon = !isAlternateForm
        ? widget.pokemon
        : (loadedFormBundle?.detail ?? _lastLoadedFormDetail ?? widget.pokemon);
    final activeFlavorEntries = !isAlternateForm
        ? widget.flavorTextEntries
        : (loadedFormBundle?.flavorTextEntries ??
              _lastLoadedFlavorEntries ??
              widget.flavorTextEntries);
    final isLoadingForm =
        isAlternateForm && (formBundleAsync?.isLoading ?? false);
    final l10n = AppLocalizations.of(context);

    final primaryType = activePokemon.types.isNotEmpty
        ? activePokemon.types.first
        : null;
    final headerColor = primaryType != null
        ? PokemonTypeColors.forType(
            primaryType,
            isDark: Theme.of(context).brightness == Brightness.dark,
          )
        : Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: wideViewportAwareScaffoldColor(context),
      body: SafePageBody(
        child: ResponsiveContentFrame(
          expandHeight: true,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: PokemonDetailHeader(
                  primaryType: primaryType,
                  headerColor: headerColor,
                  isFavorite: isFavorite,
                  onBack: () => popOrGoHome(context),
                  onFavoriteTap: () => _toggleFavorite(context),
                  onShareTap: () => unawaited(
                    showPokemonShareSheet(
                      context,
                      pokemon: activePokemon,
                      onShared: null,
                    ),
                  ),
                  sprite: PokemonDetailHeroSprite(
                    pokemonId: widget.pokemonId,
                    pokemon: widget.pokemon,
                    onVariantChanged: (variant) =>
                        _onVariantChanged(variant.pokemonId),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: PokemonDetailIdentityCard(
                  displayName: activePokemon.displayName,
                  pokemonId: widget.pokemon.id,
                  types: activePokemon.types,
                  isLoadingForm: isLoadingForm,
                  trailing: HomeTutorialTarget(
                    step: HomeTutorialStepId.detailCry,
                    child: PokemonCryButton(
                      onPressed: () => unawaited(
                        ref
                            .read(pokemonCryPlayerProvider.notifier)
                            .playCry(
                              cryUrl: activePokemon.cryUrl,
                              legacyCryUrl: activePokemon.legacyCryUrl,
                              pokemonId: activePokemon.id,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                  child: PokemonDetailAboutSection(
                    pokemon: activePokemon,
                    flavorTextEntries: activeFlavorEntries,
                    abilitiesTitle: l10n.detailAbilitiesTitle,
                  ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: PokemonWeaknessSection(
                  types: activePokemon.types,
                  labels: TypeEffectivenessLabels(
                    title: l10n.pokemonDetailTypeEffectiveness,
                    quadWeak: l10n.pokemonDetailEffectivenessQuadWeak,
                    doubleWeak: l10n.pokemonDetailEffectivenessDoubleWeak,
                    halfResist: l10n.pokemonDetailEffectivenessHalfResist,
                    quarterResist: l10n.pokemonDetailEffectivenessQuarterResist,
                    immune: l10n.pokemonDetailEffectivenessImmune,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: _EvolutionSection(
                  pokemonId: widget.pokemonId,
                  evolution: widget.evolution,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
              SliverToBoxAdapter(
                child: PokemonStatsSection(
                  pokemon: activePokemon,
                  accentColor: headerColor,
                  labels: PokemonStatsLabels(
                    title: l10n.pokemonDetailStats,
                    totalLabel: l10n.pokemonStatsTotal,
                    viewBars: l10n.pokemonStatsViewBars,
                    viewRadar: l10n.pokemonStatsViewRadar,
                    levelBase: l10n.pokemonStatsLevelBase,
                    level50: l10n.pokemonStatsLevel50,
                    level100: l10n.pokemonStatsLevel100,
                    levelModeLabel: l10n.pokemonStatsLevelMode,
                    levelShortPrefix: l10n.pokemonStatsLevelPrefix,
                    assumptionsCaption: l10n.pokemonStatsAssumptions,
                    assumptionsTitle: l10n.pokemonStatsAssumptionsTitle,
                    assumptionsMinLabel: l10n.pokemonStatsAssumptionsMin,
                    assumptionsMaxLabel: l10n.pokemonStatsAssumptionsMax,
                    assumptionsNatureLabel: l10n.pokemonStatsAssumptionsNature,
                    hp: l10n.statHp,
                    attack: l10n.statAttack,
                    defense: l10n.statDefense,
                    specialAttack: l10n.statSpecialAttack,
                    specialDefense: l10n.statSpecialDefense,
                    speed: l10n.statSpeed,
                  ),
                ),
              ),
              if (activePokemon.moves.isNotEmpty) ...[
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                SliverToBoxAdapter(
                  child: PokemonMovesetSection(
                    key: ValueKey('moveset_${activePokemon.id}'),
                    moves: activePokemon.moves,
                    accentColor: headerColor,
                    onMoveTap: (slug) => unawaited(
                      context.push('/moves/${Uri.encodeComponent(slug)}'),
                    ),
                    labels: PokemonMovesetLabels(
                      title: l10n.movesetTitle,
                      allFilter: l10n.movesetFilterAll,
                      levelFilter: l10n.movesetFilterLevel,
                      machineFilter: l10n.movesetFilterMachine,
                      eggFilter: l10n.movesetFilterEgg,
                      tutorFilter: l10n.movesetFilterTutor,
                      zMoveFilter: l10n.movesetFilterZMove,
                      gMaxFilter: l10n.movesetFilterGMax,
                      otherFilter: l10n.movesetFilterOther,
                      levelBadgePrefix: l10n.movesetBadgeLevelPrefix,
                      machineBadge: l10n.movesetBadgeMachine,
                      eggBadge: l10n.movesetBadgeEgg,
                      tutorBadge: l10n.movesetBadgeTutor,
                      zMoveBadge: l10n.movesetBadgeZMove,
                      gMaxBadge: l10n.movesetBadgeGMax,
                      otherBadge: l10n.movesetBadgeOther,
                      powerLabel: l10n.movesetStatPower,
                      accuracyLabel: l10n.movesetStatAccuracy,
                      ppLabel: l10n.movesetStatPp,
                      physicalLabel: l10n.movesetDamagePhysical,
                      specialLabel: l10n.movesetDamageSpecial,
                      statusLabel: l10n.movesetDamageStatus,
                      showAllTemplate: l10n
                          .movesetShowAll(0)
                          .replaceAll('0', '{count}'),
                      showLessLabel: l10n.movesetShowLess,
                      searchHint: l10n.movesetSearchHint,
                      emptySearchMessage: l10n.movesetSearchEmpty,
                      sortByLevelLabel: l10n.movesetSortByLevel,
                      sortAlphaLabel: l10n.movesetSortAlpha,
                    ),
                  ),
                ),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleFavorite(BuildContext context) {
    if (!ref.read(authProvider).isAuthenticated) {
      unawaited(showLoginRequiredBottomSheet(context));
      return;
    }

    toggleAuthenticatedFavorite(
      ref,
      pokemonId: widget.pokemonId,
      context: context,
    );
  }
}

class const _EvolutionSection({
  required final int pokemonId,
  required final EvolutionChain evolution,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DetailSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.pokemonDetailEvolutions,
              style: DetailSurfaceCard.titleStyle(context),
            ),
            const SizedBox(height: 12),
            // Restore pre-card centering inside start-aligned section Column.
            Center(
              child: evolution.isSingleStage
                  ? Column(
                      children: [
                        EvolutionChainNodeCard(
                          node: evolution.root,
                          isCurrent: true,
                          isFinalStage: true,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.pokemonDetailNoEvolution,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    )
                  : EvolutionChainTree(
                      root: evolution.root,
                      currentSpeciesId: evolution.currentSpeciesId,
                      embedded: true,
                      triggerLabels: EvolutionTriggerLabels(
                        friendship: l10n.evolutionTriggerFriendship,
                        affection: l10n.evolutionTriggerAffection,
                        beautyTemplate: l10n.evolutionTriggerBeauty('{value}'),
                        knowsMoveTemplate: l10n.evolutionTriggerKnowsMove(
                          '{move}',
                        ),
                        knowsMoveTypeTemplate: l10n
                            .evolutionTriggerKnowsMoveType('{type}'),
                        tradeForTemplate: l10n.evolutionTriggerTradeFor(
                          '{species}',
                        ),
                        nearLocationTemplate: l10n.evolutionTriggerNearLocation(
                          '{location}',
                        ),
                        rain: l10n.evolutionTriggerRain,
                        turnUpsideDown: l10n.evolutionTriggerTurnUpsideDown,
                        female: l10n.evolutionTriggerFemale,
                        male: l10n.evolutionTriggerMale,
                        atkGtDef: l10n.evolutionTriggerAtkGtDef,
                        atkEqDef: l10n.evolutionTriggerAtkEqDef,
                        atkLtDef: l10n.evolutionTriggerAtkLtDef,
                        partySpeciesTemplate: l10n.evolutionTriggerPartySpecies(
                          '{species}',
                        ),
                        partyTypeTemplate: l10n.evolutionTriggerPartyType(
                          '{type}',
                        ),
                        atDusk: l10n.evolutionTriggerAtDusk,
                      ),
                      onNodeTap: (node) {
                        final targetId = node.pokemonId ?? node.speciesId;
                        if (targetId == null || targetId == pokemonId) return;
                        openPokemonDetail(
                          context,
                          PokemonDetailPreview(
                            id: targetId,
                            displayName: node.displayName,
                            spriteUrl: node.spriteUrl,
                            types: node.types,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
