import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/widgets/social_auth_actions.dart';
import 'package:pokedex_app/features/legal/presentation/providers/legal_acceptance_provider.dart';

import '../../../../helpers/firebase_test_overrides.dart';
import '../../../../helpers/l10n_test_helper.dart';

class _FakeSocialAuthNotifier extends AuthNotifier {
  new(this._signInCompleter);

  final Completer<void> _signInCompleter;

  @override
  bool get usesFirebase => true;

  @override
  AuthState build() => const AuthState(isInitialized: true);

  @override
  Future<void> signInWithGoogle() => _signInCompleter.future;
}

class _SocialSignInTrigger extends ConsumerWidget {
  const new({required this.onStarted});

  final VoidCallback onStarted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: ElevatedButton(
        onPressed: () {
          onStarted();
          unawaited(handleGoogleSignIn(context, ref));
        },
        child: const Text('Google Sign-In'),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'does not throw StateError when widget unmounts during social sign-in',
    (tester) async {
      final signInCompleter = Completer<void>();
      final showTrigger = ValueNotifier<bool>(true);
      addTearDown(showTrigger.dispose);

      // Keep loading provider alive across trigger unmount like LoginPage/App does.
      late ProviderContainer rootContainer;

      await pumpLocalizedApp(
        tester,
        child: ValueListenableBuilder<bool>(
          valueListenable: showTrigger,
          builder: (context, visible, _) {
            if (!visible) return const SizedBox.shrink();
            return _SocialSignInTrigger(
              onStarted: () => rootContainer = ProviderScope.containerOf(context),
            );
          },
        ),
        overrides: [
          firebaseUnavailableOverride,
          legalAcceptanceProvider.overrideWithBuild((_, _) => true),
          authProvider.overrideWith(() => _FakeSocialAuthNotifier(signInCompleter)),
        ],
      );

      await tester.tap(find.text('Google Sign-In'));
      await tester.pump();

      expect(rootContainer.read(socialSignInLoadingProvider), isTrue);

      // Simulate GoRouter navigating away while signInWithGoogle() is in flight.
      showTrigger.value = false;
      await tester.pump();
      expect(find.byType(_SocialSignInTrigger), findsNothing);

      signInCompleter.complete();
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(rootContainer.read(socialSignInLoadingProvider), isFalse);
    },
  );
}
