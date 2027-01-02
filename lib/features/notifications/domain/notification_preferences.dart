import 'dart:convert';

import 'package:flutter/foundation.dart' show immutable;
import 'package:pokedex_app/features/notifications/domain/notification_campaign.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported preset hours (local time) for the daily challenge reminder.
const List<int> dailyReminderHourPresets = [9, 14, 19];

/// User preferences for local scheduled notifications.
@immutable
class const NotificationPreferences({
  final bool dailyGameReminders = true,
  final bool discoveryAndReengagement = true,
  final bool supportAndReview = true,
  final int dailyReminderHour = 19,
  final int quietHoursStartHour = 22,
  final int quietHoursEndHour = 9,
  final bool permissionPrompted = false,
}) {
  bool get hasAnyCategoryEnabled =>
      dailyGameReminders || discoveryAndReengagement || supportAndReview;

  bool isCategoryEnabled(NotificationCategory category) {
    return switch (category) {
      NotificationCategory.dailyGame => dailyGameReminders,
      NotificationCategory.discoveryAndReengagement => discoveryAndReengagement,
      NotificationCategory.supportAndReview => supportAndReview,
    };
  }

  NotificationPreferences copyWith({
    bool? dailyGameReminders,
    bool? discoveryAndReengagement,
    bool? supportAndReview,
    int? dailyReminderHour,
    int? quietHoursStartHour,
    int? quietHoursEndHour,
    bool? permissionPrompted,
  }) {
    return NotificationPreferences(
      dailyGameReminders: dailyGameReminders ?? this.dailyGameReminders,
      discoveryAndReengagement:
          discoveryAndReengagement ?? this.discoveryAndReengagement,
      supportAndReview: supportAndReview ?? this.supportAndReview,
      dailyReminderHour: dailyReminderHour ?? this.dailyReminderHour,
      quietHoursStartHour: quietHoursStartHour ?? this.quietHoursStartHour,
      quietHoursEndHour: quietHoursEndHour ?? this.quietHoursEndHour,
      permissionPrompted: permissionPrompted ?? this.permissionPrompted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationPreferences &&
        other.dailyGameReminders == dailyGameReminders &&
        other.discoveryAndReengagement == discoveryAndReengagement &&
        other.supportAndReview == supportAndReview &&
        other.dailyReminderHour == dailyReminderHour &&
        other.quietHoursStartHour == quietHoursStartHour &&
        other.quietHoursEndHour == quietHoursEndHour &&
        other.permissionPrompted == permissionPrompted;
  }

  @override
  int get hashCode => Object.hash(
    dailyGameReminders,
    discoveryAndReengagement,
    supportAndReview,
    dailyReminderHour,
    quietHoursStartHour,
    quietHoursEndHour,
    permissionPrompted,
  );
}

/// Persists [NotificationPreferences] and scheduling metadata in
/// [SharedPreferences], migrating legacy profile notification flags once.
class NotificationPreferencesStore {
  new(this._prefs);

  final SharedPreferences _prefs;

  static const dailyGameKey = 'notifications_daily_game_enabled';
  static const discoveryKey = 'notifications_discovery_enabled';
  static const supportReviewKey = 'notifications_support_review_enabled';
  static const dailyReminderHourKey = 'notifications_daily_reminder_hour';
  static const quietHoursStartKey = 'notifications_quiet_hours_start';
  static const quietHoursEndKey = 'notifications_quiet_hours_end';
  static const permissionPromptedKey = 'notifications_permission_prompted';
  static const lastAppOpenAtKey = 'notifications_last_app_open_at';
  static const lastScheduledMapKey = 'notifications_last_scheduled_map';
  static const appOpenCountKey = 'notifications_app_open_count';
  static const lastPermissionPromptAtKey =
      'notifications_last_permission_prompt_at';
  static const permissionPromptDismissCountKey =
      'notifications_permission_prompt_dismiss_count';

  // Legacy keys from profile_settings_provider.dart.
  static const legacyNotifyNewPokemonKey = 'profile_notify_new_pokemon';
  static const legacyNotifyAppUpdatesKey = 'profile_notify_app_updates';

  NotificationPreferences load() {
    final discovery = _prefs.containsKey(discoveryKey)
        ? (_prefs.getBool(discoveryKey) ?? true)
        : (_prefs.getBool(legacyNotifyNewPokemonKey) ?? true);

    final supportAndReview = _prefs.containsKey(supportReviewKey)
        ? (_prefs.getBool(supportReviewKey) ?? true)
        : (_prefs.getBool(legacyNotifyAppUpdatesKey) ?? true);

    final reminderHour = _prefs.getInt(dailyReminderHourKey) ?? 19;
    final startHour = _prefs.getInt(quietHoursStartKey) ?? 22;
    final endHour = _prefs.getInt(quietHoursEndKey) ?? 9;

    return NotificationPreferences(
      dailyGameReminders: _prefs.getBool(dailyGameKey) ?? true,
      discoveryAndReengagement: discovery,
      supportAndReview: supportAndReview,
      dailyReminderHour: reminderHour.clamp(0, 23),
      quietHoursStartHour: startHour.clamp(0, 23),
      quietHoursEndHour: endHour.clamp(0, 23),
      permissionPrompted: _prefs.getBool(permissionPromptedKey) ?? false,
    );
  }

  Future<void> save(NotificationPreferences preferences) async {
    await _prefs.setBool(dailyGameKey, preferences.dailyGameReminders);
    await _prefs.setBool(discoveryKey, preferences.discoveryAndReengagement);
    await _prefs.setBool(supportReviewKey, preferences.supportAndReview);
    await _prefs.setInt(dailyReminderHourKey, preferences.dailyReminderHour);
    await _prefs.setInt(quietHoursStartKey, preferences.quietHoursStartHour);
    await _prefs.setInt(quietHoursEndKey, preferences.quietHoursEndHour);
    await _prefs.setBool(
      permissionPromptedKey,
      preferences.permissionPrompted,
    );
  }

  DateTime? readLastAppOpenAt() {
    final raw = _prefs.getString(lastAppOpenAtKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> recordAppOpen(DateTime timestamp) async {
    await _prefs.setString(lastAppOpenAtKey, timestamp.toIso8601String());
  }

  int readAppOpenCount() => _prefs.getInt(appOpenCountKey) ?? 0;

  Future<int> incrementAppOpenCount() async {
    final next = readAppOpenCount() + 1;
    await _prefs.setInt(appOpenCountKey, next);
    return next;
  }

  DateTime? readLastPermissionPromptAt() {
    final raw = _prefs.getString(lastPermissionPromptAtKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> recordPermissionPrompt(DateTime timestamp) async {
    await _prefs.setString(
      lastPermissionPromptAtKey,
      timestamp.toIso8601String(),
    );
  }

  int readPermissionPromptDismissCount() =>
      _prefs.getInt(permissionPromptDismissCountKey) ?? 0;

  Future<int> incrementPermissionPromptDismissCount() async {
    final next = readPermissionPromptDismissCount() + 1;
    await _prefs.setInt(permissionPromptDismissCountKey, next);
    return next;
  }

  Map<NotificationCampaignId, DateTime> readLastScheduledByCampaign() {
    final raw = _prefs.getString(lastScheduledMapKey);
    if (raw == null || raw.isEmpty) return const {};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return const {};

      final result = <NotificationCampaignId, DateTime>{};
      for (final entry in decoded.entries) {
        final campaignId = _parseCampaignId(entry.key);
        final value = entry.value;
        if (campaignId == null || value is! String) continue;
        final parsed = DateTime.tryParse(value);
        if (parsed != null) result[campaignId] = parsed;
      }
      return result;
    } on FormatException {
      return const {};
    }
  }

  Future<void> saveLastScheduledByCampaign(
    Map<NotificationCampaignId, DateTime> map,
  ) async {
    final payload = <String, String>{
      for (final entry in map.entries)
        entry.key.name: entry.value.toIso8601String(),
    };
    await _prefs.setString(lastScheduledMapKey, jsonEncode(payload));
  }

  NotificationCampaignId? _parseCampaignId(String raw) {
    for (final value in NotificationCampaignId.values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}
