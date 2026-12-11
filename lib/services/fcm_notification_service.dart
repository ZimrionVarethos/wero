import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class FcmNotificationService {
  FcmNotificationService._();
  static final FcmNotificationService instance = FcmNotificationService._();

  static const String _prefKeyFcmToken = 'wero_fcm_device_token';
  static const String _prefKeyLastTopic = 'wero_last_region_topic';

  String? _cachedToken;
  RemoteMessage? latestOpenedMessage;
  final _opened = StreamController<RemoteMessage>.broadcast();
  Stream<RemoteMessage> get openedMessages => _opened.stream;
  Future<void> subscribeVolcano(String code) async {
    if (kIsWeb || Firebase.apps.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final old = prefs.getString('wero_fcm_volcano');
    if (old != null && old != code) {
      await FirebaseMessaging.instance.unsubscribeFromTopic('volcano_$old');
    }
    await FirebaseMessaging.instance.subscribeToTopic('volcano_$code');
    await prefs.setString('wero_fcm_volcano', code);
  }

  String? get fcmToken => _cachedToken;

  final StreamController<RemoteMessage> _onMessageController =
      StreamController<RemoteMessage>.broadcast();

  Stream<RemoteMessage> get onMessageStream => _onMessageController.stream;

  RemoteMessage? _latestMessage;
  RemoteMessage? get latestMessage => _latestMessage;
  Future<void> initialize() async {
    try {
      if (kIsWeb) {
        return;
      }

      await Firebase.initializeApp();

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        latestOpenedMessage = message;
        _opened.add(message);
      });
      final initial = await messaging.getInitialMessage();
      if (initial != null) {
        latestOpenedMessage = initial;
        _opened.add(initial);
      }
      final saved = (await SharedPreferences.getInstance()).getString(
        'wero_monitoring_volcano_code',
      );
      if (saved != null) await subscribeVolcano(saved);

      try {
        await messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      } catch (_) {}

      try {
        await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
          provisional: false,
        );
      } catch (_) {}

      messaging.onRegistered.listen((token) async {
        _cachedToken = token;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefKeyFcmToken, token);
        if (kDebugMode) {
          debugPrint('[FCM] Device registration updated.');
        }
      });

      try {
        await messaging.register();
      } catch (_) {}

      try {
        await messaging.subscribeToTopic('nasional');
      } catch (_) {}

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _latestMessage = message;
        _onMessageController.add(message);
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('FCM initialization unavailable');
      }
    }
  }

  Future<void> syncRegionTopic(String? regionName) async {
    if (kIsWeb || regionName == null || regionName.trim().isEmpty) return;

    try {
      final messaging = FirebaseMessaging.instance;
      final prefs = await SharedPreferences.getInstance();
      final lastTopic = prefs.getString(_prefKeyLastTopic);

      final cleanName = regionName
          .trim()
          .toLowerCase()
          .replaceAll('kota', '')
          .replaceAll('kabupaten', '')
          .replaceAll('kab.', '')
          .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')
          .replaceAll(RegExp(r'_+'), '_')
          .trim();

      if (cleanName.isEmpty) return;
      final newTopic = 'region_$cleanName';

      if (lastTopic != null && lastTopic != newTopic) {
        await messaging.unsubscribeFromTopic(lastTopic);
      }

      await messaging.subscribeToTopic(newTopic);
      await prefs.setString(_prefKeyLastTopic, newTopic);
    } catch (_) {}
  }
}
