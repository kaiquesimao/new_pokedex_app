import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/home_tutorial/domain/home_tutorial_step.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/providers/home_tutorial_provider.dart';

/// Registers [child] as the spotlight target for [step] only when active and
/// currently visible, avoiding duplicate [GlobalKey] attachments across stacked
/// routes or hidden shell branches.
class const HomeTutorialTarget({
  required final HomeTutorialStepId step,
  required final Widget child,
  super.key,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeStep = ref.watch(homeTutorialActiveStepProvider);
    final isVisible =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.of(context)?.isCurrent ?? true);
    if (activeStep != step || !isVisible) {
      return child;
    }

    final targetKey = ref.watch(homeTutorialKeysProvider).keyFor(step);
    return KeyedSubtree(key: targetKey, child: child);
  }
}
