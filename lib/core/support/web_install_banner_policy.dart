import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex_app/core/providers/core_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Target mobile web platform eligible for an install banner.
enum WebInstallBannerPlatform { none, android, ios }

/// Detected browser environment used to decide whether to show an install banner.
@immutable
class const WebInstallEnvironment({
  required final WebInstallBannerPlatform platform,
  required final bool isStandalone,
  required final bool isNativeAppInstalled,
}) {
  static const unsupported = WebInstallEnvironment(
    platform: WebInstallBannerPlatform.none,
    isStandalone: false,
    isNativeAppInstalled: false,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WebInstallEnvironment &&
          other.platform == platform &&
          other.isStandalone == isStandalone &&
          other.isNativeAppInstalled == isNativeAppInstalled;

  @override
  int get hashCode => Object.hash(platform, isStandalone, isNativeAppInstalled);

  @override
  String toString() =>
      'WebInstallEnvironment(platform: $platform, isStandalone: $isStandalone, isNativeAppInstalled: $isNativeAppInstalled)';
}

/// Maps a browser user agent string (plus touch point count for iPadOS desktop
/// mode) to the corresponding [WebInstallBannerPlatform].
WebInstallBannerPlatform parseWebInstallPlatform({
  required String userAgent,
  int maxTouchPoints = 0,
}) {
  final ua = userAgent.toLowerCase();
  if (ua.contains('android')) {
    return WebInstallBannerPlatform.android;
  }
  final isIosDevice =
      ua.contains('iphone') || ua.contains('ipad') || ua.contains('ipod');
  final isIpadDesktopMode = ua.contains('macintosh') && maxTouchPoints > 1;
  if (isIosDevice || isIpadDesktopMode) {
    return WebInstallBannerPlatform.ios;
  }
  return WebInstallBannerPlatform.none;
}

/// Policy constants for the mobile web install banner.
abstract final class WebInstallBannerPolicy {
  /// SharedPreferences key storing the ISO-8601 UTC timestamp of dismissal.
  static const String dismissedAtKey = 'web_install_banner_dismissed_at';

  /// How long the banner stays hidden after the user dismisses it (24 hours).
  static const Duration dismissCooldown = Duration(days: 1);
}

/// Returns whether the mobile web install banner should be displayed.
bool shouldShowWebInstallBanner({
  required WebInstallEnvironment environment,
  required DateTime now,
  DateTime? dismissedAt,
}) {
  if (environment.platform == WebInstallBannerPlatform.none) return false;
  if (environment.isStandalone) return false;
  if (environment.isNativeAppInstalled) return false;
  if (dismissedAt != null &&
      now.difference(dismissedAt) < WebInstallBannerPolicy.dismissCooldown) {
    return false;
  }
  return true;
}

/// Persists the dismissal timestamp for the mobile web install banner.
class WebInstallBannerDismissStore(final SharedPreferences prefs) {
  /// Returns the last recorded dismissal timestamp, or `null` if absent/invalid.
  DateTime? readDismissedAt() {
    final raw = prefs.getString(WebInstallBannerPolicy.dismissedAtKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  /// Persists [now] (normalized to UTC ISO-8601) as the dismissal timestamp.
  Future<bool> recordDismiss(DateTime now) {
    return prefs.setString(
      WebInstallBannerPolicy.dismissedAtKey,
      now.toUtc().toIso8601String(),
    );
  }
}

final webInstallBannerDismissStoreProvider =
    Provider<WebInstallBannerDismissStore>(
      (ref) => WebInstallBannerDismissStore(
        ref.watch(sharedPreferencesProvider),
      ),
    );
