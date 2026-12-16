import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Prompts Android Web users to install the native Google Play app.
Future<void> showAndroidWebInstallDialog(
  BuildContext context, {
  Future<bool> Function()? openStore,
}) async {
  final l10n = AppLocalizations.of(context);
  await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.androidWebInstallTitle),
        content: Text(l10n.androidWebInstallBody),
        actionsOverflowButtonSpacing: 8,
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.androidWebInstallContinueWeb),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop(true);
              try {
                final opener =
                    openStore ??
                    () => AppSupportLinks.openPlayStorePage(allowed: true);
                final opened = await opener();
                if (opened || !context.mounted) return;
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(content: Text(l10n.profileRateAppError)),
                );
              } on Object {
                if (!context.mounted) return;
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(content: Text(l10n.profileRateAppError)),
                );
              }
            },
            child: Text(l10n.androidWebInstallAction),
          ),
        ],
      );
    },
  );
}

/// Shows [showAndroidWebInstallDialog] once per app open on Android Web.
class const AndroidWebInstallPromptHost({
  super.key,
  final GlobalKey<NavigatorState>? navigatorKey,
  final Duration delay = const Duration(milliseconds: 300),
  final Future<bool> Function()? openStore,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<AndroidWebInstallPromptHost> createState() =>
      _AndroidWebInstallPromptHostState();
}

class _AndroidWebInstallPromptHostState
    extends ConsumerState<AndroidWebInstallPromptHost> {
  var _didSchedule = false;

  @override
  void initState() {
    super.initState();
    if (!ref.read(isAndroidWebBrowserProvider)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _schedulePrompt());
  }

  void _schedulePrompt() {
    if (_didSchedule || !mounted) return;
    _didSchedule = true;
    unawaited(_present());
  }

  Future<void> _present() async {
    if (widget.delay > Duration.zero) {
      await Future<void>.delayed(widget.delay);
    }
    if (!mounted) return;
    final dialogContext =
        widget.navigatorKey?.currentContext ??
        Navigator.maybeOf(context)?.context;
    if (dialogContext == null || !dialogContext.mounted) return;
    await showAndroidWebInstallDialog(
      dialogContext,
      openStore: widget.openStore,
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
