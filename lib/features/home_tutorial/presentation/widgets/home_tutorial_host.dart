import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/constants/pokemon_sprite_urls.dart';
import 'package:pokedex_app/core/constants/pokemon_types.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/providers/home_tutorial_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/pokemon/presentation/providers/pokemon_list_provider.dart';

/// Wraps the main shell, auto-starts the tutorial once, and synchronizes shell
/// branches / the detail route as the user moves through tutorial steps.
class const HomeTutorialHost({
  required final Widget child,
  final StatefulNavigationShell? navigationShell,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<HomeTutorialHost> createState() => _HomeTutorialHostState();
}

class _HomeTutorialHostState extends ConsumerState<HomeTutorialHost> {
  Timer? _autoStartTimer;
  var _didScheduleAutoStart = false;
  var _detailPushedByTutorial = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final current = ref.read(homeTutorialProvider);
      if (current.isActive) {
        _syncNavigationForStep(current.currentStep);
      } else {
        _scheduleAutoStart();
      }
    });
  }

  @override
  void dispose() {
    _autoStartTimer?.cancel();
    super.dispose();
  }

  void _scheduleAutoStart() {
    if (_didScheduleAutoStart || !mounted) return;
    _didScheduleAutoStart = true;

    // Wait for list header / nav layout before measuring targets.
    _autoStartTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      ref.read(homeTutorialProvider.notifier).tryAutoStart();
    });
  }

  void _syncNavigationForStep(HomeTutorialStepId step) {
    if (!mounted) return;
    final shell = widget.navigationShell;

    if (step.requiresDetailRoute) {
      if (shell != null && shell.currentIndex != 0) {
        shell.goBranch(0);
      }
      if (!_detailPushedByTutorial) {
        _detailPushedByTutorial = true;
        final first = ref.read(pokemonListProvider).items.firstOrNull;
        final preview = first != null
            ? PokemonDetailPreview(
                id: first.id,
                displayName: first.displayName,
                spriteUrl: first.spriteUrl,
                types: first.types,
              )
            : PokemonDetailPreview(
                id: 25,
                displayName: 'Pikachu',
                spriteUrl: PokemonSpriteUrls.homeSpriteForId(25),
                types: const [PokemonType.electric],
              );

        unawaited(
          GoRouter.of(
            context,
          ).push('/pokemon/${preview.id}', extra: preview).whenComplete(() {
            _detailPushedByTutorial = false;
          }),
        );
      }
      return;
    }

    if (_detailPushedByTutorial) {
      _detailPushedByTutorial = false;
      final router = GoRouter.of(context);
      if (router.canPop()) {
        router.pop();
      }
    }

    if (shell != null && shell.currentIndex != step.shellBranchIndex) {
      shell.goBranch(step.shellBranchIndex);
    }
  }

  void _cleanupAfterTutorial() {
    if (!mounted) return;
    if (_detailPushedByTutorial) {
      _detailPushedByTutorial = false;
      final router = GoRouter.of(context);
      if (router.canPop()) {
        router.pop();
      }
    }
    final shell = widget.navigationShell;
    if (shell != null && shell.currentIndex != 0) {
      shell.goBranch(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep keys alive for the shell lifetime.
    ref
      ..watch(homeTutorialKeysProvider)
      ..listen<HomeTutorialState>(homeTutorialProvider, (prev, next) {
        if (next.isActive) {
          if (prev?.isActive != true || prev?.stepIndex != next.stepIndex) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _syncNavigationForStep(next.currentStep);
            });
          }
          return;
        }
        if (prev?.isActive == true && !next.isActive) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _cleanupAfterTutorial();
          });
        }
      });

    return widget.child;
  }
}
