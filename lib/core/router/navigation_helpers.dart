import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Pops the current route when possible; otherwise navigates to [fallback] so
/// cold-start deep links always have a safe way back into the app.
void popOrGoHome(BuildContext context, {String fallback = '/pokedex'}) {
  if (context.canPop()) {
    context.pop();
    return;
  }
  context.go(fallback);
}
