import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService extends ChangeNotifier {
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static const _dailyId = 1;
  static const _title = 'Рецепт на денот';
  static const _body = 'Погледнете го денешниот рецепт.';
  static const _channel = AndroidNotificationChannel(
    'recipe_of_the_day',
    _title,
    importance: Importance.high,
  );
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'recipe_of_the_day',
      _title,
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  final _local = FlutterLocalNotificationsPlugin();
  AndroidFlutterLocalNotificationsPlugin get _android => _local
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()!;
  FirebaseMessaging? _messaging;
  bool enabled = false;
  bool denied = false;
  bool _ready = false;

  Future<void> initialize(VoidCallback openRecipe) async {
    if (!supported) return;
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_recipe'),
      ),
      onDidReceiveNotificationResponse: (_) => openRecipe(),
    );
    await _android.createNotificationChannel(_channel);
    _ready = true;
    final launch = await _local.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp == true) openRecipe();

    // Android reads the Firebase options generated from google-services.json.
    // A checkout without that file can still schedule local reminders.
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      _messaging = messaging;
      messaging.onRegistered.listen(
        (_) {
          debugPrint('Firebase Messaging: device registered');
        },
        onError: (Object error) =>
            debugPrint('FCM registration failed: ${error.runtimeType}'),
      );
      FirebaseMessaging.onMessageOpenedApp.listen((_) => openRecipe());
      FirebaseMessaging.onMessage.listen((message) async {
        if (!enabled) return;
        await _local.show(
          id: 3,
          title: message.notification?.title ?? _title,
          body: message.notification?.body ?? _body,
          notificationDetails: _details,
          payload: 'daily',
        );
      });
      if (await messaging.getInitialMessage() != null) openRecipe();
      debugPrint('Firebase connected: ${Firebase.app().options.projectId}');
    } catch (error) {
      debugPrint(
        'Firebase unavailable (${error.runtimeType}). '
        'Check google-services.json or Firebase environment variables.',
      );
    }
    await refresh();
    if (enabled) await _schedule();
    unawaited(_syncMessaging(enabled));
  }

  // A network outage must not block the local alarm.
  Future<void> _syncMessaging(bool active) async {
    final messaging = _messaging;
    if (messaging == null) return;
    try {
      if (active) {
        await messaging.setAutoInitEnabled(true);
        await messaging.register();
      } else if (messaging.isAutoInitEnabled) {
        await messaging.setAutoInitEnabled(false);
        await messaging.unregister();
      }
    } catch (error) {
      debugPrint('FCM registration update failed: ${error.runtimeType}');
    }
  }

  Future<void> refresh() async {
    if (!_ready) return;
    final pending = await _local.pendingNotificationRequests();
    final scheduled = pending.any((n) => n.id == _dailyId);
    final allowed = await _android.areNotificationsEnabled() == true;
    enabled = scheduled && allowed;
    if (allowed) denied = false;
    if (scheduled && !allowed) denied = true;
    notifyListeners();
  }

  static tz.TZDateTime nextNoon(tz.TZDateTime now) => tz.TZDateTime(
    now.location,
    now.year,
    now.month,
    now.day + (now.hour >= 12 ? 1 : 0),
    12,
  );

  Future<void> _schedule() async {
    tzdata.initializeTimeZones();
    final zone = await FlutterTimezone.getLocalTimezone();
    final location = tz.getLocation(zone.identifier);
    await _local.zonedSchedule(
      id: _dailyId,
      title: _title,
      body: _body,
      payload: 'daily',
      scheduledDate: nextNoon(tz.TZDateTime.now(location)),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> setEnabled(bool value) async {
    if (!_ready) throw StateError('Notifications are unavailable');
    if (value) {
      final messaging = _messaging;
      if (messaging != null) {
        await messaging.requestPermission();
      } else {
        await _android.requestNotificationsPermission();
      }
      denied = await _android.areNotificationsEnabled() != true;
      if (denied) {
        notifyListeners();
        return;
      }
      await _schedule();
    } else {
      await _local.cancel(id: _dailyId);
      await _local.cancel(id: 2);
    }
    enabled = value;
    notifyListeners();
    unawaited(_syncMessaging(value));
  }

  Future<void> preview() => _local.show(
    id: 2,
    title: _title,
    body: _body,
    notificationDetails: _details,
    payload: 'daily',
  );

  Future<void> openSettings() async {
    await _local.openAppNotificationSettings();
  }
}
