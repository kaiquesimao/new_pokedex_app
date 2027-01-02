/// Deterministic policy controlling when to show the proactive notification
/// permission prompt, with progressive cooldowns after dismissals.
abstract final class NotificationPermissionPromptPolicy {
  /// Returns the minimum wait before re-prompting after [dismissCount]
  /// dismissals.
  static Duration cooldownForDismissCount(int dismissCount) {
    if (dismissCount <= 1) return const Duration(days: 7);
    if (dismissCount == 2) return const Duration(days: 14);
    return const Duration(days: 30);
  }

  /// Returns whether the notification permission dialog should be displayed.
  static bool shouldPrompt({
    required bool isSupported,
    required bool isPermissionGranted,
    required bool hasAnyCategoryEnabled,
    required int appOpenCount,
    required int dismissCount,
    required DateTime? lastPromptAt,
    required DateTime now,
  }) {
    if (!isSupported || isPermissionGranted || !hasAnyCategoryEnabled) {
      return false;
    }

    if (lastPromptAt == null) {
      return appOpenCount >= 1;
    }

    final cooldown = cooldownForDismissCount(dismissCount);
    return now.difference(lastPromptAt) >= cooldown;
  }
}
