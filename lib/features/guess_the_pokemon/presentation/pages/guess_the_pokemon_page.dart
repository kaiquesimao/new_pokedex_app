import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/support/support_prompt_controller.dart';
import 'package:pokedex_app/core/support/support_prompt_policy.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/guess_the_pokemon/data/models/game_api_models.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/game_result_view.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/game_round_view.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/game_start_view.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/providers/guess_the_pokemon_providers.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_bottom_nav_bar.dart';
import 'package:pokedex_app/shared/widgets/app_floating_header.dart';
import 'package:pokedex_app/shared/widgets/responsive_content_frame.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';

/// Hosts the guessing game and projects controller state into its current view.
class const GuessThePokemonPage({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(guessThePokemonControllerProvider);
    final controller = ref.read(guessThePokemonControllerProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final showAbandon =
        state.status == GuessThePokemonStatus.playing ||
        state.status == GuessThePokemonStatus.answering;

    // Support prompt (POK-41): only after a match finishes with at least 3
    // correct answers (never mid-game while the round timer is active), and
    // only if the shared daily cooldown allows.
    ref.listen<GuessThePokemonState>(guessThePokemonControllerProvider, (
      previous,
      next,
    ) {
      final gameJustFinished =
          next.status == GuessThePokemonStatus.finished &&
          (previous?.status == GuessThePokemonStatus.answering ||
              previous?.status == GuessThePokemonStatus.playing);
      if (!gameJustFinished) return;
      if (!SupportPromptPolicy.shouldPromptAfterGameFinished(
        finalScore: next.score,
      )) {
        return;
      }
      scheduleSupportPrompt(
        () => ref
            .read(supportPromptControllerProvider)
            .maybeAfterGameFinished(
              context,
              finalScore: next.score,
              canPresent: () =>
                  ref.read(guessThePokemonControllerProvider).status ==
                      GuessThePokemonStatus.finished &&
                  TickerMode.getValuesNotifier(context).value.enabled,
            ),
      );
    });

    return Scaffold(
      body: SafePageBody(
        bottom: false,
        child: ResponsiveContentFrame(
          expandHeight: true,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.only(
                    top: AppFloatingHeader.overlayHeight,
                    bottom: AppBottomNavBar.overlayHeight(context),
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey(_viewBucket(state.status)),
                      child: _buildView(context, ref, state),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AppFloatingHeader(
                  title: l10n.gameTitle,
                  showBackButton: false,
                  actions: showAbandon
                      ? [
                          IconButton(
                            tooltip: l10n.gameAbandonTooltip,
                            icon: const Icon(Icons.close),
                            onPressed: () =>
                                _confirmAbandon(context, controller),
                          ),
                        ]
                      : const [],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Groups statuses that share the same view so AnimatedSwitcher does not
  /// remount the round screen when an answer is selected.
  static String _viewBucket(GuessThePokemonStatus status) {
    return switch (status) {
      GuessThePokemonStatus.playing ||
      GuessThePokemonStatus.answering => 'round',
      GuessThePokemonStatus.finished ||
      GuessThePokemonStatus.ranking => 'result',
      GuessThePokemonStatus.idle => 'idle',
      GuessThePokemonStatus.loading => 'loading',
      GuessThePokemonStatus.error => 'error',
    };
  }

  Widget _buildView(
    BuildContext context,
    WidgetRef ref,
    GuessThePokemonState state,
  ) {
    final controller = ref.read(guessThePokemonControllerProvider.notifier);
    final isAuthenticated = ref.watch(authProvider).isAuthenticated;
    final l10n = AppLocalizations.of(context);

    return switch (state.status) {
      GuessThePokemonStatus.idle => GameStartView(
        onStart: controller.start,
        onLeaderboard: () => context.push('/leaderboard'),
      ),
      GuessThePokemonStatus.loading => Center(
        child: Semantics(
          label: l10n.gameLoading,
          child: const CircularProgressIndicator.adaptive(),
        ),
      ),
      GuessThePokemonStatus.playing ||
      GuessThePokemonStatus.answering => GameRoundView(
        localRound: state.localRound,
        remoteRound: state.remoteRound,
        score: state.score,
        isAnswering: state.status == GuessThePokemonStatus.answering,
        spriteReady: state.spriteReady,
        selectedOptionId: state.selectedOptionId,
        lastAnswerCorrect: state.lastAnswerCorrect,
        revealedPokemonName: state.revealedPokemonName,
        revealedSpriteUrl: state.revealedSpriteUrl,
        secondsRemaining: state.secondsRemaining,
        timedOut: state.timedOut,
        error: state.error,
        onRetry: controller.retryAnswer,
        onAnswer: controller.selectAnswer,
        onSpriteReady: controller.onSpriteReady,
      ),
      GuessThePokemonStatus.finished => GameResultView(
        score: state.score,
        bestScore: state.bestScore,
        canPublish: state.canPublish,
        publicationState: state.publicationState,
        onPlayAgain: controller.playAgain,
        onLeaderboard: () => context.push('/leaderboard'),
        onPublish: controller.retryPublication,
        localRound: state.localRound,
        remoteRound: state.remoteRound,
        revealedPokemonName: state.revealedPokemonName,
        revealedSpriteUrl: state.revealedSpriteUrl,
        lastAnswerCorrect: state.lastAnswerCorrect,
        timedOut: state.timedOut,
        isAuthenticated: isAuthenticated,
      ),
      GuessThePokemonStatus.error =>
        state.isRemote
            ? GameRoundView(
                localRound: state.localRound,
                remoteRound: state.remoteRound,
                score: state.score,
                spriteReady: state.spriteReady,
                selectedOptionId: state.selectedOptionId,
                lastAnswerCorrect: state.lastAnswerCorrect,
                revealedPokemonName: state.revealedPokemonName,
                revealedSpriteUrl: state.revealedSpriteUrl,
                error: state.error,
                onRetry: controller.retryAnswer,
                onAnswer: controller.selectAnswer,
                onSpriteReady: controller.onSpriteReady,
              )
            : GameStartView(
                errorMessage: isAuthenticated
                    ? l10n.gameOnlineStartError
                    : l10n.gameError,
                onStart: controller.start,
                onPlayOffline: isAuthenticated ? controller.startOffline : null,
                onLeaderboard: () => context.push('/leaderboard'),
              ),
      GuessThePokemonStatus.ranking => GameResultView(
        score: state.score,
        bestScore: state.bestScore,
        canPublish: false,
        publicationState: PublicationState.published,
        onPlayAgain: controller.playAgain,
        onLeaderboard: () => context.push('/leaderboard'),
      ),
    };
  }

  Future<void> _confirmAbandon(
    BuildContext context,
    GuessThePokemonController controller,
  ) async {
    final l10n = AppLocalizations.of(context);
    final shouldAbandon = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.gameAbandonTitle),
        content: Text(l10n.gameAbandonMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.gameKeepPlayingButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.gameAbandonButton),
          ),
        ],
      ),
    );
    if (shouldAbandon == true) controller.abandon();
  }
}
