import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/crash_reporting/sentry_context_sync.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/providers/theme_provider.dart';
import 'package:pokedex_app/core/router/app_navigator_key.dart';
import 'package:pokedex_app/core/router/app_router.dart';
import 'package:pokedex_app/core/support/web_install_banner.dart';
import 'package:pokedex_app/core/theme/app_scroll_behavior.dart';
import 'package:pokedex_app/core/theme/app_theme.dart';
import 'package:pokedex_app/features/app_update/presentation/widgets/app_update_host.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_session_effects_provider.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/widgets/home_tutorial_overlay.dart';
import 'package:pokedex_app/features/notifications/presentation/widgets/notification_lifecycle_host.dart';
import 'package:pokedex_app/l10n/app_localization_delegates.dart';
import 'package:pokedex_app/shared/widgets/offline_banner.dart';
import 'package:pokedex_app/shared/widgets/wide_viewport_backdrop.dart';

class const PokedexApp({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref
      ..watch(authSessionEffectsProvider)
      ..watch(sentryContextSyncProvider);
    final router = ref.watch(goRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'PokeData - Pokédex',
      scrollBehavior: const AppScrollBehavior(),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale.materialLocale,
      supportedLocales: AppLocale.supportedMaterialLocales,
      localizationsDelegates: appLocalizationDelegates,
      routerConfig: router,
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          const WideViewportBackdrop(),
          WideViewportTheme(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Column(
                  children: [
                    WebInstallBannerHost(navigatorKey: appRootNavigatorKey),
                    Expanded(child: AppOfflineShell(child: child)),
                  ],
                ),
                const HomeTutorialOverlayHost(),
              ],
            ),
          ),
          const AppUpdateHost(),
          const NotificationLifecycleHost(),
        ],
      ),
    );
  }
}
