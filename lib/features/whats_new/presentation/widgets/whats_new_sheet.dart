import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/whats_new/domain/changelog_release.dart';
import 'package:pokedex_app/l10n/generated/app_localizations.dart';
import 'package:pokedex_app/shared/widgets/app_button.dart';

enum WhatsNewSheetAction { dismiss, rate, play, donate }

Future<WhatsNewSheetAction?> showWhatsNewSheet(
  BuildContext context, {
  required List<ChangelogRelease> releases,
  bool showRateAction = true,
  bool isManualOpen = false,
}) {
  return showModalBottomSheet<WhatsNewSheetAction>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => WhatsNewSheet(
      releases: releases,
      showRateAction: showRateAction,
      isManualOpen: isManualOpen,
    ),
  );
}

class const WhatsNewSheet({
  required final List<ChangelogRelease> releases,
  final bool showRateAction = true,
  final bool isManualOpen = false,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.85;
    final latestVersion = releases.isNotEmpty ? releases.first.version : '';

    return Semantics(
      label: isManualOpen
          ? l10n.whatsNewHistoryTitle
          : l10n.whatsNewSheetSemantics,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxSheetHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isManualOpen ? l10n.whatsNewHistoryTitle : l10n.whatsNewTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              if (latestVersion.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.whatsNewVersionLabel(latestVersion),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: releases.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    return _ReleaseAccordionCard(
                      release: releases[index],
                      isLatest: index == 0,
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                label: l10n.whatsNewDismissSemantics,
                button: true,
                child: AppButton(
                  label: isManualOpen
                      ? l10n.whatsNewCloseButton
                      : l10n.whatsNewDismissButton,
                  onPressed: () =>
                      Navigator.of(context).pop(WhatsNewSheetAction.dismiss),
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  Semantics(
                    label: l10n.whatsNewPlaySemantics,
                    button: true,
                    child: TextButton(
                      onPressed: () =>
                          Navigator.of(context).pop(WhatsNewSheetAction.play),
                      child: Text(l10n.whatsNewPlayButton),
                    ),
                  ),
                  if (showRateAction)
                    Semantics(
                      label: l10n.whatsNewRateSemantics,
                      button: true,
                      child: TextButton(
                        onPressed: () =>
                            Navigator.of(context).pop(WhatsNewSheetAction.rate),
                        child: Text(l10n.whatsNewRateButton),
                      ),
                    ),
                  Semantics(
                    label: l10n.whatsNewDonateSemantics,
                    button: true,
                    child: TextButton(
                      onPressed: () =>
                          Navigator.of(context).pop(WhatsNewSheetAction.donate),
                      child: Text(l10n.whatsNewDonateButton),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class const _ReleaseAccordionCard({
  required final ChangelogRelease release,
  required final bool isLatest,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final parsedDate = DateTime.tryParse(release.date);
    final dateLabel = parsedDate != null
        ? MaterialLocalizations.of(context).formatMediumDate(parsedDate)
        : release.date;

    return Material(
      color: isLatest
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.25)
          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isLatest
              ? theme.colorScheme.primary.withValues(alpha: 0.28)
              : theme.dividerColor.withValues(alpha: 0.5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey<int>(release.versionCode),
          initiallyExpanded: isLatest,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          title: Row(
            children: [
              Flexible(
                child: Text(
                  l10n.whatsNewVersionLabel(release.version),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (isLatest) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.whatsNewLatestBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
          subtitle: Text(
            dateLabel,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          children: [
            for (var i = 0; i < release.notes.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      release.notes[i],
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
