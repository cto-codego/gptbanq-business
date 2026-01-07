import 'dart:convert';

import 'package:gptbanqbusiness/Models/application.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/support_ticket_chat_screen.dart';
import 'package:gptbanqbusiness/utils/strings.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../firebase_options.dart';

class PushNotificationService {
  PushNotificationService._();

  static final PushNotificationService instance = PushNotificationService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'Used for important notifications.',
    importance: Importance.high,
  );

  /// ✅ Background handler MUST be top-level static
  @pragma('vm:entry-point')
  static Future<void> backgroundHandler(RemoteMessage message) async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // If you send "notification" payload -> OS shows automatically
  }

  Future<void> init() async {
    // Register background handler BEFORE any listeners
    FirebaseMessaging.onBackgroundMessage(backgroundHandler);

    await _initLocalNotifications();
    await _requestPermission();

    // Foreground -> show local notification
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // Background -> tap opens app
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _routeFromData(m.data));

    // Terminated -> app opened from killed state
    final initial = await _fcm.getInitialMessage();
    if (initial != null) _routeFromData(initial.data);
  }

  Future<void> _requestPermission() async {
    await _fcm.requestPermission(alert: true, badge: true, sound: true);
    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    const settings = InitializationSettings(android: androidInit, iOS: iosInit);

    await _local.initialize(
      settings,
      onDidReceiveNotificationResponse: (resp) {
        final payload = resp.payload;
        if (payload == null || payload.isEmpty) return;
        _routeFromData(jsonDecode(payload) as Map<String, dynamic>);
      },
    );

    final android = _local.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(_channel);
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        channelDescription: _channel.description,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    await _local.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      n.title ?? Strings.appName,
      n.body ?? '',
      details,
      payload: jsonEncode(message.data),
    );
  }

  void _routeFromData(Map<String, dynamic> data) {
    final category = data['category']?.toString();

    if (category == 'ticket_chat') {
      final id = data['unique_id']?.toString();
      if (id != null && id.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Application.navKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => SupportTicketChatScreen(
                ticketTitle: id,
                ticketCode: id,
              ),
            ),
          );
        });
        return;
      }
    }

    Application.navKey.currentState
        ?.pushNamedAndRemoveUntil('dashboard', (route) => false);
  }
}
