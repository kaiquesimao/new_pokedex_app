import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/auth/data/firebase_auth_errors.dart';
import 'package:pokedex_app/features/auth/presentation/providers/auth_provider.dart';
import 'package:pokedex_app/features/legal/presentation/legal_acceptance.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

class SocialSignInLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  bool get loading => state;

  set loading(bool value) {
    if (!ref.mounted) return;
    state = value;
  }
}

final socialSignInLoadingProvider =
    NotifierProvider<SocialSignInLoadingNotifier, bool>(
      SocialSignInLoadingNotifier.new,
    );

Future<void> handleGoogleSignIn(BuildContext context, WidgetRef ref) async {
  if (!await ensureLegalAccepted(context, ref)) return;
  if (!context.mounted) return;

  await _runSocialSignIn(
    context: context,
    ref: ref,
    action: () => ref.read(authProvider.notifier).signInWithGoogle(),
  );
}

Future<void> handleAppleSignIn(BuildContext context, WidgetRef ref) async {
  if (!await ensureLegalAccepted(context, ref)) return;
  if (!context.mounted) return;

  await _runSocialSignIn(
    context: context,
    ref: ref,
    action: () => ref.read(authProvider.notifier).signInWithApple(),
  );
}

Future<void> _runSocialSignIn({
  required BuildContext context,
  required WidgetRef ref,
  required Future<void> Function() action,
}) async {
  final notifier = ref.read(authProvider.notifier);
  if (!notifier.usesFirebase) {
    return;
  }

  final loadingNotifier = ref.read(socialSignInLoadingProvider.notifier)
    ..loading = true;

  try {
    await action();
  } on Object catch (e) {
    if (context.mounted) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(formatAuthException(l10n, e))));
    }
  } finally {
    loadingNotifier.loading = false;
  }
}
