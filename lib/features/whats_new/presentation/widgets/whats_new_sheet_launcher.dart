import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/locale/app_locale_provider.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/reviews/presentation/providers/app_review_provider.dart';
import 'package:pokedex_app/features/whats_new/domain/changelog_release.dart';
import 'package:pokedex_app/features/whats_new/presentation/providers/whats_new_provider.dart';
import 'package:pokedex_app/features/whats_new/presentation/widgets/whats_new_sheet.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';

/// Opens the version-history modal manually from Settings or About.
Future<void> openChangelogHistory(
  BuildContext context,
  WidgetRef ref,
) async {
  final releases = await ref
      .read(whatsNewChangelogLoaderProvider)
      .loadReleases(locale: ref.read(appLocaleProvider));
  if (!context.mounted) return;

  if (releases.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).whatsNewEmptyFallback),
      ),
    );
    return;
  }

  await presentWhatsNewSheet(
    context,
    ref,
    releases: releases,
    isManualOpen: true,
  );
}

/// Presents [showWhatsNewSheet] and handles its footer actions consistently.
Future<void> presentWhatsNewSheet(
  BuildContext context,
  WidgetRef ref, {
  required List<ChangelogRelease> releases,
  bool isManualOpen = false,
}) async {
  final action = await showWhatsNewSheet(
    context,
    releases: releases,
    showRateAction: ref.read(canOfferPlayStoreProvider),
    isManualOpen: isManualOpen,
  );
  if (!context.mounted || action == null) return;

  switch (action) {
    case WhatsNewSheetAction.dismiss:
      return;
    case WhatsNewSheetAction.play:
      context.go('/game');
    case WhatsNewSheetAction.rate:
      try {
        await ref.read(appReviewControllerProvider).rateFromSettings();
      } on Object {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).profileRateAppError),
          ),
        );
      }
    case WhatsNewSheetAction.donate:
      ref.read(appAnalyticsProvider).supportDonationClicked(
        source: 'whats_new',
      );
      try {
        final opened = await AppSupportLinks.openDonationPage();
        if (opened || !context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).profileSupportError),
          ),
        );
      } on Object {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).profileSupportError),
          ),
        );
      }
  }
}
