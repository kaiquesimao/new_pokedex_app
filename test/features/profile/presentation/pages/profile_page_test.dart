import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/locale/app_locale.dart';
import 'package:pokedex_app/core/locale/legal_assets.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/profile/presentation/pages/account_page.dart';
import 'package:pokedex_app/features/profile/presentation/pages/help_page.dart';
import 'package:pokedex_app/features/profile/presentation/pages/privacy_policy_page.dart';
import 'package:pokedex_app/features/profile/presentation/pages/profile_page.dart';
import 'package:pokedex_app/features/profile/presentation/pages/terms_of_use_page.dart';
import 'package:pokedex_app/features/reviews/domain/app_review_service.dart';
import 'package:pokedex_app/features/reviews/presentation/providers/app_review_provider.dart';
import 'package:pokedex_app/features/whats_new/data/whats_new_changelog_loader.dart';
import 'package:pokedex_app/features/whats_new/presentation/providers/whats_new_provider.dart';
import 'package:pokedex_app/features/whats_new/presentation/widgets/whats_new_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_legal_documents_repository.dart';
import '../../../../helpers/firebase_test_overrides.dart';
import '../../../../helpers/l10n_test_helper.dart';
import '../../../../helpers/legal_test_overrides.dart';
import '../../../whats_new/support/memory_asset_bundle.dart';

void main() {
  testWidgets(
    'settings shows compact account card and navigates to account page',
    (tester) async {
      final router = GoRouter(
        initialLocation: '/profile',
        routes: [
          GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
          GoRoute(
            path: '/profile/account',
            builder: (_, _) => const AccountPage(),
          ),
        ],
      );

      await pumpLocalizedApp(
        tester,
        child: Router(
          routerDelegate: router.routerDelegate,
          routeInformationParser: router.routeInformationParser,
          routeInformationProvider: router.routeInformationProvider,
        ),
        overrides: [
          firebaseUnavailableOverride,
          authProvider.overrideWithBuild(
            (ref, notifier) => const AuthState(
              isInitialized: true,
              isAuthenticated: true,
              email: 'ash@pokemon.com',
              displayName: 'Ash',
            ),
          ),
        ],
      );

      expect(find.text('Minha conta'), findsOneWidget);
      expect(find.text('Ash'), findsOneWidget);
      expect(find.text('ash@pokemon.com'), findsOneWidget);
      expect(find.text('Sair'), findsNothing);
      expect(find.text('Excluir conta'), findsNothing);

      await tester.tap(find.text('Ash'));
      await tester.pumpAndSettle();

      expect(find.text('Senha'), findsOneWidget);
      expect(find.text('Sair'), findsOneWidget);
      expect(find.text('Excluir conta'), findsOneWidget);
    },
  );

  testWidgets('tapping version row opens version history modal', (
    tester,
  ) async {
    final json = jsonEncode({
      'releases': [
        {
          'version': '1.7.4',
          'versionCode': 37,
          'date': '2026-12-17',
          'notes': {
            'pt': ['Novo card Pokémon do dia.'],
            'en': ['New Pokémon of the day card.'],
          },
        },
        {
          'version': '1.6.0',
          'versionCode': 15,
          'date': '2026-09-25',
          'notes': {
            'pt': ['Minigame lançado.'],
            'en': ['Mini-game released.'],
          },
        },
      ],
    });

    await pumpLocalizedApp(
      tester,
      child: const ProfilePage(),
      overrides: [
        firebaseUnavailableOverride,
        canOfferPlayStoreProvider.overrideWithValue(true),
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
        whatsNewChangelogLoaderProvider.overrideWithValue(
          WhatsNewChangelogLoader(
            bundle: MemoryAssetBundle({whatsNewChangelogAssetPath: json}),
          ),
        ),
      ],
    );

    await tester.scrollUntilVisible(
      find.text('Versão'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Versão'));
    await tester.pumpAndSettle();

    final sheet = find.byType(WhatsNewSheet);
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('Histórico de versões')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: sheet,
        matching: find.text('Novo card Pokémon do dia.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Minigame lançado.')),
      findsNothing,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Jogar')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Avaliar o app')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Doar')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: sheet, matching: find.text('Fechar')),
      findsOneWidget,
    );
  });

  testWidgets('profile shows guest CTAs when unauthenticated', (tester) async {
    await pumpLocalizedApp(
      tester,
      child: const ProfilePage(),
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Criar conta'), findsOneWidget);
    expect(find.text('Sair'), findsNothing);
    expect(find.text('Excluir conta'), findsNothing);
    expect(find.text('Como funciona a exclusão de conta'), findsNothing);
  });

  testWidgets('profile terms link navigates to terms page', (tester) async {
    final router = GoRouter(
      initialLocation: '/profile',
      routes: [
        GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
        GoRoute(
          path: '/legal/terms',
          builder: (_, _) => const TermsOfUsePage(),
        ),
        GoRoute(
          path: '/legal/privacy',
          builder: (_, _) => const PrivacyPolicyPage(),
        ),
      ],
    );

    await pumpLocalizedApp(
      tester,
      child: Router(
        routerDelegate: router.routerDelegate,
        routeInformationParser: router.routeInformationParser,
        routeInformationProvider: router.routeInformationProvider,
      ),
      overrides: [
        ...legalRepositoryOverrides(
          FakeLegalDocumentsRepository({
            legalDocumentId(LegalDocument.terms, AppLocale.pt):
                '# Termos de Uso - PokeData\n\n'
                'não é desenvolvido, endossado ou afiliado',
          }),
        ),
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    await tester.scrollUntilVisible(
      find.text('Termos de uso'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Termos de uso'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('não é desenvolvido, endossado ou afiliado'),
      findsOneWidget,
    );
  });

  testWidgets('profile help link navigates to help page', (tester) async {
    final router = GoRouter(
      initialLocation: '/profile',
      routes: [
        GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
        GoRoute(path: '/profile/help', builder: (_, _) => const HelpPage()),
      ],
    );

    await pumpLocalizedApp(
      tester,
      child: Router(
        routerDelegate: router.routerDelegate,
        routeInformationParser: router.routeInformationParser,
        routeInformationProvider: router.routeInformationProvider,
      ),
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    await tester.scrollUntilVisible(
      find.text('Ajuda'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajuda'));
    await tester.pumpAndSettle();

    expect(find.text('Perguntas frequentes'), findsOneWidget);
    expect(find.text('Suporte'), findsOneWidget);
    expect(find.text('pokedata.app@gmail.com'), findsNothing);
  });

  testWidgets('profile privacy link navigates to privacy page', (tester) async {
    final router = GoRouter(
      initialLocation: '/profile',
      routes: [
        GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
        GoRoute(
          path: '/legal/privacy',
          builder: (_, _) => const PrivacyPolicyPage(),
        ),
      ],
    );

    await pumpLocalizedApp(
      tester,
      child: Router(
        routerDelegate: router.routerDelegate,
        routeInformationParser: router.routeInformationParser,
        routeInformationProvider: router.routeInformationProvider,
      ),
      overrides: [
        ...legalRepositoryOverrides(
          FakeLegalDocumentsRepository({
            legalDocumentId(LegalDocument.privacy, AppLocale.pt):
                '# Política de Privacidade - PokeData\n\n'
                'texto teste',
          }),
        ),
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    await tester.scrollUntilVisible(
      find.text('Política de privacidade'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Política de privacidade'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Política de Privacidade - PokeData'),
      findsOneWidget,
    );
  });

  testWidgets('profile shows voluntary Ko-fi support section', (tester) async {
    await pumpLocalizedApp(
      tester,
      child: const ProfilePage(),
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    await tester.scrollUntilVisible(
      find.text('Doar no Ko-fi'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Apoiar o projeto'), findsOneWidget);
    expect(find.text('Doar no Ko-fi'), findsOneWidget);
    expect(
      find.textContaining('sem anúncios e nada fica travado'),
      findsOneWidget,
    );
  });

  testWidgets('profile shows rate app row and opens review flow', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final reviewService = _FakeReviewService();

    await pumpLocalizedApp(
      tester,
      child: const ProfilePage(),
      overrides: [
        firebaseUnavailableOverride,
        canOfferPlayStoreProvider.overrideWithValue(true),
        sharedPreferencesProvider.overrideWithValue(prefs),
        appReviewServiceProvider.overrideWithValue(reviewService),
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    await tester.scrollUntilVisible(
      find.text('Avaliar o app'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Avaliar o app'));
    await tester.pumpAndSettle();

    expect(reviewService.settingsCalls, 1);
  });

  testWidgets('profile hides rate app row when Play Store is unavailable', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      child: const ProfilePage(),
      overrides: [
        firebaseUnavailableOverride,
        canOfferPlayStoreProvider.overrideWithValue(false),
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(isInitialized: true),
        ),
      ],
    );

    await tester.scrollUntilVisible(
      find.text('Sobre'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Avaliar o app'), findsNothing);
    expect(find.textContaining('Play Store'), findsNothing);
  });
}

class _FakeReviewService implements AppReviewService {
  int settingsCalls = 0;

  @override
  Future<bool> requestInAppReviewIfAvailable() async => false;

  @override
  Future<void> rateFromSettings() async {
    settingsCalls++;
  }
}
