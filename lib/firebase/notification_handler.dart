// lib/firebase/notification_handler.dart
//
// Top-level background message handler required by firebase_messaging.
// Must be a top-level function annotated with @pragma('vm:entry-point').
// Registered once in FirebaseService._registerListeners().

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  final data = message.data;
  final category = data['category']?.toString();

  debugPrint('[FCM BG] category: $category');

  // Minimal background work only — no UI, no heavy computation.
  // Navigation / UI must be deferred to foreground via onMessageOpenedApp.
  if (category == 'current-location') {
    // Location fetch commented out intentionally.
    // LocationService().getbgcurruntlocation();
  }
}
