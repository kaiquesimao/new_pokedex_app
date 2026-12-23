import 'package:pokedex_app/features/notifications/data/notification_engine.dart';

class _StubNotificationEngine implements NotificationEngine {
  @override
  bool get isSupported => false;

  @override
  Stream<String> get tappedPayloads => const Stream.empty();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> isPermissionGranted() async => false;

  @override
  Future<bool> openSystemSettings() async => false;

  @override
  Future<void> schedule(ScheduledNotificationRequest request) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<String?> consumeLaunchPayload() async => null;

  @override
  Future<void> dispose() async {}
}

NotificationEngine createPlatformNotificationEngine() =>
    _StubNotificationEngine();
