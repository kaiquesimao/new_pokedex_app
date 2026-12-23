import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/auth/domain/auth_state.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/providers/change_password_flow_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/firebase_test_overrides.dart';

class _ControlledChangePasswordAuthNotifier extends AuthNotifier {
  new({
    this.verifyPasswordCompleter,
    this.changePasswordCompleter,
  });

  final Completer<bool>? verifyPasswordCompleter;
  final Completer<void>? changePasswordCompleter;

  @override
  AuthState build() => const AuthState(
    isInitialized: true,
    isAuthenticated: true,
    email: 'ash@pokemon.com',
    displayName: 'Ash',
  );

  @override
  Future<bool> verifyCurrentPassword(String password) =>
      verifyPasswordCompleter?.future ?? Future.syncValue(true);

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => changePasswordCompleter?.future ?? Future.value();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ChangePasswordFlowNotifier', () {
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
            (ref, notifier) => const AuthState(
              isInitialized: true,
              isAuthenticated: true,
              email: 'ash@pokemon.com',
              displayName: 'Ash',
            ),
          ),
        ],
      );
    });

    tearDown(() => container.dispose());

    test('submitCurrent rejects empty password', () async {
      final notifier = container.read(changePasswordFlowProvider.notifier);

      await notifier.submitCurrent('');

      final l10n = lookupAppLocalizations(
        container.read(appLocaleProvider).materialLocale,
      );
      expect(
        container.read(changePasswordFlowProvider).error,
        l10n.authEnterYourCurrentPassword,
      );
      expect(container.read(changePasswordFlowProvider).loading, isFalse);
    });

    test('submitCurrent advances to newPassword on valid password', () async {
      final notifier = container.read(changePasswordFlowProvider.notifier);

      await notifier.submitCurrent('senha123');

      final state = container.read(changePasswordFlowProvider);
      expect(state.step, ChangePasswordStep.newPassword);
      expect(state.verifiedCurrentPassword, 'senha123');
      expect(state.error, isNull);
      expect(state.loading, isFalse);
    });

    test('submitNew rejects weak password', () {
      container.read(changePasswordFlowProvider.notifier).submitNew('123');

      final state = container.read(changePasswordFlowProvider);
      expect(state.error, isNotNull);
      expect(state.step, ChangePasswordStep.current);
    });

    test('goBackStep navigates backward', () async {
      final notifier = container.read(changePasswordFlowProvider.notifier);

      await notifier.submitCurrent('senha123');
      expect(
        container.read(changePasswordFlowProvider).step,
        ChangePasswordStep.newPassword,
      );

      notifier.goBackStep();
      expect(
        container.read(changePasswordFlowProvider).step,
        ChangePasswordStep.current,
      );

      await notifier.submitCurrent('senha123');
      notifier.submitNew('nova123');
      expect(
        container.read(changePasswordFlowProvider).step,
        ChangePasswordStep.confirm,
      );

      notifier.goBackStep();
      expect(
        container.read(changePasswordFlowProvider).step,
        ChangePasswordStep.newPassword,
      );
    });

    Future<ProviderContainer> createControlledContainer({
      Completer<bool>? verifyPasswordCompleter,
      Completer<void>? changePasswordCompleter,
    }) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final localContainer = ProviderContainer.test(
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(
            () => _ControlledChangePasswordAuthNotifier(
              verifyPasswordCompleter: verifyPasswordCompleter,
              changePasswordCompleter: changePasswordCompleter,
            ),
          ),
        ],
      );
      addTearDown(localContainer.dispose);
      return localContainer;
    }

    test('submitCurrent ignores completion after disposal', () async {
      final completer = Completer<bool>();
      final localContainer = await createControlledContainer(
        verifyPasswordCompleter: completer,
      );
      final sub = localContainer.listen(
        changePasswordFlowProvider,
        (_, _) {},
        fireImmediately: true,
      );

      final future = localContainer
          .read(changePasswordFlowProvider.notifier)
          .submitCurrent('senha123');

      sub.close();
      await Future<void>.delayed(Duration.zero);
      expect(
        localContainer.allProviders().any(
          (p) => p.provider == changePasswordFlowProvider,
        ),
        isFalse,
      );

      completer.complete(true);
      await expectLater(future, completes);
    });

    test(
      'submitConfirm ignores completion and error after disposal',
      () async {
        for (final shouldFail in [false, true]) {
          final completer = Completer<void>();
          final localContainer = await createControlledContainer(
            changePasswordCompleter: completer,
          );
          final sub = localContainer.listen(
            changePasswordFlowProvider,
            (_, _) {},
            fireImmediately: true,
          );

          final future = localContainer
              .read(changePasswordFlowProvider.notifier)
              .submitConfirm(
                newPassword: 'nova123',
                confirmPassword: 'nova123',
              );

          sub.close();
          await Future<void>.delayed(Duration.zero);
          expect(
        localContainer.allProviders().any(
          (p) => p.provider == changePasswordFlowProvider,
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
  });
}
