import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/analytics/app_analytics.dart';
import 'package:pokedex_app/core/providers/package_info_provider.dart';
import 'package:pokedex_app/core/router/navigation_helpers.dart';
import 'package:pokedex_app/core/support/app_support_links.dart';
import 'package:pokedex_app/core/support/play_store_platform.dart';
import 'package:pokedex_app/features/reviews/domain/app_review_service.dart';
import 'package:pokedex_app/features/reviews/presentation/providers/app_review_provider.dart';
import 'package:pokedex_app/features/whats_new/presentation/widgets/whats_new_sheet_launcher.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_button.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';
import 'package:url_launcher/url_launcher.dart';

class const AboutPage({super.key}) extends ConsumerWidget {
  static const _kaiqueLinkedInUrl = 'https://www.linkedin.com/in/kaique-simao/';
  static const _juniorLinkedInUrl =
      'https://www.linkedin.com/in/junior-saraiva/';
  static const _figmaDesignUrl =
      'https://www.figma.com/community/file/1202971127473077147';

  static List<({String title, String body})> _credits(
    AppLocalizations l10n,
  ) => [
    (title: l10n.aboutCreditPokeApiTitle, body: l10n.aboutCreditPokeApiBody),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final packageInfo = ref.watch(packageInfoProvider);
    final credits = _credits(l10n);

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => popOrGoHome(context)),
        title: Text(l10n.profileAboutLabel),
      ),
      body: SafePageBody.belowAppBar(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/icon/app_icon.png',
                  width: 96,
                  height: 96,
                  errorBuilder: (_, _, _) => Container(
                    width: 96,
                    height: 96,
                    alignment: Alignment.center,
                    color: theme.colorScheme.primaryContainer,
                    child: Icon(
                      Icons.catching_pokemon,
                      size: 48,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'PokeData',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              packageInfo.when(
                data: (info) => Semantics(
                  label: l10n.profileVersionSemantics,
                  button: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => unawaited(openChangelogHistory(context, ref)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.aboutVersion(info.version, info.buildNumber),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                loading: () => Text(
                  l10n.aboutVersionLoading,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                error: (_, _) => Text(
                  l10n.aboutVersionUnavailable,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.aboutTagline,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.aboutSupportTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _SupportCard(l10n: l10n),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.aboutDevelopedBy,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _AcknowledgmentCard(
                title: l10n.aboutKaiqueTitle,
                body: l10n.aboutKaiqueBody,
                links: [
                  (label: l10n.aboutLinkedInProfile, url: _kaiqueLinkedInUrl),
                ],
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.aboutAcknowledgments,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _AcknowledgmentCard(
                title: l10n.aboutJuniorTitle,
                body: l10n.aboutJuniorBody,
                links: [
                  (label: l10n.aboutLinkedInProfile, url: _juniorLinkedInUrl),
                  (label: l10n.aboutFigmaProject, url: _figmaDesignUrl),
                ],
              ),
              const SizedBox(height: 32),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.aboutCredits,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...credits.map(
                (credit) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CreditTile(
                    title: credit.title,
                    body: credit.body,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _DisclaimerCard(theme: theme, text: l10n.aboutDisclaimer),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _openExternalUrl(String url) async {
  final uri = Uri.parse(url);
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    throw StateError('Could not launch $url');
  }
}

class const _AcknowledgmentCard({
  required final String title,
  required final String body,
  required final List<({String label, String url})> links,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            ...links.map(
              (link) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _openExternalUrl(link.url),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(link.label),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _CreditTile({
  required final String title,
  required final String body,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    body,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.7,
                      ),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class const _SupportCard({required final AppLocalizations l10n})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final showPlayStore = ref.watch(canOfferPlayStoreProvider);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              showPlayStore ? l10n.aboutSupportBody : l10n.aboutSupportBodyWeb,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            AppButton(
              label: l10n.aboutSupportButton,
              onPressed: () {
                unawaited(_openDonation(context, ref.read(appAnalyticsProvider)));
              },
            ),
            if (showPlayStore) ...[
              const SizedBox(height: 12),
              AppButton(
                label: l10n.supportPromptRateButton,
                variant: AppButtonVariant.outline,
                onPressed: () {
                  unawaited(
                    _openRateApp(
                      context,
                      ref.read(appAnalyticsProvider),
                      ref.read(appReviewServiceProvider),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  static Future<void> _openDonation(
    BuildContext context,
    AppAnalytics analytics,
  ) async {
    analytics.supportDonationClicked(source: 'about_page');
    try {
      final opened = await AppSupportLinks.openDonationPage();
      if (opened || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profileSupportError)),
      );
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).profileSupportError)),
      );
    }
  }

  static Future<void> _openRateApp(
    BuildContext context,
    AppAnalytics analytics,
    AppReviewService reviewService,
  ) async {
    analytics.supportRateClicked(source: 'about_page');
    try {
      await reviewService.rateFromSettings();
    } on Object {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).profileRateAppError),
        ),
      );
    }
  }
}

class const _DisclaimerCard({
  required final ThemeData theme,
  required final String text,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
      ),
    );
  }
}
