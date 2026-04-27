import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:gptbanqbusiness/networking/app_config.dart';
import 'package:gptbanqbusiness/networking/network_manager.dart';
import 'package:gptbanqbusiness/utils/strings.dart';
import 'package:gptbanqbusiness/utils/connectionStatusSingleton.dart';
import 'package:gptbanqbusiness/utils/device_info.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

class AnalyticsService {
  AnalyticsService._();

  static const String _notFoundValue = 'not found';

  static final AnalyticsService instance = AnalyticsService._();

  final List<Map<String, dynamic>> _pendingEvents = [];
  final Connectivity _connectivity = Connectivity();
  final UserDataManager _userDataManager = UserDataManager();

  bool _initialized = false;
  bool _flushInProgress = false;
  String _sessionId = '';
  String _appVersion = '';
  String? _lastCountry;
  String? _lastCity;
  String? _lastLatitude;
  String? _lastLongitude;
  DateTime? _lastLocationLookupAt;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _sessionId = const Uuid().v4();
    _appVersion = await _readAppVersion();
  }

  void trackScreenView({
    required String screen,
    String? previousScreen,
    required int durationMs,
  }) {
    unawaited(_queueScreenView(
      screen: screen,
      previousScreen: previousScreen,
      durationMs: durationMs,
    ));
  }

  Future<void> _queueScreenView({
    required String screen,
    String? previousScreen,
    required int durationMs,
  }) async {
    await initialize();

    final event = await _buildScreenViewEvent(
      screen: screen,
      previousScreen: previousScreen,
      durationMs: durationMs,
    );

    _pendingEvents.add(event);
    await _flushPendingEvents();
  }

  Future<Map<String, dynamic>> _buildScreenViewEvent({
    required String screen,
    String? previousScreen,
    required int durationMs,
  }) async {
    final deviceInfo = await DeviceInfo().getDeviceInfo();
    final authContext = await _readAuthContext();
    final locale = WidgetsBinding.instance.platformDispatcher.locale;
    final location = await _readLocationContext();
    final networkType = await _readNetworkType();

    return {
      'event_type': 'screen_view',
      'screen': screen,
      'previous_screen': _optionalText(previousScreen),
      'uname': _optionalText(authContext.userName),
      'email': _optionalText(authContext.email),
      'session_id': _sessionId,
      'client_ts': DateTime.now().toUtc().toIso8601String(),
      'duration_ms': durationMs < 0 ? 0 : durationMs,
      'device_type': Platform.isAndroid ? 'android' : 'ios',
      'device_model': _readDeviceModel(deviceInfo),
      'os_version': _readOsVersion(deviceInfo),
      'app_version': _appVersion,
      'locale': _localeToString(locale),
      'network_type': networkType,
      'country': _optionalText(location['country']),
      'city': _optionalText(location['city']),
      'latitude': _optionalValue(location['latitude']),
      'longitude': _optionalValue(location['longitude']),
    };
  }

  Future<void> _flushPendingEvents() async {
    if (_flushInProgress || _pendingEvents.isEmpty) return;
    _flushInProgress = true;

    try {
      while (_pendingEvents.isNotEmpty) {
        final isOnline = await ConnectionStatusSingleton.getInstance()
            .isConnectedToInternet(isFromSync: true);
        if (!isOnline) return;

        final event = _pendingEvents.first;
        final authContext = await _readAuthContext();

        final response = _hasAnalyticsAuth(authContext)
            ? await NetworkManager().callApi(
                method: HttpMethod.Post,
                urlEndPoint: AppConfig.analyticsTrack,
                fullUrl:
                    '${AppConfig.analyticsBaseUrl}${AppConfig.analyticsTrack}',
                body: _buildAnalyticsRequestBody(event, authContext),
              )
            : await _sendLegacyLocationEvent(event, authContext);

        final statusCode = response?.statusCode ?? 0;
        if (statusCode < 200 || statusCode >= 300) {
          debugPrint('analytics track failed: ${response?.data}');
          return;
        }

        final responseData = response?.data;
        if (responseData is String && responseData.isNotEmpty) {
          try {
            debugPrint('analytics track response: ${jsonDecode(responseData)}');
          } catch (_) {
            debugPrint('analytics track response: $responseData');
          }
        } else {
          debugPrint('analytics track response: $responseData');
        }

        _pendingEvents.removeAt(0);
      }
    } finally {
      _flushInProgress = false;
    }
  }

  Map<String, dynamic> _buildAnalyticsRequestBody(
    Map<String, dynamic> event,
    _AnalyticsAuthContext authContext,
  ) {
    return {
      'authkey': AppConfig.authKey,
      'secretkey': AppConfig.secretKey,
      'whitelablel': AppConfig.whiteLabel,
      'uname': _optionalText(authContext.userName),
      'email': _optionalText(authContext.email),
      'app_version': _appVersion,
      'user_id': authContext.userId,
      'token': authContext.token,
      'events': [event],
    };
  }

  Future<_AnalyticsAuthContext> _readAuthContext() async {
    final userId = await _safeGetString(_userDataManager.getUserId);
    final token = await _safeGetString(_userDataManager.getToken);
    final email = await _safeGetString(_userDataManager.getUserEmail);
    final userName = await _safeGetString(_userDataManager.getUserNameData);

    return _AnalyticsAuthContext(
      userId: _normalizeAuthField(userId),
      token: _normalizeAuthField(token),
      email: _normalizeAuthField(email),
      userName: _normalizeAuthField(userName),
    );
  }

  bool _hasAnalyticsAuth(_AnalyticsAuthContext authContext) {
    return authContext.userId != null && authContext.token != null;
  }

  Future<dynamic> _sendLegacyLocationEvent(
    Map<String, dynamic> event,
    _AnalyticsAuthContext authContext,
  ) async {
    final location = await _readLocationContext();
    final body = {
      'uname': _optionalText(authContext.userName),
      'user_id': _optionalText(authContext.userId),
      'whitelabel_id': AppConfig.whiteLabel,
      'email': _optionalText(authContext.email),
      'longs': _optionalText(location['longitude']),
      'lat': _optionalText(location['latitude']),
      'screen': _optionalText(event['screen']),
    };

    debugPrint('analytics fallback to legacy location api: $body');
    return NetworkManager().callApi(
      userBaseUrl2: true,
      method: HttpMethod.Post,
      body: body,
      urlEndPoint: AppConfig.userCurrentLocation,
    );
  }

  Future<Map<String, dynamic>> _readLocationContext() async {
    final storedLocation = await _readStoredOrLiveLocation();
    final latitude = storedLocation.latitude;
    final longitude = storedLocation.longitude;

    final parsedLatitude = double.tryParse(latitude ?? '');
    final parsedLongitude = double.tryParse(longitude ?? '');

    if (parsedLatitude == null || parsedLongitude == null) {
      _lastCountry = null;
      _lastCity = null;
      _lastLatitude = null;
      _lastLongitude = null;
      _lastLocationLookupAt = null;
      return {
        'country': _notFoundValue,
        'city': _notFoundValue,
        'latitude': _notFoundValue,
        'longitude': _notFoundValue,
      };
    }

    final shouldRefreshGeo = _lastCountry == null ||
        _lastCity == null ||
        _lastLatitude != latitude ||
        _lastLongitude != longitude ||
        _lastLocationLookupAt == null ||
        DateTime.now().difference(_lastLocationLookupAt!) >
            const Duration(minutes: 5);

    if (shouldRefreshGeo) {
      try {
        final placemarks =
            await placemarkFromCoordinates(parsedLatitude, parsedLongitude);
        if (placemarks.isNotEmpty) {
          final placemark = placemarks.first;
          _lastCountry = placemark.isoCountryCode ?? placemark.country;
          _lastCity = placemark.locality ?? placemark.subAdministrativeArea;
        }
      } catch (e) {
        debugPrint('analytics reverse geocode failed: $e');
      }

      _lastLatitude = latitude;
      _lastLongitude = longitude;
      _lastLocationLookupAt = DateTime.now();
    }

    return {
      'country': _lastCountry,
      'city': _lastCity,
      'latitude': parsedLatitude,
      'longitude': parsedLongitude,
    };
  }

  Future<_StoredLocation> _readStoredOrLiveLocation() async {
    var latitude = _normalizeAuthField(
      await _safeGetString(_userDataManager.getLetData),
    );
    var longitude = _normalizeAuthField(
      await _safeGetString(_userDataManager.getLongData),
    );

    final hasStoredLocation =
        double.tryParse(latitude ?? '') != null &&
            double.tryParse(longitude ?? '') != null;
    if (hasStoredLocation) {
      return _StoredLocation(latitude: latitude, longitude: longitude);
    }

    final liveLocation = await _readLiveLocation();
    if (liveLocation == null) {
      return const _StoredLocation(latitude: null, longitude: null);
    }

    latitude = liveLocation.latitude.toString();
    longitude = liveLocation.longitude.toString();

    _userDataManager.setLetDataSave(latitude);
    _userDataManager.setLongDataSave(longitude);

    return _StoredLocation(latitude: latitude, longitude: longitude);
  }

  Future<Position?> _readLiveLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      final permission = await Geolocator.checkPermission();
      final hasPermission = permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
      if (!hasPermission) return null;

      return Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      debugPrint('analytics live location read failed: $e');
      return null;
    }
  }

  Future<String> _readNetworkType() async {
    try {
      final results = await _connectivity.checkConnectivity();
      for (final result in results) {
        if (result != ConnectivityResult.none) {
          return result.name;
        }
      }
      return ConnectivityResult.none.name;
    } catch (_) {
      return 'unknown';
    }
  }

  Future<String?> _safeGetString(Future<String> Function() reader) async {
    try {
      return await reader();
    } catch (_) {
      return null;
    }
  }

  Future<String> _readAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final version = packageInfo.version.trim();
      if (version.isNotEmpty) {
        return version;
      }
    } catch (_) {}

    return Strings.appVersion;
  }

  String? _normalizeAuthField(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _stringValue(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  dynamic _optionalValue(dynamic value) {
    if (value == null) return _notFoundValue;
    if (value is String && value.trim().isEmpty) return _notFoundValue;
    return value;
  }

  String _optionalText(dynamic value) {
    final stringValue = _stringValue(value).trim();
    return stringValue.isEmpty ? _notFoundValue : stringValue;
  }

  String _readDeviceModel(Map<String, dynamic> deviceInfo) {
    if (Platform.isAndroid) {
      return '${deviceInfo['manufacturer'] ?? ''} ${deviceInfo['model'] ?? ''}'
          .trim();
    }

    return '${deviceInfo['name'] ?? ''} ${deviceInfo['model'] ?? ''}'.trim();
  }

  String _readOsVersion(Map<String, dynamic> deviceInfo) {
    if (Platform.isAndroid) {
      return 'Android ${deviceInfo['version.release'] ?? ''}'.trim();
    }

    return '${deviceInfo['systemName'] ?? 'iOS'} '
            '${deviceInfo['systemVersion'] ?? ''}'
        .trim();
  }

  String _localeToString(Locale locale) {
    if ((locale.countryCode ?? '').isEmpty) {
      return locale.languageCode;
    }
    return '${locale.languageCode}-${locale.countryCode}';
  }
}

class _AnalyticsAuthContext {
  const _AnalyticsAuthContext({
    required this.userId,
    required this.token,
    required this.email,
    required this.userName,
  });

  final String? userId;
  final String? token;
  final String? email;
  final String? userName;
}

class _StoredLocation {
  const _StoredLocation({required this.latitude, required this.longitude});

  final String? latitude;
  final String? longitude;
}