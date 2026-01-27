import 'dart:async';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' as Loc;
import 'package:permission_handler/permission_handler.dart';

import 'package:gptbanqbusiness/Models/application.dart';
import 'package:gptbanqbusiness/Screens/Splash_screen/splash_screen.dart';

class LocationService with WidgetsBindingObserver {
  LocationService();

  Loc.LocationData? currentLocation;

  final Loc.Location _loc = Loc.Location();
  StreamSubscription<Loc.LocationData>? _locSub;
  StreamSubscription<Position>? _geoSub;

  // --------------------------------------------------
  // Public API (function names remain unchanged)
  // --------------------------------------------------

  Future<void> check() async {
    WidgetsBinding.instance.addObserver(this);
    final ok = await _ensurePermissionAndService();
    if (!ok) _routeToSplash();
  }

  /// Foreground location tracking (using location package)
  getCurrentLocation() async {
    final ok = await _ensurePermissionAndService();
    if (!ok) return;

    try {
      // One-shot
      final first = await _loc.getLocation();
      currentLocation = first;
      _persistLatLong(first.latitude, first.longitude);

      // Continuous updates
      await _locSub?.cancel();
      _locSub = _loc.onLocationChanged.listen((newLoc) {
        currentLocation = newLoc;
        _persistLatLong(newLoc.latitude, newLoc.longitude);
        debugPrint('📍 location(onLocationChanged): $newLoc');
      });
    } catch (e, st) {
      debugPrint('getCurrentLocation error: $e\n$st');
    }
  }

  /// Background-friendly stream (using Geolocator)
  Future<void> getbgcurruntlocation() async {
    final ok = await _ensurePermissionAndService();
    if (!ok) return;

    try {
      // ✅ Use new `settings` parameter — no deprecated API
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      );
      _persistLatLong(pos.latitude, pos.longitude);

      await _geoSub?.cancel();
      const locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 25,
      );
      _geoSub = Geolocator.getPositionStream(locationSettings: locationSettings)
          .listen((position) {
        _persistLatLong(position.latitude, position.longitude);
        debugPrint('📍 current location (stream): $position');
      }, onError: (err) {
        debugPrint('Geolocator stream error: $err');
      });
    } catch (e, st) {
      debugPrint('getbgcurruntlocation error: $e\n$st');
    }
  }

  // --------------------------------------------------
  // Private helpers
  // --------------------------------------------------

  void _persistLatLong(double? lat, double? lon) {
    if (lat == null || lon == null) return;

    // Save via UserDataManager
    final userData = UserDataManager();
    userData.setLetDataSave(lat.toString());
    userData.setLongDataSave(lon.toString());
    debugPrint('💾 Location saved: lat=$lat, long=$lon');
  }

  Future<bool> _ensurePermissionAndService() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      final serviceReq = await _loc.requestService();
      if (!serviceReq) return false;
    }

    final status = await Permission.location.status;
    if (status.isDenied) {
      final req = await Permission.location.request();
      if (!req.isGranted) return false;
    }
    if (await Permission.location.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }

    var gp = await Geolocator.checkPermission();
    if (gp == LocationPermission.denied) {
      gp = await Geolocator.requestPermission();
    }
    if (gp == LocationPermission.denied ||
        gp == LocationPermission.deniedForever) {
      return false;
    }

    await _loc.changeSettings(
      accuracy: Loc.LocationAccuracy.high,
      interval: 2000,
      distanceFilter: 10,
    );
    return true;
  }

  void _routeToSplash() {
    final nav = Application.navKey.currentState;
    if (nav == null) return;
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const SplashScreen()),
          (route) => false,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.detached) {
      _cleanupStreams();
    }
  }

  Future<void> _cleanupStreams() async {
    await _locSub?.cancel();
    await _geoSub?.cancel();
    _locSub = null;
    _geoSub = null;
  }

  Future<void> disposeService() async {
    await _cleanupStreams();
    WidgetsBinding.instance.removeObserver(this);
  }

// Keep old placeholder for API compatibility
// Future sendlocation(String lat, long) async {}
}

// Keeps same placeholder for backward compatibility
class awit {}
