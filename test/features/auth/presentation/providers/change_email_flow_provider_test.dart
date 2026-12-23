import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/providers/change_email_flow_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/firebase_test_overrides.dart';

class _ControlledChangeEmailAuthNotifier extends AuthNotifier {
  new({
    required this.initialState,
    this.verifyPasswordCompleter,
    this.requestChangeCompleter,
    this.completeVerificationCompleter,
  });

  final AuthState initialState;
  final Completer<bool>? verifyPasswordCompleter;
  final Completer<void>? requestChangeCompleter;
  final Completer<bool>? completeVerificationCompleter;

  @override
  AuthState build() => initialState;

  @override
  Future<bool> verifyCurrentPassword(String password) =>
      verifyPasswordCompleter?.future ?? Future.syncValue(true);

  @override
  Future<void> requestEmailChange({
    required String currentPassword,
    required String newEmail,
  }) => requestChangeCompleter?.future ?? Future.value();

  @override
  Future<bool> completeEmailChangeVerification({
    required String expectedEmail,
    String otpCode = '',
  }) => completeVerificationCompleter?.future ?? Future.syncValue(true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ChangeEmailFlowNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'mock_auth_session': true,
        'mock_auth_email': 'ash@pokemon.com',
        'mock_auth_name': 'Ash',
        'mock_auth_password': 'senha123',
      });
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer.test(
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWithBuild(
            (ref, notifier) => readStoredAuthState(prefs),
          ),
        ],
      );
    });

    tearDown(() => container.dispose());

    test('full flow updates email after otp verification', () async {
      final sub = container.listen(
        changeEmailFlowProvider,
        (_, _) {},
        fireImmediately: true,
      );
      addTearDown(sub.close);

      final notifier = container.read(changeEmailFlowProvider.notifier);

      await notifier.submitCurrentPassword('senha123');
      expect(
        container.read(changeEmailFlowProvider).step,
        ChangeEmailStep.newEmail,
      );

      await notifier.submitNewEmail('misty@pokemon.com');
      expect(
        container.read(changeEmailFlowProvider).step,
        ChangeEmailStep.verify,
      );

      await notifier.submitVerification(otpCode: '123456');
      expect(
        container.read(changeEmailFlowProvider).step,
        ChangeEmailStep.success,
      );
      expect(container.read(authProvider).email, 'misty@pokemon.com');
    });

    Future<ProviderContainer> createControlledContainer({
      Completer<bool>? verifyPasswordCompleter,
      Completer<void>? requestChangeCompleter,
      Completer<bool>? completeVerificationCompleter,
    }) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final localContainer = ProviderContainer.test(
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(
            () => _ControlledChangeEmailAuthNotifier(
              initialState: const AuthState(
                isInitialized: true,
                isAuthenticated: true,
                email: 'ash@pokemon.com',
                displayName: 'Ash',
              ),
              verifyPasswordCompleter: verifyPasswordCompleter,
              requestChangeCompleter: requestChangeCompleter,
              completeVerificationCompleter: completeVerificationCompleter,
            ),
          ),
        ],
      );
      addTearDown(localContainer.dispose);
      return localContainer;
    }

    test(
      'submitCurrentPassword ignores completion and error after disposal',
      () async {
        for (final shouldFail in [false, true]) {
          final completer = Completer<bool>();
          final localContainer = await createControlledContainer(
            verifyPasswordCompleter: completer,
          );
          final sub = localContainer.listen(
            changeEmailFlowProvider,
            (_, _) {},
            fireImmediately: true,
          );

          final future = localContainer
              .read(changeEmailFlowProvider.notifier)
              .submitCurrentPassword('senha123');

          sub.close();
          await Future<void>.delayed(Duration.zero);
          expect(
            localContainer.allProviders().any(
              (p) => p.provider == changeEmailFlowProvider,
            ),
            isFalse,
          );

          if (shouldFail) {
            completer.completeError(Exception('boom'));
          } else {
            completer.complete(true);
          }
          await expectLater(future, completes);
        }
      },
    );

    test(
      'submitNewEmail ignores completion and error after disposal',
      () async {
        for (final shouldFail in [false, true]) {
          final completer = Completer<void>();
          final localContainer = await createControlledContainer(
            requestChangeCompleter: completer,
          );
          final sub = localContainer.listen(
            changeEmailFlowProvider,
            (_, _) {},
            fireImmediately: true,
          );

          final future = localContainer
              .read(changeEmailFlowProvider.notifier)
              .submitNewEmail('misty@pokemon.com');

          sub.close();
          await Future<void>.delayed(Duration.zero);
          expect(
            localContainer.allProviders().any(
              (p) => p.provider == changeEmailFlowProvider,
            ),
            isFalse,
          );

          if (shouldFail) {
            completer.completeError(Exception('boom'));
          } else {
            completer.complete();
          }
          await expectLater(future, completes);
        }
      },
    );

    test(
      'submitVerification ignores completion and error after disposal',
      () async {
        for (final shouldFail in [false, true]) {
          final completer = Completer<bool>();
          final localContainer = await createControlledContainer(
            completeVerificationCompleter: completer,
          );
          final sub = localContainer.listen(
            changeEmailFlowProvider,
            (_, _) {},
            fireImmediately: true,
          );

          final future = localContainer
              .read(changeEmailFlowProvider.notifier)
              .submitVerification(otpCode: '123456');

          sub.close();
          await Future<void>.delayed(Duration.zero);
          expect(
            localContainer.allProviders().any(
              (p) => p.provider == changeEmailFlowProvider,
            ),
            isFalse,
          );

          if (shouldFail) {
            completer.completeError(Exception('boom'));
          } else {
            completer.complete(true);
          }
          await expectLater(future, completes);
        }
      },
    );
  });
}
