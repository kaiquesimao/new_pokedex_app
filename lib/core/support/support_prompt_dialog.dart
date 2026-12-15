import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Centered Material support dialog (dimmed barrier, dismissible).
///
/// Primary opens Ko-fi; secondary / barrier dismiss without navigating.
Future<void> showSupportPromptDialog(
  BuildContext context, {
  AppAnalytics? analytics,
  String trigger = 'unknown',
}) async {
  final l10n = AppLocalizations.of(context);
  analytics?.supportPromptShown(trigger: trigger);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.supportPromptTitle),
        content: Text(l10n.supportPromptBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.supportPromptNotNow),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop(true);
              analytics?.supportDonationClicked(source: 'prompt_$trigger');
              final opened = await AppSupportLinks.openDonationPage();
              if (opened || !context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.profileSupportError)),
              );
            },
            child: Text(l10n.aboutSupportButton),
          ),
        ],
      );
    },
  );
  if (confirmed != true) {
    analytics?.supportPromptDismissed(trigger: trigger);
  }
}
