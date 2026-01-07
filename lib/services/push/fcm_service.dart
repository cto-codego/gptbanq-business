import 'package:firebase_messaging/firebase_messaging.dart';

import 'fcm_background.dart';
import 'push_router.dart';

class FcmService {
  FcmService._();

  static final FcmService I = FcmService._();

  final PushRouter _router = PushRouter();

  Future<void> init() async {
    // Permission
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // iOS foreground display
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    // BACKGROUND isolate
    FirebaseMessaging.onBackgroundMessage(
      firebaseMessagingBackgroundHandler,
    );

    // FOREGROUND (app open)
    FirebaseMessaging.onMessage.listen((message) {
      _router.route(message);
    });

    // BACKGROUND → OPENED BY TAP
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      _router.route(message);
    });

    // TERMINATED → OPENED BY TAP
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      _router.route(initial);
    }
  }
}
