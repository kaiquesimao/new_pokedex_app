import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/reviews/data/play_app_review_service.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

enum _SupportPromptAction { dismiss, donate, rate }

/// Centered Material support dialog (dimmed barrier, dismissible).
///
/// Primary opens Ko-fi; optional Play Store rating CTA is shown when eligible;
/// secondary / barrier dismiss without navigating.
Future<void> showSupportPromptDialog(
  BuildContext context, {
  AppAnalytics? analytics,
  String trigger = 'unknown',
  Future<void> Function()? onRateApp,
  bool? showPlayStoreOption,
}) async {
  final l10n = AppLocalizations.of(context);
  final showPlayStore = showPlayStoreOption ?? canOfferPlayStore();
  analytics?.supportPromptShown(trigger: trigger);
  final action = await showDialog<_SupportPromptAction>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.supportPromptTitle),
        content: Text(
          showPlayStore ? l10n.supportPromptBody : l10n.supportPromptBodyWeb,
        ),
        actionsOverflowButtonSpacing: 8,
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(_SupportPromptAction.dismiss),
            child: Text(l10n.supportPromptNotNow),
          ),
          if (showPlayStore)
            OutlinedButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop(_SupportPromptAction.rate);
                analytics?.supportRateClicked(source: 'prompt_$trigger');
                try {
                  final rateAction =
                      onRateApp ?? () => PlayAppReviewService().rateFromSettings();
                  await rateAction();
                } on Object {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.profileRateAppError)),
                  );
                }
              },
              child: Text(l10n.supportPromptRateButton),
            ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop(_SupportPromptAction.donate);
              analytics?.supportDonationClicked(source: 'prompt_$trigger');
              try {
                final opened = await AppSupportLinks.openDonationPage();
                if (opened || !context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.profileSupportError)),
                );
              } on Object {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.profileSupportError)),
                );
              }
            },
            child: Text(l10n.aboutSupportButton),
          ),
        ],
      );
    },
  );
  if (action == null || action == _SupportPromptAction.dismiss) {
    analytics?.supportPromptDismissed(trigger: trigger);
  }
}
