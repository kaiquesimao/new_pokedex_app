import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/auth/presentation/providers/forgot_password_flow_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/firebase_test_overrides.dart';

class _ControlledForgotPasswordAuthNotifier extends AuthNotifier {
  new({
    this.verifyOtpCompleter,
    this.sendOtpCompleter,
  });

  final Completer<bool>? verifyOtpCompleter;
  final Completer<void>? sendOtpCompleter;

  @override
  Future<bool> verifyOtp({required String email, required String code}) =>
      verifyOtpCompleter?.future ?? Future.syncValue(false);

  @override
  Future<void> sendOtp({required String email}) =>
      sendOtpCompleter?.future ?? Future.value();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ForgotPasswordFlowNotifier', () {
    late ProviderContainer container;
    late ProviderSubscription<ForgotPasswordFlowState> subscription;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      container = ProviderContainer.test(
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
      );
      subscription = container.listen(
        forgotPasswordFlowProvider,
        (_, _) {},
        fireImmediately: true,
      );
    });

    tearDown(() {
      subscription.close();
      container.dispose();
    });

    test('submitEmail rejects invalid email', () async {
      final notifier = container.read(forgotPasswordFlowProvider.notifier);

      await notifier.submitEmail('invalid');

      final state = container.read(forgotPasswordFlowProvider);
      final l10n = lookupAppLocalizations(
        container.read(appLocaleProvider).materialLocale,
      );
      expect(state.error, l10n.authInvalidEmail);
      expect(state.step, ForgotPasswordStep.email);
      expect(state.email, isEmpty);
    });

    test('submitEmail advances to otp step in mock mode', () async {
      final notifier = container.read(forgotPasswordFlowProvider.notifier);

      await notifier.submitEmail('ash@pokemon.com');

      final state = container.read(forgotPasswordFlowProvider);
      expect(state.error, isNull);
      expect(state.step, ForgotPasswordStep.otp);
      expect(state.email, 'ash@pokemon.com');
      expect(state.loading, isFalse);
    });

    test('verifyOtp sets error on invalid code', () async {
      final notifier = container.read(forgotPasswordFlowProvider.notifier);

      await notifier.submitEmail('ash@pokemon.com');
      await notifier.verifyOtp('123');

      final state = container.read(forgotPasswordFlowProvider);
      final l10n = lookupAppLocalizations(
        container.read(appLocaleProvider).materialLocale,
      );
      expect(state.error, l10n.authInvalidCodeTryAgain);
      expect(state.step, ForgotPasswordStep.otp);
      expect(state.loading, isFalse);
    });

    test('verifyOtp advances to newPassword on valid code', () async {
      final notifier = container.read(forgotPasswordFlowProvider.notifier);

      await notifier.submitEmail('ash@pokemon.com');
      await notifier.verifyOtp('123456');

      final state = container.read(forgotPasswordFlowProvider);
      expect(state.error, isNull);
      expect(state.step, ForgotPasswordStep.newPassword);
      expect(state.loading, isFalse);
    });

    test('submitNewPassword sets error when passwords mismatch', () async {
      final notifier = container.read(forgotPasswordFlowProvider.notifier);

      await notifier.submitEmail('ash@pokemon.com');
      await notifier.verifyOtp('123456');
      await notifier.submitNewPassword(
        password: 'senha123',
        confirm: 'senha456',
      );

      final state = container.read(forgotPasswordFlowProvider);
      final l10n = lookupAppLocalizations(
        container.read(appLocaleProvider).materialLocale,
      );
      expect(state.error, l10n.authPasswordsDoNotMatch);
      expect(state.step, ForgotPasswordStep.newPassword);
      expect(state.loading, isFalse);
    });

    test('goBackStep from otp returns to email', () async {
      final notifier = container.read(forgotPasswordFlowProvider.notifier);

      await notifier.submitEmail('ash@pokemon.com');
      expect(
        container.read(forgotPasswordFlowProvider).step,
        ForgotPasswordStep.otp,
      );

      notifier.goBackStep();

      final state = container.read(forgotPasswordFlowProvider);
      expect(state.step, ForgotPasswordStep.email);
      expect(state.error, isNull);
    });

    test('verifyOtp ignores invalid OTP result after disposal', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final completer = Completer<bool>();
      final localContainer = ProviderContainer.test(
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(
            () => _ControlledForgotPasswordAuthNotifier(
              verifyOtpCompleter: completer,
            ),
          ),
        ],
      );
      addTearDown(localContainer.dispose);

      final sub = localContainer.listen(
        forgotPasswordFlowProvider,
        (_, _) {},
        fireImmediately: true,
      );

      final future = localContainer
          .read(forgotPasswordFlowProvider.notifier)
          .verifyOtp('123');

      sub.close();
      await Future<void>.delayed(Duration.zero);
      expect(
        localContainer.allProviders().any(
          (p) => p.provider == forgotPasswordFlowProvider,
        ),
        isFalse,
      );

      completer.complete(false);
      await expectLater(future, completes);
    });

    test('resendOtp ignores completion after disposal', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final completer = Completer<void>();
      final localContainer = ProviderContainer.test(
        overrides: [
          firebaseUnavailableOverride,
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(
            () => _ControlledForgotPasswordAuthNotifier(
              sendOtpCompleter: completer,
            ),
          ),
        ],
      );
      addTearDown(localContainer.dispose);

      final sub = localContainer.listen(
        forgotPasswordFlowProvider,
        (_, _) {},
        fireImmediately: true,
      );

      final future = localContainer
          .read(forgotPasswordFlowProvider.notifier)
          .resendOtp();

      sub.close();
      await Future<void>.delayed(Duration.zero);
      expect(
        localContainer.allProviders().any(
          (p) => p.provider == forgotPasswordFlowProvider,
        ),
        isFalse,
      );

      completer.complete();
      await expectLater(future, completes);
    });
  });
}
