import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex_app/features/notifications/domain/notification_permission_prompt_policy.dart';

void main() {
  final baseTime = DateTime(2027, 1, 2, 12);

  group('NotificationPermissionPromptPolicy.cooldownForDismissCount', () {
    test('returns 7 days for 0 or 1 dismissals', () {
      expect(
        NotificationPermissionPromptPolicy.cooldownForDismissCount(0),
        const Duration(days: 7),
      );
      expect(
        NotificationPermissionPromptPolicy.cooldownForDismissCount(1),
        const Duration(days: 7),
      );
    });

    test('returns 14 days for 2 dismissals', () {
      expect(
        NotificationPermissionPromptPolicy.cooldownForDismissCount(2),
        const Duration(days: 14),
      );
    });

    test('returns 30 days for 3 or more dismissals', () {
      expect(
        NotificationPermissionPromptPolicy.cooldownForDismissCount(3),
        const Duration(days: 30),
      );
      expect(
        NotificationPermissionPromptPolicy.cooldownForDismissCount(5),
        const Duration(days: 30),
      );
    });
  });

  group('NotificationPermissionPromptPolicy.shouldPrompt', () {
    test('returns false when platform unsupported', () {
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: false,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 1,
          dismissCount: 0,
          lastPromptAt: null,
          now: baseTime,
        ),
        isFalse,
      );
    });

    test('returns false when permission already granted', () {
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: true,
          hasAnyCategoryEnabled: true,
          appOpenCount: 5,
          dismissCount: 0,
          lastPromptAt: null,
          now: baseTime,
        ),
        isFalse,
      );
    });

    test('returns false when all categories disabled', () {
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: false,
          appOpenCount: 2,
          dismissCount: 0,
          lastPromptAt: null,
          now: baseTime,
        ),
        isFalse,
      );
    });

    test('prompts on first session when appOpenCount >= 1 and never prompted', () {
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 0,
          dismissCount: 0,
          lastPromptAt: null,
          now: baseTime,
        ),
        isFalse,
      );
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 1,
          dismissCount: 0,
          lastPromptAt: null,
          now: baseTime,
        ),
        isTrue,
      );
    });

    test('enforces 7d cooldown after first dismissal', () {
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 3,
          dismissCount: 1,
          lastPromptAt: baseTime,
          now: baseTime.add(const Duration(days: 6, hours: 23)),
        ),
        isFalse,
      );
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 3,
          dismissCount: 1,
          lastPromptAt: baseTime,
          now: baseTime.add(const Duration(days: 7)),
        ),
        isTrue,
      );
    });

    test('enforces 14d cooldown after second dismissal', () {
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 4,
          dismissCount: 2,
          lastPromptAt: baseTime,
          now: baseTime.add(const Duration(days: 13)),
        ),
        isFalse,
      );
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 4,
          dismissCount: 2,
          lastPromptAt: baseTime,
          now: baseTime.add(const Duration(days: 14)),
        ),
        isTrue,
      );
    });

    test('enforces 30d cooldown after three or more dismissals', () {
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 10,
          dismissCount: 3,
          lastPromptAt: baseTime,
          now: baseTime.add(const Duration(days: 29)),
        ),
        isFalse,
      );
      expect(
        NotificationPermissionPromptPolicy.shouldPrompt(
          isSupported: true,
          isPermissionGranted: false,
          hasAnyCategoryEnabled: true,
          appOpenCount: 10,
          dismissCount: 3,
          lastPromptAt: baseTime,
          now: baseTime.add(const Duration(days: 30)),
        ),
        isTrue,
      );
    });
  });
}
