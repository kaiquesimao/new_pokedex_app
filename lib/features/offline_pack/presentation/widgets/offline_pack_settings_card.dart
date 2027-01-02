import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/offline_pack/domain/offline_pack_state.dart';
import 'package:pokedex_app/features/offline_pack/presentation/providers/offline_pack_provider.dart';
import 'package:pokedex_app/shared/widgets/detail_surface_card.dart';

/// Optional localized copy for [OfflinePackSettingsCard].
class const OfflinePackLabels({
  final String title = 'Offline Pokédex',
  final String statusReady = 'Ready offline',
  final String statusPaused = 'Paused',
  final String statusDownloading = 'Downloading…',
  final String statusError = 'Error',
  final String coverageTemplate = '{cached} / {total} · {percent}%',
  final String includeFullDetailsLabel = 'Also download full details (slower)',
  final String downloadLabel = 'Download',
  final String resumeLabel = 'Resume',
  final String pauseLabel = 'Pause',
  final String retryLabel = 'Retry',
  final String clearLabel = 'Clear pack',
}) {
  String formatCoverage({
    required int cached,
    required int total,
    required int percent,
  }) {
    return coverageTemplate
        .replaceAll('{cached}', '$cached')
        .replaceAll('{total}', '$total')
        .replaceAll('{percent}', '$percent');
  }
}

/// Settings/Profile card for managing the Pokédex offline download pack.
class const OfflinePackSettingsCard({
  super.key,
  final OfflinePackLabels? labels,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(offlinePackProvider);
    final notifier = ref.read(offlinePackProvider.notifier);
    final copy = labels ?? const OfflinePackLabels();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final badgeText = state.isComplete
        ? copy.statusReady
        : state.isPaused
        ? copy.statusPaused
        : state.isDownloading
        ? copy.statusDownloading
        : state.status == OfflinePackStatus.error
        ? copy.statusError
        : '${state.coveragePercent}%';

    final badgeBg = state.isComplete
        ? colors.primaryContainer
        : state.status == OfflinePackStatus.error
        ? colors.errorContainer
        : colors.surfaceContainerHighest;

    final badgeFg = state.isComplete
        ? colors.onPrimaryContainer
        : state.status == OfflinePackStatus.error
        ? colors.onErrorContainer
        : colors.onSurfaceVariant;

    final showProgress =
        state.isDownloading ||
        state.isPaused ||
        (state.coverageFraction > 0 && state.coverageFraction < 1);

    final hasCachedData = state.summariesCached > 0 || state.detailsCached > 0;

    return DetailSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                state.isComplete
                    ? Icons.offline_pin_rounded
                    : Icons.cloud_download_outlined,
                size: 22,
                color: colors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  copy.title,
                  style: DetailSurfaceCard.titleStyle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeText,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: badgeFg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            copy.formatCoverage(
              cached: state.completedCount,
              total: state.totalEntries,
              percent: state.coveragePercent,
            ),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          if (showProgress) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: state.totalEntries > 0 ? state.coverageFraction : null,
                minHeight: 6,
              ),
            ),
          ],
          if (state.status == OfflinePackStatus.error &&
              state.errorMessage != null &&
              state.errorMessage!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              state.errorMessage!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.error,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 4),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                copy.includeFullDetailsLabel,
                style: theme.textTheme.bodyMedium,
              ),
              value: state.includeFullDetails,
              onChanged: state.isDownloading
                  ? null
                  : (value) =>
                        unawaited(notifier.setIncludeFullDetails(value: value)),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (state.isDownloading)
                FilledButton.tonalIcon(
                  onPressed: () => unawaited(notifier.pause()),
                  icon: const Icon(Icons.pause_rounded, size: 18),
                  label: Text(copy.pauseLabel),
                )
              else if (state.isPaused)
                FilledButton.icon(
                  onPressed: () => unawaited(notifier.startDownload()),
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(copy.resumeLabel),
                )
              else if (state.status == OfflinePackStatus.error)
                FilledButton.icon(
                  onPressed: () => unawaited(notifier.startDownload()),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(copy.retryLabel),
                )
              else if (!state.isComplete)
                FilledButton.icon(
                  onPressed: state.totalEntries == 0
                      ? null
                      : () => unawaited(notifier.startDownload()),
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(copy.downloadLabel),
                ),
              if (hasCachedData)
                TextButton.icon(
                  onPressed: state.isDownloading
                      ? null
                      : () => unawaited(notifier.clearPack()),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: Text(copy.clearLabel),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
