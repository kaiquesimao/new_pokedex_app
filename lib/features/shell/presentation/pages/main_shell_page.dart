import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_host.dart';
import 'package:pokedex_app/features/offline_pack/presentation/providers/offline_pack_provider.dart';
import 'package:pokedex_app/features/shell/presentation/widgets/shell_tab_scope.dart';
import 'package:pokedex_app/features/whats_new/presentation/widgets/whats_new_host.dart';
import 'package:pokedex_app/shared/widgets/app_bottom_nav_bar.dart';
import 'package:pokedex_app/shared/widgets/responsive_content_frame.dart';
import 'package:pokedex_app/shared/widgets/wide_viewport_backdrop_provider.dart';

class const MainShellPage({
  required final StatefulNavigationShell navigationShell,
  super.key,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends ConsumerState<MainShellPage> {
  int? _lastTabIndex;

  @override
  Widget build(BuildContext context) {
    ref.watch(offlinePackProvider.select((s) => s.status));
    final tabIndex = widget.navigationShell.currentIndex;
    if (_lastTabIndex != null && _lastTabIndex != tabIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(wideViewportBackdropIndexProvider.notifier).advance();
      });
    }
    _lastTabIndex = tabIndex;

    return WhatsNewHost(
      child: HomeTutorialHost(
        navigationShell: widget.navigationShell,
        child: ShellTabScope(
          currentIndex: tabIndex,
          child: Scaffold(
            extendBody: true,
            backgroundColor: Colors.transparent,
            body: ResponsiveContentFrame(
              expandHeight: true,
              child: widget.navigationShell,
            ),
            bottomNavigationBar: ResponsiveContentFrame(
              child: AppBottomNavBar(
                currentIndex: tabIndex,
                onTap: (index) => widget.navigationShell.goBranch(
                  index,
                  initialLocation: index == tabIndex,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
