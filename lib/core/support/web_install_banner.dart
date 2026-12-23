import 'dart:async' show unawaited;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/core/support/web_install_banner_detector.dart';
import 'package:pokedex_app/core/support/web_install_banner_policy.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

const _appIconAsset = 'assets/icon/app_icon.png';

/// Shows a clean modal bottom sheet instructing iOS Safari users how to add
/// PokeData to their Home Screen.
Future<void> showIosPwaInstallSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final colors = theme.colorScheme;
      final l10n = AppLocalizations.of(sheetContext);

      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const _AppIconThumbnail(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.iosPwaInstallSheetTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.iosPwaInstallSheetSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _IosInstallStepRow(
                stepNumber: 1,
                icon: Icons.ios_share,
                text: l10n.iosPwaInstallStep1,
              ),
              const SizedBox(height: 12),
              _IosInstallStepRow(
                stepNumber: 2,
                icon: Icons.add_box_outlined,
                text: l10n.iosPwaInstallStep2,
              ),
              const SizedBox(height: 12),
              _IosInstallStepRow(
                stepNumber: 3,
                icon: Icons.check_circle_outline_rounded,
                text: l10n.iosPwaInstallStep3,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(l10n.iosPwaInstallDoneButton),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Non-blocking top-floating banner inviting mobile web users to install
/// PokeData from Google Play (Android) or add it to their Home Screen (iOS).
class const WebInstallBannerHost({
  super.key,
  final GlobalKey<NavigatorState>? navigatorKey,
  final Future<bool> Function()? openStore,
  final DateTime Function()? clock,
}) extends ConsumerStatefulWidget {
  @override
  ConsumerState<WebInstallBannerHost> createState() =>
      _WebInstallBannerHostState();
}

class _WebInstallBannerHostState extends ConsumerState<WebInstallBannerHost> {
  DateTime? _sessionDismissedAt;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  Future<void> _handleDismiss() async {
    final now = _now();
    setState(() => _sessionDismissedAt = now);
    await ref.read(webInstallBannerDismissStoreProvider).recordDismiss(now);
  }

  Future<void> _handleAndroidInstall(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    try {
      final opener =
          widget.openStore ??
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
  }

  void _handleIosInstall(BuildContext context) {
    final sheetContext =
        widget.navigatorKey?.currentContext ??
        Navigator.maybeOf(context)?.context;
    if (sheetContext == null || !sheetContext.mounted) return;
    unawaited(showIosPwaInstallSheet(sheetContext));
  }

  @override
  Widget build(BuildContext context) {
    final envAsync = ref.watch(webInstallEnvironmentProvider);
    final environment = envAsync.value;
    if (environment == null) return const SizedBox.shrink();

    final persistedDismissedAt = ref
        .watch(webInstallBannerDismissStoreProvider)
        .readDismissedAt();
    final dismissedAt = _sessionDismissedAt ?? persistedDismissedAt;

    if (!shouldShowWebInstallBanner(
      environment: environment,
      now: _now(),
      dismissedAt: dismissedAt,
    )) {
      return const SizedBox.shrink();
    }

    final isAndroid = environment.platform == WebInstallBannerPlatform.android;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Material(
              elevation: 6,
              shadowColor: colors.shadow.withValues(alpha: 0.24),
              color: colors.surfaceContainerHigh,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: colors.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
                child: Row(
                  children: [
                    const _AppIconThumbnail(size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAndroid
                                ? l10n.webInstallBannerAndroidTitle
                                : l10n.webInstallBannerIosTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isAndroid
                                ? l10n.webInstallBannerAndroidSubtitle
                                : l10n.webInstallBannerIosSubtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: isAndroid
                          ? () => unawaited(_handleAndroidInstall(context))
                          : () => _handleIosInstall(context),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        isAndroid
                            ? l10n.webInstallBannerAndroidCta
                            : l10n.webInstallBannerIosCta,
                      ),
                    ),
                    Semantics(
                      label: l10n.webInstallBannerDismissSemantics,
                      button: true,
                      child: IconButton(
                        onPressed: () => unawaited(_handleDismiss()),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class const _AppIconThumbnail({required final double size})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        _appIconAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: colors.primaryContainer,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              Icons.catching_pokemon,
              color: colors.onPrimaryContainer,
              size: size * 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

class const _IosInstallStepRow({
  required final int stepNumber,
  required final IconData icon,
  required final String text,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$stepNumber',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colors.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Icon(icon, size: 22, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
