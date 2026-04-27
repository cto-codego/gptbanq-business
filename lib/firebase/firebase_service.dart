// lib/firebase/firebase_service.dart
//
// Central Firebase / FCM singleton.
// Responsibilities:
//   - Request notification permission (once, from splash)
//   - Retrieve + store FCM token
//   - Wire up all three FCM listener surfaces → NotificationService
//
// Usage:
//   await FirebaseService.instance.initialize();

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'notification_handler.dart';
import 'notification_service.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  /// Call once from main() after Firebase.initializeApp().
  Future<void> initialize() async {
    await _requestPermission();
    await _fetchToken();
    _registerListeners();
  }

  // ── Permission ──────────────────────────────────────────────────────────────

  Future<void> _requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint(
        '[FCM] Permission: ${settings.authorizationStatus.name}');
  }

  // ── Token ───────────────────────────────────────────────────────────────────

  Future<void> _fetchToken() async {
    try {
      _fcmToken = await _fcm.getToken();
      debugPrint('[FCM] Token: $_fcmToken');
      // TODO: send token to your backend when user logs in
    } catch (e) {
      debugPrint('[FCM] Token fetch failed: $e');
    }

    // Refresh token whenever it rotates
    _fcm.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      debugPrint('[FCM] Token refreshed: $newToken');
      // TODO: re-send to backend
    });
  }

  // ── Listeners ───────────────────────────────────────────────────────────────

  void _registerListeners() {
    // Foreground presentation options (show banner + sound + badge even in fg)
    _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // 1. Foreground
    FirebaseMessaging.onMessage.listen((message) {
      debugPrint('[FCM] Foreground: ${message.notification?.title}');
      NotificationService.instance.handle(message);
    });

    // 2. Background → app opened via notification tap
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      debugPrint('[FCM] Opened via notification');
      NotificationService.instance.handle(message);
    });

    // 3. Terminated → app cold-started from notification tap
    _fcm.getInitialMessage().then((message) {
      if (message != null) {
        debugPrint('[FCM] Cold-start via notification');
        NotificationService.instance.handle(message);
      }
    });

    // 4. Background isolate handler (must be top-level function)
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  }
}
