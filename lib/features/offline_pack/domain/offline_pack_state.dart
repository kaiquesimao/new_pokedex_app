import 'package:flutter/foundation.dart';

/// Current lifecycle state of the initial Pokédex offline download pack.
enum OfflinePackStatus {
  idle,
  downloading,
  paused,
  completed,
  error,
}

/// Immutable snapshot of offline pack download progress and preferences.
@immutable
class const OfflinePackState({
  final OfflinePackStatus status = OfflinePackStatus.idle,
  final int summariesCached = 0,
  final int detailsCached = 0,
  final int totalEntries = 0,
  final bool includeFullDetails = false,
  final bool bannerDismissed = false,
  final String? errorMessage,
}) {
  /// True once every catalog entry has a cached summary row.
  bool get isEssentialReady =>
      totalEntries > 0 && summariesCached >= totalEntries;

  /// Number of entries counted toward the active download mode.
  int get completedCount => includeFullDetails ? detailsCached : summariesCached;

  /// Normalized download coverage in `[0.0, 1.0]`.
  double get coverageFraction => totalEntries <= 0
      ? 0.0
      : (completedCount / totalEntries).clamp(0.0, 1.0);

  /// Rounded download coverage percentage in `[0, 100]`.
  int get coveragePercent => (coverageFraction * 100).round();

  bool get isDownloading => status == OfflinePackStatus.downloading;

  bool get isPaused => status == OfflinePackStatus.paused;

  bool get isComplete =>
      status == OfflinePackStatus.completed ||
      (isEssentialReady &&
          (!includeFullDetails || detailsCached >= totalEntries));

  OfflinePackState copyWith({
    OfflinePackStatus? status,
    int? summariesCached,
    int? detailsCached,
    int? totalEntries,
    bool? includeFullDetails,
    bool? bannerDismissed,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return OfflinePackState(
      status: status ?? this.status,
      summariesCached: summariesCached ?? this.summariesCached,
      detailsCached: detailsCached ?? this.detailsCached,
      totalEntries: totalEntries ?? this.totalEntries,
      includeFullDetails: includeFullDetails ?? this.includeFullDetails,
      bannerDismissed: bannerDismissed ?? this.bannerDismissed,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OfflinePackState &&
        other.status == status &&
        other.summariesCached == summariesCached &&
        other.detailsCached == detailsCached &&
        other.totalEntries == totalEntries &&
        other.includeFullDetails == includeFullDetails &&
        other.bannerDismissed == bannerDismissed &&
        other.errorMessage == errorMessage;
  }

  @override
  int get hashCode => Object.hash(
    status,
    summariesCached,
    detailsCached,
    totalEntries,
    includeFullDetails,
    bannerDismissed,
    errorMessage,
  );
}
