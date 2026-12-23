import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/router/app_deep_links.dart';
import 'package:pokedex_app/core/router/auth_redirect.dart';
import 'package:pokedex_app/core/router/navigation_helpers.dart';
import 'package:pokedex_app/core/router/pending_deep_link_provider.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';

void main() {
  AuthState authenticated() => const AuthState(
    isInitialized: true,
    isAuthenticated: true,
    email: 'ash@pokemon.com',
    displayName: 'Ash',
  );

  const guest = AuthState(isInitialized: true);

  group('AppDeepLinks URI normalization', () {
    test('builds canonical pokemon URI and URL', () {
      expect(
        AppDeepLinks.pokemonUri(25).toString(),
        'https://pokedata.kaique.site/pokemon/25',
      );
      expect(
        AppDeepLinks.pokemonUrl(151),
        'https://pokedata.kaique.site/pokemon/151',
      );
    });

    test('normalizes valid https App Link URIs', () {
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/pokemon/25'),
        ),
        '/pokemon/25',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/pokemon/25/?utm_source=share'),
        ),
        '/pokemon/25',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/'),
        ),
        '/pokedex',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/#/legal/account-deletion'),
        ),
        '/legal/account-deletion',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/regions/Kanto'),
        ),
        '/regions/kanto',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/game'),
        ),
        '/game',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/leaderboard'),
        ),
        '/leaderboard',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/favorites'),
        ),
        '/favorites',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/profile/terms'),
        ),
        '/profile/terms',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/profile/privacy'),
        ),
        '/profile/privacy',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/support'),
        ),
        '/profile/about',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('https://pokedata.kaique.site/donate'),
        ),
        '/profile/about',
      );
    });

    test('normalizes valid pokedata custom scheme URIs', () {
      expect(
        AppDeepLinks.normalizeExternalUri(Uri.parse('pokedata://pokemon/25')),
        '/pokemon/25',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(Uri.parse('pokedata:///pokemon/25')),
        '/pokemon/25',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(Uri.parse('pokedata://game')),
        '/game',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(Uri.parse('pokedata://support')),
        '/profile/about',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(Uri.parse('pokedata://donate')),
        '/profile/about',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(
          Uri.parse('pokedata://regions/johto'),
        ),
        '/regions/johto',
      );
      expect(
        AppDeepLinks.normalizeExternalUri(Uri.parse('pokedata://leaderboard')),
        '/leaderboard',
      );
    });

    test('rejects invalid hosts, schemes, ports, paths, and pokemon IDs', () {
      final invalidUris = [
        'https://example.com/pokemon/25',
        'http://pokedata.kaique.site/pokemon/25',
        'https://pokedata.kaique.site:8443/pokemon/25',
        'https://pokedata.kaique.site/pokemon/abc',
        'https://pokedata.kaique.site/pokemon/0',
        'https://pokedata.kaique.site/pokemon/-5',
        'https://pokedata.kaique.site/pokemon/25/extra',
        'https://pokedata.kaique.site/non-existent',
        'pokedata://pokemon/abc',
        'pokedata://pokemon/0',
        'pokedata://unknown',
        'mailto:support@kaique.site',
      ];

      for (final raw in invalidUris) {
        expect(
          AppDeepLinks.normalizeExternalUri(Uri.parse(raw)),
          isNull,
          reason: 'Expected $raw to be rejected',
        );
      }
    });

    test('parsePokemonId validates positive integer strings only', () {
      expect(AppDeepLinks.parsePokemonId('1'), 1);
      expect(AppDeepLinks.parsePokemonId('25'), 25);
      expect(AppDeepLinks.parsePokemonId('0'), isNull);
      expect(AppDeepLinks.parsePokemonId('-1'), isNull);
      expect(AppDeepLinks.parsePokemonId('abc'), isNull);
      expect(AppDeepLinks.parsePokemonId('+25'), isNull);
      expect(AppDeepLinks.parsePokemonId(''), isNull);
      expect(AppDeepLinks.parsePokemonId(null), isNull);
    });
  });

  group('PendingDeepLinkNotifier', () {
    test('captures and consumes a pending deep link once', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(pendingDeepLinkProvider), isNull);

      container.read(pendingDeepLinkProvider.notifier).capture('/pokemon/25');
      expect(container.read(pendingDeepLinkProvider), '/pokemon/25');

      final consumed = container
          .read(pendingDeepLinkProvider.notifier)
          .consume();
      expect(consumed, '/pokemon/25');
      expect(container.read(pendingDeepLinkProvider), isNull);
    });
  });

  group('resolveAuthRedirect with deep links', () {
    test('isDeepLinkableRoute accepts valid routes and rejects invalid', () {
      expect(isDeepLinkableRoute('/pokemon/25'), isTrue);
      expect(isDeepLinkableRoute('/regions/kanto'), isTrue);
      expect(isDeepLinkableRoute('/support'), isTrue);
      expect(isDeepLinkableRoute('/donate'), isTrue);
      expect(isDeepLinkableRoute('/profile/account'), isTrue);

      expect(isDeepLinkableRoute('/onboarding'), isFalse);
      expect(isDeepLinkableRoute('/welcome'), isFalse);
      expect(isDeepLinkableRoute('/login'), isFalse);
      expect(isDeepLinkableRoute('/pokemon/abc'), isFalse);
      expect(isDeepLinkableRoute('/pokemon/0'), isFalse);
      expect(isDeepLinkableRoute('/unknown'), isFalse);
    });

    test('returning guest opens /pokemon/25 directly on cold start', () {
      expect(
        resolveAuthRedirect(
          auth: guest,
          onboardingCompleted: true,
          legalTermsAccepted: true,
          path: '/pokemon/25',
        ),
        isNull,
      );
    });

    test('returning guest can access /support and /donate aliases', () {
      expect(
        resolveAuthRedirect(
          auth: guest,
          onboardingCompleted: true,
          legalTermsAccepted: true,
          path: '/support',
        ),
        isNull,
      );
      expect(
        resolveAuthRedirect(
          auth: guest,
          onboardingCompleted: true,
          legalTermsAccepted: true,
          path: '/donate',
        ),
        isNull,
      );
    });

    test('new user on /pokemon/25 is diverted to /onboarding', () {
      expect(
        resolveAuthRedirect(
          auth: guest,
          onboardingCompleted: false,
          legalTermsAccepted: false,
          path: '/pokemon/25',
        ),
        '/onboarding',
      );
    });

    test(
      'pending guest-allowed deep link resumes after onboarding and terms',
      () {
        expect(
          resolveAuthRedirect(
            auth: guest,
            onboardingCompleted: true,
            legalTermsAccepted: true,
            path: '/onboarding',
            pendingDeepLink: '/pokemon/25',
          ),
          '/pokemon/25',
        );
        expect(
          resolveAuthRedirect(
            auth: guest,
            onboardingCompleted: true,
            legalTermsAccepted: true,
            path: '/welcome',
            pendingDeepLink: '/pokemon/25',
          ),
          '/pokemon/25',
        );
        expect(
          resolveAuthRedirect(
            auth: guest,
            onboardingCompleted: true,
            legalTermsAccepted: true,
            path: '/pokedex',
            pendingDeepLink: '/pokemon/25',
          ),
          '/pokemon/25',
        );
      },
    );

    test(
      'pending auth-only deep link waits for sign-in instead of looping guest',
      () {
        expect(
          resolveAuthRedirect(
            auth: guest,
            onboardingCompleted: true,
            legalTermsAccepted: true,
            path: '/welcome',
            pendingDeepLink: '/profile/account',
          ),
          isNull,
        );
        expect(
          resolveAuthRedirect(
            auth: authenticated(),
            onboardingCompleted: true,
            legalTermsAccepted: true,
            path: '/welcome',
            pendingDeepLink: '/profile/account',
          ),
          '/profile/account',
        );
      },
    );
  });

  group('GoRouter deep link flows', () {
    GoRouter buildTestRouter({
      required ProviderContainer container,
      required AuthState Function() readAuth,
      required bool Function() readOnboarding,
      required bool Function() readLegal,
      required String initialLocation,
    }) {
      return GoRouter(
        initialLocation: initialLocation,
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

          final pending = container.read(pendingDeepLinkProvider);
          final target = resolveAuthRedirect(
            auth: readAuth(),
            onboardingCompleted: readOnboarding(),
            legalTermsAccepted: readLegal(),
            path: effectivePath,
            pendingDeepLink: pending,
          );

          final notifier = container.read(pendingDeepLinkProvider.notifier);
          if ((target == '/onboarding' || target == '/welcome') &&
              effectivePath != '/' &&
              isDeepLinkableRoute(effectivePath)) {
            final normalizedToSave =
                AppDeepLinks.normalizePath(effectivePath) ?? effectivePath;
            if (pending != normalizedToSave) {
              unawaited(
                Future.microtask(() => notifier.capture(normalizedToSave)),
              );
            }
            return target;
          }
          if (target != null) return target;
          if (pending != null &&
              (effectivePath == pending ||
                  AppDeepLinks.normalizePath(effectivePath) == pending)) {
            unawaited(Future.microtask(notifier.consume));
          }
          if (isCustomScheme) return effectivePath;
          return null;
        },
        onException: (context, state, router) => router.go('/pokedex'),
        routes: [
          GoRoute(path: '/', redirect: (_, _) => '/pokedex'),
          GoRoute(path: '/support', redirect: (_, _) => '/profile/about'),
          GoRoute(path: '/donate', redirect: (_, _) => '/profile/about'),
          GoRoute(
            path: '/onboarding',
            builder: (_, _) => const Scaffold(body: Text('Onboarding')),
          ),
          GoRoute(
            path: '/welcome',
            builder: (_, _) => const Scaffold(body: Text('Welcome')),
          ),
          GoRoute(
            path: '/pokedex',
            builder: (_, _) => const Scaffold(body: Text('Pokedex')),
          ),
          GoRoute(
            path: '/profile/about',
            builder: (_, _) => const Scaffold(body: Text('About')),
          ),
          GoRoute(
            path: '/pokemon/:id',
            redirect: (_, state) =>
                AppDeepLinks.parsePokemonId(state.pathParameters['id']) == null
                ? '/pokedex'
                : null,
            builder: (_, state) => Scaffold(
              body: Text('Pokemon ${state.pathParameters['id']}'),
            ),
          ),
        ],
      );
    }

    testWidgets(
      'new user cold-start deep link captures, completes onboarding, and resumes',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        var onboardingDone = false;
        var legalAccepted = false;
        final router = buildTestRouter(
          container: container,
          readAuth: () => guest,
          readOnboarding: () => onboardingDone,
          readLegal: () => legalAccepted,
          initialLocation: '/pokemon/25',
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();

        expect(find.text('Onboarding'), findsOneWidget);
        expect(container.read(pendingDeepLinkProvider), '/pokemon/25');

        onboardingDone = true;
        legalAccepted = true;
        router.go('/welcome');
        await tester.pumpAndSettle();

        expect(find.text('Pokemon 25'), findsOneWidget);
        expect(container.read(pendingDeepLinkProvider), isNull);
      },
    );

    testWidgets(
      'warm navigation handles valid custom scheme and invalid pokemon IDs',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final router = buildTestRouter(
          container: container,
          readAuth: authenticated,
          readOnboarding: () => true,
          readLegal: () => true,
          initialLocation: '/pokedex',
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(MaterialApp.router(routerConfig: router));
        await tester.pumpAndSettle();
        expect(find.text('Pokedex'), findsOneWidget);

        router.go('pokedata://pokemon/150');
        await tester.pumpAndSettle();
        expect(find.text('Pokemon 150'), findsOneWidget);

        router.go('/pokemon/abc');
        await tester.pumpAndSettle();
        expect(find.text('Pokedex'), findsOneWidget);

        router.go('/pokemon/0');
        await tester.pumpAndSettle();
        expect(find.text('Pokedex'), findsOneWidget);

        router.go('/support');
        await tester.pumpAndSettle();
        expect(find.text('About'), findsOneWidget);

        router.go('/donate');
        await tester.pumpAndSettle();
        expect(find.text('About'), findsOneWidget);
      },
    );
  });

  group('popOrGoHome', () {
    testWidgets('navigates to /pokedex when canPop is false', (tester) async {
      final router = GoRouter(
        initialLocation: '/pokemon/25',
        routes: [
          GoRoute(
            path: '/pokedex',
            builder: (_, _) => const Scaffold(body: Text('Pokedex Home')),
          ),
          GoRoute(
            path: '/pokemon/:id',
            builder: (context, state) => Scaffold(
              appBar: AppBar(
                leading: BackButton(onPressed: () => popOrGoHome(context)),
              ),
              body: Text('Pokemon ${state.pathParameters['id']}'),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.text('Pokemon 25'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Pokedex Home'), findsOneWidget);
    });

    testWidgets('pops back to previous route when canPop is true', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/regions',
        routes: [
          GoRoute(
            path: '/pokedex',
            builder: (_, _) => const Scaffold(body: Text('Pokedex Home')),
          ),
          GoRoute(
            path: '/regions',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () => context.push('/pokemon/25'),
                child: const Text('Open Pikachu'),
              ),
            ),
          ),
          GoRoute(
            path: '/pokemon/:id',
            builder: (context, state) => Scaffold(
              appBar: AppBar(
                leading: BackButton(onPressed: () => popOrGoHome(context)),
              ),
              body: Text('Pokemon ${state.pathParameters['id']}'),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Pikachu'));
      await tester.pumpAndSettle();
      expect(find.text('Pokemon 25'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Open Pikachu'), findsOneWidget);
      expect(find.text('Pokedex Home'), findsNothing);
    });
  });
}
