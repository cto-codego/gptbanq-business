import 'package:flutter/material.dart';

class Application {
  // ✅ Used as a global navigator key
  // lets you push routes, dialogs, or overlays from anywhere (no context needed)
  static final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();

  // ✅ Optional fields — safe to keep if used elsewhere in your app
  static String isBioMetric = '';
  static bool isBiometricsSupported = true;
  static String accountId = '';
  static bool isPassportProof = false;
}
