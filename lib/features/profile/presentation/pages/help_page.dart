import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/core/crash_reporting/crash_reporting_enabled.dart';
import 'package:pokedex_app/features/home_tutorial/presentation/providers/home_tutorial_provider.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/safe_page_body.dart';

class const HelpPage({super.key}) extends ConsumerWidget {
  static List<({String question, String answer})> _faqItems(
    AppLocalizations l10n,
  ) => [
    (
      question: l10n.helpExploreGuestQuestion,
      answer: l10n.helpExploreGuestAnswer,
    ),
    (question: l10n.helpDiscoveryQuestion, answer: l10n.helpDiscoveryAnswer),
    (question: l10n.helpSoundQuestion, answer: l10n.helpSoundAnswer),
    (question: l10n.helpFilterQuestion, answer: l10n.helpFilterAnswer),
    (question: l10n.helpMegaFormsQuestion, answer: l10n.helpMegaFormsAnswer),
    (question: l10n.helpGameQuestion, answer: l10n.helpGameAnswer),
    (question: l10n.helpFavoriteQuestion, answer: l10n.helpFavoriteAnswer),
    (
      question: l10n.profileHelpLanguageQuestion,
      answer: l10n.profileHelpLanguageAnswer,
    ),
    (question: l10n.helpUpdatesQuestion, answer: l10n.helpUpdatesAnswer),
    (question: l10n.helpOfflineQuestion, answer: l10n.helpOfflineAnswer),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final faqItems = _faqItems(l10n);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileHelpLabel)),
      body: SafePageBody.belowAppBar(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.helpFaqTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < faqItems.length; i++) ...[
                      _FaqTile(item: faqItems[i]),
                      if (i < faqItems.length - 1)
                        Divider(
                          height: 1,
                          indent: 16,
                          endIndent: 16,
                          color: theme.dividerColor,
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () {
                  unawaited(
                    ref.read(homeTutorialProvider.notifier).replay(),
                  );
                  context.go('/pokedex');
                },
                icon: const Icon(Icons.school_outlined, size: 20),
                style: OutlinedButton.styleFrom(
                  backgroundColor: theme.colorScheme.surface,
                  foregroundColor: theme.colorScheme.primary,
                  side: BorderSide(color: theme.colorScheme.primary),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                label: Text(l10n.homeTutorialReplayButton),
              ),
              const SizedBox(height: 32),
              Text(
                l10n.helpSupportTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCrashReportingEnabled()
                            ? l10n.helpSupportBody
                            : l10n.helpSupportBodyUnavailable,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.7,
                          ),
                          height: 1.4,
                        ),
                      ),
                      if (isCrashReportingEnabled()) ...[
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () =>
                              context.push('/profile/help/report-bug'),
                          icon: const Icon(Icons.bug_report_outlined, size: 20),
                          label: Text(l10n.helpReportBugLabel),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _FaqTile({required final ({String question, String answer}) item})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Text(
          item.question,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              item.answer,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
