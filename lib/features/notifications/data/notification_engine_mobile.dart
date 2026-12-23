import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:pokedex_app/features/notifications/data/notification_engine.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class _MobileNotificationEngine implements NotificationEngine {
  new({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _settingsChannel = MethodChannel(
    'com.kaiquesimao.pokedex/notifications',
  );

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<String> _tappedPayloadsController =
      StreamController<String>.broadcast();

  bool _initialized = false;
  bool _timeZonesInitialized = false;
  String? _launchPayload;

  @override
  bool get isSupported => Platform.isAndroid || Platform.isIOS;

  @override
  Stream<String> get tappedPayloads => _tappedPayloadsController.stream;

  @override
  Future<void> initialize() async {
    if (!isSupported || _initialized) return;

    _ensureTimeZonesInitialized();

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          _tappedPayloadsController.add(payload);
        }
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      final payload = launchDetails?.notificationResponse?.payload;
      if (payload != null && payload.isNotEmpty) {
        _launchPayload = payload;
      }
    }

    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    await initialize();

    if (Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await androidPlugin?.requestNotificationsPermission() ?? false;
    }

    if (Platform.isIOS) {
      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await iosPlugin?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    return false;
  }

  @override
  Future<bool> isPermissionGranted() async {
    if (!isSupported) return false;
    await initialize();

    if (Platform.isAndroid) {
      final androidPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await androidPlugin?.areNotificationsEnabled() ?? false;
    }

    if (Platform.isIOS) {
      final iosPlugin = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final permissions = await iosPlugin?.checkPermissions();
      return permissions?.isEnabled ?? false;
    }

    return false;
  }

  @override
  Future<bool> openSystemSettings() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _settingsChannel.invokeMethod<bool>(
            'openNotificationSettings',
          ) ??
          false;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> schedule(ScheduledNotificationRequest request) async {
    if (!isSupported) return;
    await initialize();

    var scheduledDate = tz.TZDateTime.from(request.scheduledAt, tz.local);
    final minimumDate = tz.TZDateTime.now(
      tz.local,
    ).add(const Duration(seconds: 5));
    if (!scheduledDate.isAfter(minimumDate)) {
      scheduledDate = minimumDate;
    }

    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        request.channelId,
        request.channelName,
        channelDescription: request.channelDescription,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id: request.id,
      title: request.title,
      body: request.body,
      scheduledDate: scheduledDate,
      notificationDetails: notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: request.payloadRoute,
    );
  }

  @override
  Future<void> cancelAll() async {
    if (!isSupported) return;
    await initialize();
    await _plugin.cancelAll();
  }

  @override
  Future<String?> consumeLaunchPayload() async {
    if (!isSupported) return null;
    await initialize();
    final payload = _launchPayload;
    _launchPayload = null;
    return payload;
  }

  @override
  Future<void> dispose() async {
    await _tappedPayloadsController.close();
  }

  void _ensureTimeZonesInitialized() {
    if (_timeZonesInitialized) return;
    _timeZonesInitialized = true;

    try {
      tz_data.initializeTimeZones();
      final offset = DateTime.now().timeZoneOffset;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      tz.Location? matched;
      for (final location in tz.timeZoneDatabase.locations.values) {
        if (location.timeZone(nowMs).offset == offset) {
          matched = location;
          break;
        }
      }
      tz.setLocalLocation(matched ?? tz.UTC);
    } on Object {
      tz.setLocalLocation(tz.UTC);
    }
  }
}

NotificationEngine createPlatformNotificationEngine() =>
    _MobileNotificationEngine();
