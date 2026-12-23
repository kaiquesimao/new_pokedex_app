import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/profile/presentation/pages/account_page.dart';

import '../../../../helpers/firebase_test_overrides.dart';
import '../../../../helpers/l10n_test_helper.dart';

void main() {
  testWidgets(
    'account page shows credentials, logout, and delete actions for email user',
    (tester) async {
      await pumpLocalizedApp(
        tester,
        child: const AccountPage(),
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
      expect(find.text('Senha'), findsOneWidget);
      expect(find.text('Você entrou como Ash'), findsOneWidget);
      expect(find.text('Sair'), findsOneWidget);
      expect(find.text('Excluir conta'), findsOneWidget);
      expect(find.text('Como funciona a exclusão de conta'), findsOneWidget);
    },
  );

  testWidgets('account page hides password row and shows note for social user', (
    tester,
  ) async {
    await pumpLocalizedApp(
      tester,
      child: const AccountPage(),
      overrides: [
        firebaseUnavailableOverride,
        authProvider.overrideWithBuild(
          (ref, notifier) => const AuthState(
            isInitialized: true,
            isAuthenticated: true,
            email: 'ash@gmail.com',
            displayName: 'Ash',
            canEditCredentials: false,
          ),
        ),
      ],
    );

    expect(find.text('Ash'), findsOneWidget);
    expect(find.text('ash@gmail.com'), findsOneWidget);
    expect(find.text('Senha'), findsNothing);
    expect(
      find.text(
        'Contas Google ou Apple não permitem alterar senha, e-mail ou nome por aqui.',
      ),
      findsOneWidget,
    );
  });
}
