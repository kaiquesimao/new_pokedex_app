import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/router/navigation_helpers.dart';
import 'package:pokedex_app/shared/widgets/app_bottom_nav_bar.dart'
    show AppBottomNavBar;
import 'package:pokedex_app/shared/widgets/responsive_content_frame.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';
import 'package:pokedex_app/shared/widgets/wide_viewport_backdrop.dart';

/// Floating rounded header bar matching [AppBottomNavBar] chrome.
class const AppFloatingHeader({
  required final String title,
  super.key,
  final Widget? leading,
  final bool showBackButton = true,
  final VoidCallback? onBack,
  final List<Widget> actions = const [],
}) extends StatelessWidget {
  static const double horizontalInset = 16;
  static const double topInset = 8;
  static const double bottomGap = 8;
  static const double barHeight = 56;
  static const double cornerRadius = 20;

  /// Total vertical space occupied by the header including top and bottom gaps.
  static double get overlayHeight => topInset + barHeight + bottomGap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveLeading =
        leading ??
        (showBackButton
            ? BackButton(onPressed: onBack ?? () => popOrGoHome(context))
            : null);
    final hasLeading = effectiveLeading != null;
    final hasActions = actions.isNotEmpty;
    final titleHorizontalPadding = hasLeading || hasActions
        ? math.max<double>(48, actions.length * 48)
        : 16.0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        horizontalInset,
        topInset,
        horizontalInset,
        bottomGap,
      ),
      child: Material(
        color: theme.colorScheme.surface,
        elevation: isDark ? 0 : 2,
        shadowColor: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
        borderRadius: BorderRadius.circular(cornerRadius),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: barHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: titleHorizontalPadding,
                ),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (effectiveLeading != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: effectiveLeading,
                ),
              if (hasActions)
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page scaffold pairing [AppFloatingHeader] with [ResponsiveContentFrame].
class const AppFloatingHeaderScaffold({
  required final String title,
  required final Widget body,
  super.key,
  final Widget? leading,
  final bool showBackButton = true,
  final VoidCallback? onBack,
  final List<Widget> actions = const [],
  final bool bottomSafeArea = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: wideViewportAwareScaffoldColor(context),
      body: SafePageBody(
        bottom: bottomSafeArea,
        child: ResponsiveContentFrame(
          expandHeight: true,
          child: Column(
            children: [
              AppFloatingHeader(
                title: title,
                leading: leading,
                showBackButton: showBackButton,
                onBack: onBack,
                actions: actions,
              ),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}
