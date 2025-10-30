import 'package:bloc/bloc.dart';
import 'package:gptbanqbusiness/Models/user_status/user_app_status_model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart'; // kDebugMode
import 'package:flutter/material.dart'; // debugPrint
import 'package:local_auth/local_auth.dart';
import 'package:location/location.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../Models/application.dart';
import '../../utils/connectivity_manager.dart';
import '../../utils/user_data_manager.dart';
import 'app_respotary.dart';

part 'app_event.dart';

part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc() : super(AppState.init()) {
    on<UserstatusEvent>(_onUserStatus);
  }

  final AppRespo appRespo = AppRespo();

  /// Entry point for “check user/app status” flow.
  Future<void> _onUserStatus(
      UserstatusEvent event, Emitter<AppState> emit) async {
    await _seedDeviceFlags();

    final online = await _hasNetwork();
    ConnectivityManager.isNetworkAvailable =
        online; // legacy flag for other layers
    if (!online) {
      emit(NoNetworkState());
      return;
    }

    // Fetch server-driven app/user status
    final s = await appRespo.getUserStatus();

    // Server-driven theming
    _saveThemeColors(s);

    // Enforce location only when not hidden by server
    if ((s.locationhide ?? 0) == 0) {
      final locReady = await _ensureLocationReady();
      if (!locReady) {
        emit(locationdenied());
        return;
      }
    }

    // Persist any guidance text for downstream screens
    _saveStatusMessageIfAny(s);

    // Route to screen by status code
    emit(_mapStatusToState(s.status));
  }

  /// Seed device capability flags (biometrics on/off).
  Future<void> _seedDeviceFlags() async {
    final la = LocalAuthentication();
    Application.isBiometricsSupported = await la.canCheckBiometrics;

    // If your app reads this toggle elsewhere, keep it synced.
    Application.isBioMetric = await UserDataManager().getIsUsingBiometricAuth();
  }

  /// Network policy:
  /// - Release: ONLY wifi or mobile are online.
  /// - Debug: any non-none transport is online; log which one.
  Future<bool> _hasNetwork() async {
    final result = await Connectivity().checkConnectivity();

    // Log the raw transport in debug builds
    if (kDebugMode) {
      debugPrint('[NET] Connectivity result: $result');
    }

    // Accept all in debug except none
    if (kDebugMode) {
      return result != ConnectivityResult.none;
    }

    // Stricter in release
    return result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi;
  }

  /// Save dynamic theme colors from server, if provided.
  void _saveThemeColors(UserAppStatusModel s) {
    final btn = s.button;
    if (btn == null) return;
    final udm = UserDataManager();
    udm.darkButtonColorSave(btn.appDarkButtonColor!);
    udm.lightButtonColorSave(btn.appLightButtonColor!);
    udm.transferButtonColorSave(btn.transferButtonColor!);
    udm.depositButtonColorSave(btn.depositButtonColor!);
  }

  /// Save message/email to show on upcoming screens.
  void _saveStatusMessageIfAny(UserAppStatusModel s) {
    if (s.status == 1 && (s.email ?? '').isNotEmpty) {
      UserDataManager().statusMessageSave('${s.email}');
      return;
    }
    if ((s.message ?? '').isNotEmpty) {
      UserDataManager().statusMessageSave('${s.message}');
    }
    if ((s.title ?? '').isNotEmpty) {
      UserDataManager().statusTitleSave('${s.title}');
    }
  }

  /// Location gate used only when server requires location (locationhide == 0).
  Future<bool> _ensureLocationReady() async {
    final loc = Location();
    final serviceEnabled = await loc.serviceEnabled();
    if (!serviceEnabled) return false;

    final status = await Permission.location.status;
    if (status.isGranted) return true;

    // Match original behavior: any non-granted is denied
    return false;
  }

  /// Map backend status code -> UI state.
  /// Add new cases here as product grows.
  AppState _mapStatusToState(int? status) {
    switch (status) {
      case 0:
        return WelcomeScreenState();
      case 1:
        return SignUpUserInfoPage1ScreenState();
      case 2:
        return FirstKYCScreenState();
      case 3:
        return SetPinScreenState();
      case 4:
        return GetUserPinScreenState();
      case 10:
        return LockScreenState();
      case 20:
        return UpdateDocScreenState();
      case 50:
        return UnderMaintenanceState();
      default:
        return WelcomeScreenState();
    }
  }
}
