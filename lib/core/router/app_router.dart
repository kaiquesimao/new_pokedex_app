import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/router/app_deep_links.dart';
import 'package:pokedex_app/core/router/app_initial_location_provider.dart';
import 'package:pokedex_app/core/router/app_navigator_key.dart';
import 'package:pokedex_app/core/router/auth_redirect.dart';
import 'package:pokedex_app/core/router/deferred_page.dart';
import 'package:pokedex_app/core/router/page_transitions.dart';
import 'package:pokedex_app/core/router/pending_deep_link_provider.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/pages/auth_welcome_page.dart';
import 'package:pokedex_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:pokedex_app/features/auth/presentation/pages/login_email_page.dart';
import 'package:pokedex_app/features/auth/presentation/pages/login_page.dart';
import 'package:pokedex_app/features/auth/presentation/pages/login_success_page.dart';
import 'package:pokedex_app/features/auth/presentation/pages/register_email_page.dart';
import 'package:pokedex_app/features/auth/presentation/pages/register_page.dart';
import 'package:pokedex_app/features/auth/presentation/pages/register_success_page.dart';
import 'package:pokedex_app/features/auth/presentation/pages/verify_email_page.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/favorites/presentation/pages/favorites_page.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/guess_the_pokemon_page.dart';
import 'package:pokedex_app/features/guess_the_pokemon/presentation/pages/leaderboard_page.dart';
import 'package:pokedex_app/features/legal/presentation/providers/legal_acceptance_provider.dart';
import 'package:pokedex_app/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:pokedex_app/features/onboarding/presentation/providers/onboarding_provider.dart';
import 'package:pokedex_app/features/pokemon/presentation/pages/ability_pokemon_list_page.dart';
import 'package:pokedex_app/features/pokemon/presentation/pages/pokemon_detail_route.dart';
import 'package:pokedex_app/features/pokemon/presentation/pages/pokemon_list_page.dart';
import 'package:pokedex_app/features/pokemon/presentation/pokemon_detail_preview.dart';
import 'package:pokedex_app/features/profile/presentation/pages/profile_extra_pages.dart'
    deferred as profile_extras;
import 'package:pokedex_app/features/profile/presentation/pages/profile_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/abilities_dex_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/item_detail_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/items_dex_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/move_detail_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/pages/moves_dex_page.dart';
import 'package:pokedex_app/features/reference_dex/presentation/widgets/reference_dex_quick_chips.dart';
import 'package:pokedex_app/features/regions/presentation/pages/regional_pokedex_page.dart';
import 'package:pokedex_app/features/regions/presentation/pages/regions_page.dart';
import 'package:pokedex_app/features/shell/presentation/pages/main_shell_page.dart';
import 'package:pokedex_app/features/shell/presentation/widgets/animated_branch_container.dart';
import 'package:pokedex_app/features/shell/presentation/widgets/shell_tab_scope.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// Notifies GoRouter when auth-related state changes so redirect re-runs.
class GoRouterRefreshNotifier extends ChangeNotifier {
  void notifyRouter() => notifyListeners();
}

final goRouterRefreshNotifierProvider = Provider<GoRouterRefreshNotifier>((
  ref,
) {
  final notifier = GoRouterRefreshNotifier();
  ref
    ..listen<AuthState>(authProvider, (_, _) => notifier.notifyRouter())
    ..listen<bool>(onboardingProvider, (_, _) => notifier.notifyRouter())
    ..listen<bool>(legalAcceptanceProvider, (_, _) => notifier.notifyRouter())
    ..onDispose(notifier.dispose);
  return notifier;
});

final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ref.watch(goRouterRefreshNotifierProvider);

  final router = GoRouter(
    navigatorKey: appRootNavigatorKey,
    observers: [SentryNavigatorObserver()],
    initialLocation: ref.watch(appInitialLocationProvider),
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final uri = state.uri;
      final isCustomScheme = uri.scheme == AppDeepLinks.customScheme;
      final isExternalHttp =
          uri.hasScheme && (uri.scheme == 'https' || uri.scheme == 'http');
      final normalizedExternal = (isCustomScheme || isExternalHttp)
          ? AppDeepLinks.normalizeExternalUri(uri)
          : null;

      final effectivePath = isCustomScheme
          ? (normalizedExternal ?? '/pokedex')
          : (normalizedExternal ?? uri.path);

      final pendingDeepLink = ref.read(pendingDeepLinkProvider);
      final target = resolveAuthRedirect(
        auth: ref.read(authProvider),
        onboardingCompleted: ref.read(onboardingProvider),
        legalTermsAccepted: ref.read(legalAcceptanceProvider),
        path: effectivePath,
        pendingDeepLink: pendingDeepLink,
      );

      final notifier = ref.read(pendingDeepLinkProvider.notifier);

      if ((target == '/onboarding' || target == '/welcome') &&
          effectivePath != '/' &&
          isDeepLinkableRoute(effectivePath)) {
        final normalizedToSave =
            AppDeepLinks.normalizePath(effectivePath) ?? effectivePath;
        if (pendingDeepLink != normalizedToSave) {
          unawaited(
            Future.microtask(() {
              if (!ref.mounted) return;
              notifier.capture(normalizedToSave);
            }),
          );
        }
        return target;
      }

      if (target != null) {
        return target;
      }

      if (pendingDeepLink != null &&
          (effectivePath == pendingDeepLink ||
              AppDeepLinks.normalizePath(effectivePath) == pendingDeepLink)) {
        unawaited(
          Future.microtask(() {
            if (!ref.mounted) return;
            notifier.consume();
          }),
        );
      }

      if (isCustomScheme) {
        return effectivePath;
      }

      return null;
    },
    onException: (context, state, router) => router.go('/pokedex'),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/pokedex'),

      GoRoute(
        path: '/support',
        parentNavigatorKey: appRootNavigatorKey,
        redirect: (_, _) => '/profile/about',
      ),

      GoRoute(
        path: '/donate',
        parentNavigatorKey: appRootNavigatorKey,
        redirect: (_, _) => '/profile/about',
      ),

      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),

      GoRoute(path: '/welcome', builder: (_, _) => const AuthWelcomePage()),

      GoRoute(path: '/login', builder: (_, _) => const LoginPage()),

      GoRoute(path: '/login/email', builder: (_, _) => const LoginEmailPage()),

      GoRoute(
        path: '/login/success',

        builder: (_, _) => const LoginSuccessPage(),
      ),

      GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),

      GoRoute(
        path: '/register/email',

        builder: (_, _) => const RegisterEmailPage(),
      ),

      GoRoute(
        path: '/register/verify-email',

        builder: (_, _) => const VerifyEmailPage(),
      ),

      GoRoute(
        path: '/register/success',

        builder: (_, _) => const RegisterSuccessPage(),
      ),

      GoRoute(
        path: '/forgot-password',

        builder: (_, _) => const ForgotPasswordPage(),
      ),

      GoRoute(
        path: '/profile/account',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.AccountPage(),
        ),
      ),

      GoRoute(
        path: '/profile/change-password',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.ChangePasswordPage(),
        ),
      ),

      GoRoute(
        path: '/leaderboard',
        parentNavigatorKey: appRootNavigatorKey,
        builder: (_, _) => const LeaderboardPage(),
      ),

      GoRoute(
        path: '/profile/edit-name',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.EditNamePage(),
        ),
      ),

      GoRoute(
        path: '/profile/change-email',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.ChangeEmailPage(),
        ),
      ),

      GoRoute(
        path: '/profile/terms',

        parentNavigatorKey: appRootNavigatorKey,

        redirect: (_, _) => '/legal/terms',
      ),

      GoRoute(
        path: '/profile/privacy',

        parentNavigatorKey: appRootNavigatorKey,

        redirect: (_, _) => '/legal/privacy',
      ),

      GoRoute(
        path: '/legal/terms',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.TermsOfUsePage(),
        ),
      ),

      GoRoute(
        path: '/legal/privacy',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.PrivacyPolicyPage(),
        ),
      ),

      GoRoute(
        path: '/legal/account-deletion',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.AccountDeletionPage(),
        ),
      ),

      GoRoute(
        path: '/profile/about',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.AboutPage(),
        ),
      ),

      GoRoute(
        path: '/profile/help',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.HelpPage(),
        ),
      ),

      GoRoute(
        path: '/profile/help/report-bug',

        parentNavigatorKey: appRootNavigatorKey,

        builder: (_, _) => DeferredPage(
          library: profile_extras.loadLibrary(),
          builder: (_) => profile_extras.BugReportPage(),
        ),
      ),

      GoRoute(
        path: '/abilities',
        parentNavigatorKey: appRootNavigatorKey,
        builder: (context, state) => AbilitiesDexPage(
          labels: _referenceDexLabels(AppLocalizations.of(context)),
          initialQuery: state.uri.queryParameters['q'] ?? '',
        ),
      ),

      GoRoute(
        path: '/abilities/:slug',
        parentNavigatorKey: appRootNavigatorKey,
        builder: (context, state) {
          final slug = state.pathParameters['slug']!.toLowerCase();
          final l10n = AppLocalizations.of(context);
          return AbilityPokemonListPage(
            abilitySlug: slug,
            labels: AbilityPokemonListLabels(
              effectTitle: l10n.abilityEffectTitle,
              hiddenBadge: l10n.abilityHiddenBadge,
              pokemonCountTemplate: l10n
                  .abilityPokemonCount(0)
                  .replaceAll('0', '{count}'),
              loadMore: l10n.abilityLoadMore,
              emptyMessage: l10n.abilityEmptyPokemonList,
              showMore: l10n.abilityShowMore,
              showLess: l10n.abilityShowLess,
            ),
          );
        },
      ),

      GoRoute(
        path: '/moves',
        parentNavigatorKey: appRootNavigatorKey,
        builder: (context, state) => MovesDexPage(
          labels: _referenceDexLabels(AppLocalizations.of(context)),
          initialQuery: state.uri.queryParameters['q'] ?? '',
        ),
      ),

      GoRoute(
        path: '/moves/:slug',
        parentNavigatorKey: appRootNavigatorKey,
        builder: (context, state) => MoveDetailPage(
          moveSlug: state.pathParameters['slug']!.toLowerCase(),
          labels: _referenceDexLabels(AppLocalizations.of(context)),
        ),
      ),

      GoRoute(
        path: '/items',
        parentNavigatorKey: appRootNavigatorKey,
        builder: (context, state) => ItemsDexPage(
          labels: _referenceDexLabels(AppLocalizations.of(context)),
          initialQuery: state.uri.queryParameters['q'] ?? '',
        ),
      ),

      GoRoute(
        path: '/items/:slug',
        parentNavigatorKey: appRootNavigatorKey,
        builder: (context, state) => ItemDetailPage(
          itemSlug: state.pathParameters['slug']!.toLowerCase(),
          labels: _referenceDexLabels(AppLocalizations.of(context)),
        ),
      ),

      GoRoute(
        path: '/pokemon/:id',

        parentNavigatorKey: appRootNavigatorKey,

        redirect: (_, state) {
          final id = AppDeepLinks.parsePokemonId(state.pathParameters['id']);
          return id == null ? '/pokedex' : null;
        },

        pageBuilder: (context, state) {
          final id = AppDeepLinks.parsePokemonId(state.pathParameters['id'])!;
          final preview = PokemonDetailPreview.fromExtra(state.extra, id);

          return CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: routeTransitionDuration,
            reverseTransitionDuration: routeTransitionDuration,
            child: PokemonDetailRoute(pokemonId: id, preview: preview),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return DetailPageTransition(
                    animation: animation,
                    child: child,
                  );
                },
          );
        },
      ),

      StatefulShellRoute(
        pageBuilder: (context, state, navigationShell) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: routeTransitionDuration,
            reverseTransitionDuration: routeTransitionDuration,
            child: MainShellPage(navigationShell: navigationShell),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return ShellExitTransition(
                    secondaryAnimation: secondaryAnimation,
                    child: child,
                  );
                },
          );
        },
        navigatorContainerBuilder: (_, navigationShell, children) {
          return AnimatedBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        branches: [
          StatefulShellBranch(
            observers: [SentryNavigatorObserver()],
            routes: [
              GoRoute(
                path: '/pokedex',
                builder: (_, _) => const PokemonListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [SentryNavigatorObserver()],
            routes: [
              GoRoute(
                path: '/regions',
                builder: (_, _) =>
                    const LazyShellTab(tabIndex: 1, child: RegionsPage()),
                routes: [
                  GoRoute(
                    path: ':name',
                    parentNavigatorKey: appRootNavigatorKey,
                    builder: (_, state) {
                      final name = state.pathParameters['name']!;
                      return RegionalPokedexPage(regionName: name);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [SentryNavigatorObserver()],
            routes: [
              GoRoute(
                path: '/game',
                builder: (_, _) => const LazyShellTab(
                  tabIndex: 2,
                  child: GuessThePokemonPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [SentryNavigatorObserver()],
            routes: [
              GoRoute(
                path: '/favorites',
                builder: (_, _) =>
                    const LazyShellTab(tabIndex: 3, child: FavoritesPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            observers: [SentryNavigatorObserver()],
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) =>
                    const LazyShellTab(tabIndex: 4, child: ProfilePage()),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});

ReferenceDexLabels _referenceDexLabels(AppLocalizations l10n) {
  return ReferenceDexLabels(
    movesTitle: l10n.referenceDexMovesTitle,
    itemsTitle: l10n.referenceDexItemsTitle,
    abilitiesTitle: l10n.referenceDexAbilitiesTitle,
    searchMovesHint: l10n.referenceDexSearchMovesHint,
    searchItemsHint: l10n.referenceDexSearchItemsHint,
    searchAbilitiesHint: l10n.referenceDexSearchAbilitiesHint,
    emptySearchMessage: l10n.referenceDexEmptySearchMessage,
    emptyListMessage: l10n.referenceDexEmptyListMessage,
    effectTitle: l10n.referenceDexEffectTitle,
    powerLabel: l10n.referenceDexPowerLabel,
    accuracyLabel: l10n.referenceDexAccuracyLabel,
    ppLabel: l10n.referenceDexPpLabel,
    priorityLabel: l10n.referenceDexPriorityLabel,
    physicalLabel: l10n.referenceDexPhysicalLabel,
    specialLabel: l10n.referenceDexSpecialLabel,
    statusLabel: l10n.referenceDexStatusLabel,
    learnedByTitle: l10n.referenceDexLearnedByTitle,
    heldByTitle: l10n.referenceDexHeldByTitle,
    costLabel: l10n.referenceDexCostLabel,
    categoryLabel: l10n.referenceDexCategoryLabel,
    freeLabel: l10n.referenceDexFreeLabel,
    noPokemonMessage: l10n.referenceDexNoPokemonMessage,
    showMoreLabel: l10n.referenceDexShowMoreLabel,
    showLessLabel: l10n.referenceDexShowLessLabel,
  );
}
