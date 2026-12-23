import 'package:pokedex_app/features/notifications/data/notification_engine_stub.dart'
    if (dart.library.io) 'package:pokedex_app/features/notifications/data/notification_engine_mobile.dart'
    as impl;
import 'package:pokedex_app/features/notifications/domain/notification_campaign.dart';

/// Platform-agnostic payload passed to [NotificationEngine.schedule].
class const ScheduledNotificationRequest({
  required final int id,
  required final String title,
  required final String body,
  required final DateTime scheduledAt,
  required final String payloadRoute,
  required final NotificationCategory category,
  required final String channelId,
  required final String channelName,
  required final String channelDescription,
});

/// Platform abstraction over local scheduled notifications.
abstract interface class NotificationEngine {
  bool get isSupported;

  Stream<String> get tappedPayloads;

  Future<void> initialize();

  Future<bool> requestPermission();

  Future<bool> isPermissionGranted();

  Future<bool> openSystemSettings();

  Future<void> schedule(ScheduledNotificationRequest request);

  Future<void> cancelAll();

  Future<String?> consumeLaunchPayload();

  Future<void> dispose();
}

/// Creates a Web/Wasm-safe [NotificationEngine] for the current platform.
NotificationEngine createNotificationEngine() =>
    impl.createPlatformNotificationEngine();
