import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex_app/features/offline_pack/presentation/providers/offline_pack_provider.dart';

/// Optional localized copy for [OfflinePackBanner].
class const OfflinePackBannerLabels({
  final String prompt = 'Download Pokédex for offline use',
  final String downloadingTemplate = 'Downloading offline pack… {percent}%',
  final String downloadButton = 'Download',
  final String dismissSemantics = 'Dismiss offline download banner',
}) {
  String formatDownloading(int percent) =>
      downloadingTemplate.replaceAll('{percent}', '$percent');
}

/// Compact dismissible banner shown at the top of the Pokédex list when the
/// essential offline pack has not finished downloading yet.
class const OfflinePackBanner({
  super.key,
  final OfflinePackBannerLabels? labels,
}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(offlinePackProvider);
    if (state.isEssentialReady ||
        state.bannerDismissed ||
        state.totalEntries == 0) {
      return const SizedBox.shrink();
    }

    final notifier = ref.read(offlinePackProvider.notifier);
    final copy = labels ?? const OfflinePackBannerLabels();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.cloud_download_outlined,
                size: 20,
                color: colors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  state.isDownloading
                      ? copy.formatDownloading(state.coveragePercent)
                      : copy.prompt,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              if (!state.isDownloading)
                FilledButton.tonal(
                  onPressed: () => unawaited(notifier.startDownload()),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(copy.downloadButton),
                ),
              Semantics(
                label: copy.dismissSemantics,
                button: true,
                child: IconButton(
                  onPressed: () => unawaited(notifier.dismissBanner()),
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
          if (state.isDownloading) ...[
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: state.coverageFraction,
                  minHeight: 4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
