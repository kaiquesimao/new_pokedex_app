import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/providers/home_tutorial_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Root-level host that displays [HomeTutorialOverlay] above both the shell
/// and pushed full-screen routes (such as Pokémon detail).
class const HomeTutorialOverlayHost({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isActive = ref.watch(
      homeTutorialActiveStepProvider.select((step) => step != null),
    );
    if (!isActive) return const SizedBox.shrink();
    return const HomeTutorialOverlay();
  }
}

/// Spotlight overlay for the multi-screen app tutorial.
class const HomeTutorialOverlay({super.key}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<HomeTutorialOverlay> createState() =>
      _HomeTutorialOverlayState();
}

class _HomeTutorialOverlayState extends ConsumerState<HomeTutorialOverlay> {
  static const int _maxMeasureRetries = 12;
  static const Duration _measureRetryInterval = Duration(milliseconds: 100);

  Rect? _hole;
  Timer? _measureTimer;
  int _measureRetries = 0;
  bool _didEnsureVisibleForStep = false;
  int? _lastMeasuredStepIndex;
  Size? _lastScreenSize;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureHole());
  }

  @override
  void dispose() {
    _measureTimer?.cancel();
    super.dispose();
  }

  void _resetMeasureForStep({bool clearHole = true}) {
    _measureRetries = 0;
    _didEnsureVisibleForStep = false;
    if (clearHole && _hole != null && mounted) {
      setState(() => _hole = null);
    }
    _scheduleMeasure(delay: const Duration(milliseconds: 50));
  }

  void _scheduleMeasure({Duration delay = _measureRetryInterval}) {
    _measureTimer?.cancel();
    _measureTimer = Timer(delay, () {
      if (mounted) _measureHole();
    });
  }

  void _measureHole() {
    if (!mounted) return;
    final tutorial = ref.read(homeTutorialProvider);
    if (!tutorial.isActive) return;

    if (_lastMeasuredStepIndex != tutorial.stepIndex) {
      _lastMeasuredStepIndex = tutorial.stepIndex;
      _measureRetries = 0;
      _didEnsureVisibleForStep = false;
    }

    final media = MediaQuery.of(context);
    final key = ref.read(homeTutorialKeysProvider).keyFor(tutorial.currentStep);
    final result = _rectForKey(key, media.size, media.padding);

    if (result.didTriggerScroll) {
      _scheduleMeasure(delay: const Duration(milliseconds: 260));
      return;
    }

    if (result.rect != _hole) {
      setState(() => _hole = result.rect);
    }

    // Re-measure briefly while tab slides, route pushes, or async cards settle.
    if (_measureRetries < _maxMeasureRetries) {
      _measureRetries++;
      _scheduleMeasure();
    }
  }

  ({Rect? rect, bool didTriggerScroll}) _rectForKey(
    GlobalKey key,
    Size screenSize,
    EdgeInsets padding,
  ) {
    final ctx = key.currentContext;
    if (ctx == null) return (rect: null, didTriggerScroll: false);
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) {
      return (rect: null, didTriggerScroll: false);
    }
    if (box.size.width <= 0 || box.size.height <= 0) {
      return (rect: null, didTriggerScroll: false);
    }

    final topLeft = box.localToGlobal(Offset.zero);
    final rect = topLeft & box.size;

    final safeTop = padding.top;
    final safeBottom = screenSize.height - padding.bottom;
    final outsideSafeVertical = rect.top < safeTop || rect.bottom > safeBottom;

    if (outsideSafeVertical &&
        !_didEnsureVisibleForStep &&
        Scrollable.maybeOf(ctx) != null) {
      _didEnsureVisibleForStep = true;
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 220),
        alignment: 0.3,
      );
      return (rect: null, didTriggerScroll: true);
    }

    final completelyOffScreen =
        rect.bottom <= 0 ||
        rect.top >= screenSize.height ||
        rect.right <= 0 ||
        rect.left >= screenSize.width;
    if (completelyOffScreen) {
      return (rect: null, didTriggerScroll: false);
    }

    return (rect: rect, didTriggerScroll: false);
  }

  @override
  Widget build(BuildContext context) {
    final tutorial = ref.watch(homeTutorialProvider);
    if (!tutorial.isActive) return const SizedBox.shrink();

    ref.listen(homeTutorialProvider, (prev, next) {
      if (prev?.stepIndex != next.stepIndex ||
          prev?.isActive != next.isActive) {
        _resetMeasureForStep();
      }
    });

    final l10n = AppLocalizations.of(context);
    final media = MediaQuery.of(context);
    if (_lastScreenSize != null && _lastScreenSize != media.size) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _resetMeasureForStep(clearHole: false);
      });
    }
    _lastScreenSize = media.size;
    final step = tutorial.currentStep;
    final hole = _hole?.inflate(8);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final notifier = ref.read(homeTutorialProvider.notifier);
        if (!tutorial.isFirstStep) {
          notifier.previous();
        } else {
          unawaited(notifier.skip());
        }
      },
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SpotlightPainter(hole: hole),
                child: const SizedBox.expand(),
              ),
            ),
            // Absorb taps on the dimmed area so the tour stays intentional,
            // while Skip/Back/Next remain responsive.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),
            _TooltipCard(
              hole: hole,
              belowOffset: step == HomeTutorialStepId.detailCry ? 56 : 16,
              screenSize: media.size,
              padding: media.padding,
              title: step.title(l10n),
              body: step.body(l10n),
              stepLabel: l10n.homeTutorialStepLabel(
                tutorial.stepIndex + 1,
                HomeTutorialStepId.values.length,
              ),
              skipLabel: l10n.homeTutorialSkipButton,
              backLabel: l10n.homeTutorialBackButton,
              nextLabel: tutorial.isLastStep
                  ? l10n.homeTutorialDoneButton
                  : l10n.homeTutorialNextButton,
              showBack: !tutorial.isFirstStep,
              onSkip: () => unawaited(
                ref.read(homeTutorialProvider.notifier).skip(),
              ),
              onBack: ref.read(homeTutorialProvider.notifier).previous,
              onNext: () => unawaited(
                ref.read(homeTutorialProvider.notifier).next(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _TooltipCard({
  required final Rect? hole,
  required final double belowOffset,
  required final Size screenSize,
  required final EdgeInsets padding,
  required final String title,
  required final String body,
  required final String stepLabel,
  required final String skipLabel,
  required final String backLabel,
  required final String nextLabel,
  required final bool showBack,
  required final VoidCallback onSkip,
  required final VoidCallback onBack,
  required final VoidCallback onNext,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const cardMaxWidth = 340.0;
    const estimatedCardHeight = 196.0;
    const horizontal = 16.0;

    final minTop = padding.top + 8;
    final maxTop = (screenSize.height - padding.bottom - estimatedCardHeight - 8)
        .clamp(minTop, screenSize.height);

    final highlight = hole;
    final double rawTop;
    if (highlight == null) {
      rawTop = screenSize.height * 0.35;
    } else {
      final below = highlight.bottom + belowOffset;
      final above = highlight.top - estimatedCardHeight - 16;
      final fitsBelow =
          below + estimatedCardHeight < screenSize.height - padding.bottom - 8;
      final fitsAbove = above >= minTop;
      if (fitsBelow) {
        rawTop = below;
      } else if (fitsAbove) {
        rawTop = above;
      } else {
        rawTop = screenSize.height * 0.35;
      }
    }

    return Positioned(
      top: rawTop.clamp(minTop, maxTop),
      left: horizontal,
      right: horizontal,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: cardMaxWidth),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(16),
            color: theme.colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        stepLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: onSkip,
                        child: Text(skipLabel),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.72,
                      ),
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (showBack)
                        TextButton(
                          onPressed: onBack,
                          child: Text(backLabel),
                        ),
                      const Spacer(),
                      FilledButton(
                        onPressed: onNext,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColorsLight.primary,
                        ),
                        child: Text(nextLabel),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotlightPainter({required final Rect? hole}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final overlay = Path()..addRect(Offset.zero & size);
    final highlight = hole;
    if (highlight != null) {
      overlay
        ..addRRect(
          RRect.fromRectAndRadius(highlight, const Radius.circular(14)),
        )
        ..fillType = PathFillType.evenOdd;
    }

    canvas.drawPath(
      overlay,
      Paint()..color = Colors.black.withValues(alpha: 0.42),
    );

    if (highlight != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(highlight, const Radius.circular(14)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white.withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.hole != hole;
  }
}
