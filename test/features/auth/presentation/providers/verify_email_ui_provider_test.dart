import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/providers/register_flow_provider.dart';
import 'package:pokedex_app/features/auth/presentation/providers/verify_email_ui_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/firebase_test_overrides.dart';

class _ControlledVerifyEmailAuthNotifier extends AuthNotifier {
  new({
    this.verifyOtpCompleter,
    this.sendOtpCompleter,
  });

  final Completer<bool>? verifyOtpCompleter;
  final Completer<void>? sendOtpCompleter;
  bool signUpCalled = false;

  @override
  Future<bool> verifyOtp({required String email, required String code}) =>
      verifyOtpCompleter?.future ?? Future.syncValue(true);

  @override
  Future<void> sendOtp({required String email}) =>
      sendOtpCompleter?.future ?? Future.value();

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    signUpCalled = true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VerifyEmailUiNotifier', () {
    late ProviderContainer container;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer.test(
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
    });

    tearDown(() => container.dispose());

    Future<void> seedCompleteRegisterFlow() async {
      final register = container.read(registerFlowProvider.notifier)
        ..submitEmail('ash@pokemon.com');
      await register.submitPassword('senha123');
      await register.submitName('Ash');
    }

    test(
      'completeRegistration sets error when verifyOtp returns false',
      () async {
        await seedCompleteRegisterFlow();
        final sub = container.listen(
          verifyEmailUiProvider,
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(sub.close);

        final notifier = container.read(verifyEmailUiProvider.notifier);
        final success = await notifier.completeRegistration(otpCode: '123');

        expect(success, isFalse);
        final state = container.read(verifyEmailUiProvider);
        final l10n = lookupAppLocalizations(
          container.read(appLocaleProvider).materialLocale,
        );
        expect(state.error, l10n.authInvalidCodeTryAgain);
        expect(state.loading, isFalse);
      },
    );

    test(
      'completeRegistration authenticates and marks email verified on success',
      () async {
        await seedCompleteRegisterFlow();
        final sub = container.listen(
          verifyEmailUiProvider,
          (_, _) {},
          fireImmediately: true,
        );
        addTearDown(sub.close);

        final notifier = container.read(verifyEmailUiProvider.notifier);
        final success = await notifier.completeRegistration(
          otpCode: '123456',
        );

        expect(success, isTrue);
        final auth = container.read(authProvider);
        expect(auth.isAuthenticated, isTrue);
        expect(auth.emailVerified, isTrue);
        expect(auth.displayName, 'Ash');
        expect(container.read(registerFlowProvider).isComplete, isTrue);
      },
    );

    Future<ProviderContainer> createControlledContainer({
      required _ControlledVerifyEmailAuthNotifier authNotifier,
    }) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final localContainer = ProviderContainer.test(
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(() => authNotifier),
        ],
      );
      addTearDown(localContainer.dispose);
      return localContainer;
    }

    test(
      'completeRegistration exits early when disposed during verifyOtp',
      () async {
        final completer = Completer<bool>();
        final authNotifier = _ControlledVerifyEmailAuthNotifier(
          verifyOtpCompleter: completer,
        );
        final localContainer = await createControlledContainer(
          authNotifier: authNotifier,
        );

        final sub = localContainer.listen(
          verifyEmailUiProvider,
          (_, _) {},
          fireImmediately: true,
        );

        final future = localContainer
            .read(verifyEmailUiProvider.notifier)
            .completeRegistration(otpCode: '123456');

        sub.close();
        await Future<void>.delayed(Duration.zero);
        expect(
          localContainer.allProviders().any(
            (p) => p.provider == verifyEmailUiProvider,
          ),
          isFalse,
        );

        completer.complete(true);
        expect(await future, isFalse);
        expect(authNotifier.signUpCalled, isFalse);
      },
    );

    test('resend ignores completion and error after disposal', () async {
      for (final shouldFail in [false, true]) {
        final completer = Completer<void>();
        final authNotifier = _ControlledVerifyEmailAuthNotifier(
          sendOtpCompleter: completer,
        );
        final localContainer = await createControlledContainer(
          authNotifier: authNotifier,
        );

        final sub = localContainer.listen(
          verifyEmailUiProvider,
          (_, _) {},
          fireImmediately: true,
        );

        final future = localContainer
            .read(verifyEmailUiProvider.notifier)
            .resend();

        sub.close();
        await Future<void>.delayed(Duration.zero);
        expect(
          localContainer.allProviders().any(
            (p) => p.provider == verifyEmailUiProvider,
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
    });

    test(
      'sendInitialOtpIfNeeded ignores error after disposal',
      () async {
        final completer = Completer<void>();
        final authNotifier = _ControlledVerifyEmailAuthNotifier(
          sendOtpCompleter: completer,
        );
        final localContainer = await createControlledContainer(
          authNotifier: authNotifier,
        );
        final register = localContainer.read(registerFlowProvider.notifier)
          ..submitEmail('ash@pokemon.com');
        await register.submitPassword('senha123');
        await register.submitName('Ash');

        final sub = localContainer.listen(
          verifyEmailUiProvider,
          (_, _) {},
          fireImmediately: true,
        );

        final future = localContainer
            .read(verifyEmailUiProvider.notifier)
            .sendInitialOtpIfNeeded();

        sub.close();
        await Future<void>.delayed(Duration.zero);
        expect(
          localContainer.allProviders().any(
            (p) => p.provider == verifyEmailUiProvider,
          ),
          isFalse,
        );

        completer.completeError(Exception('boom'));
        await expectLater(future, completes);
      },
    );
  });
}
