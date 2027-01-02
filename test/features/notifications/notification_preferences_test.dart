import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/notifications/domain/notification_campaign.dart';
import 'package:pokedex_app/features/notifications/domain/notification_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads defaults when preferences are empty', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = NotificationPreferencesStore(prefs);

    final loaded = store.load();
    expect(loaded.dailyGameReminders, isTrue);
    expect(loaded.discoveryAndReengagement, isTrue);
    expect(loaded.supportAndReview, isTrue);
    expect(loaded.dailyReminderHour, 19);
    expect(loaded.quietHoursStartHour, 22);
    expect(loaded.quietHoursEndHour, 9);
    expect(loaded.permissionPrompted, isFalse);
  });

  test('migrates legacy profile notification keys when new keys are absent',
      () async {
    SharedPreferences.setMockInitialValues({
      NotificationPreferencesStore.legacyNotifyNewPokemonKey: false,
      NotificationPreferencesStore.legacyNotifyAppUpdatesKey: false,
    });
    final prefs = await SharedPreferences.getInstance();
    final store = NotificationPreferencesStore(prefs);

    final loaded = store.load();
    expect(loaded.discoveryAndReengagement, isFalse);
    expect(loaded.supportAndReview, isFalse);
    expect(loaded.dailyGameReminders, isTrue);
  });

  test('prefers new keys over legacy keys once persisted', () async {
    SharedPreferences.setMockInitialValues({
      NotificationPreferencesStore.legacyNotifyNewPokemonKey: false,
      NotificationPreferencesStore.legacyNotifyAppUpdatesKey: false,
      NotificationPreferencesStore.discoveryKey: true,
      NotificationPreferencesStore.supportReviewKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final store = NotificationPreferencesStore(prefs);

    final loaded = store.load();
    expect(loaded.discoveryAndReengagement, isTrue);
    expect(loaded.supportAndReview, isTrue);
  });

  test('persists preferences, lastAppOpenAt, and lastScheduledByCampaign',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = NotificationPreferencesStore(prefs);

    const updated = NotificationPreferences(
      dailyGameReminders: false,
      supportAndReview: false,
      dailyReminderHour: 9,
      quietHoursStartHour: 23,
      quietHoursEndHour: 8,
      permissionPrompted: true,
    );
    await store.save(updated);

    final openAt = DateTime(2026, 12, 23, 12, 30);
    await store.recordAppOpen(openAt);

    final scheduledAt = DateTime(2026, 12, 25, 18);
    await store.saveLastScheduledByCampaign({
      NotificationCampaignId.discoveryFeature: scheduledAt,
    });

    expect(store.load(), updated);
    expect(store.readLastAppOpenAt(), openAt);
    expect(store.readLastScheduledByCampaign(), {
      NotificationCampaignId.discoveryFeature: scheduledAt,
    });
  });

  test('tracks hasAnyCategoryEnabled and permission prompt metadata', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = NotificationPreferencesStore(prefs);

    expect(const NotificationPreferences().hasAnyCategoryEnabled, isTrue);
    expect(
      const NotificationPreferences(
        dailyGameReminders: false,
        discoveryAndReengagement: false,
        supportAndReview: false,
      ).hasAnyCategoryEnabled,
      isFalse,
    );

    expect(store.readAppOpenCount(), 0);
    expect(await store.incrementAppOpenCount(), 1);
    expect(await store.incrementAppOpenCount(), 2);
    expect(store.readAppOpenCount(), 2);

    expect(store.readLastPermissionPromptAt(), isNull);
    final promptAt = DateTime(2027, 1, 2, 10, 15);
    await store.recordPermissionPrompt(promptAt);
    expect(store.readLastPermissionPromptAt(), promptAt);

    expect(store.readPermissionPromptDismissCount(), 0);
    expect(await store.incrementPermissionPromptDismissCount(), 1);
    expect(store.readPermissionPromptDismissCount(), 1);
  });
}
