import 'dart:async';

import 'package:gptbanqbusiness/Screens/dashboard/bloc/dashboard_bloc.dart';
import 'package:gptbanqbusiness/cutom_weidget/notification_pop.dart';
import 'package:gptbanqbusiness/cutom_weidget/trx_biometric_confirmation_popup.dart';
import 'package:gptbanqbusiness/utils/location_serveci.dart';
import 'package:gptbanqbusiness/utils/permissions/permission_manager.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:gptbanqbusiness/utils/webview_screen.dart';
import 'package:gptbanqbusiness/widgets/toast/custom_toast.dart';
import 'package:gptbanqbusiness/widgets/toast/default_custom_dialog_widget.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' as loc;
import 'package:permission_handler/permission_handler.dart';

class DashboardPushNotificationSection {
  DashboardPushNotificationSection({
    required this.context,
    required this.dashboardBloc,
    required this.isMounted,
  });

  final BuildContext context;
  final DashboardBloc dashboardBloc;
  final bool Function() isMounted;

  StreamSubscription<RemoteMessage>? _onMessageSubscription;
  StreamSubscription<RemoteMessage>? _onOpenedAppSubscription;
  StreamSubscription<DashboardState>? _dashboardStateSubscription;
  final Set<String> _processedActionKeys = <String>{};
  bool _waitingForActionStatus = false;
  _DashboardPendingStateType? _pendingStateType;
  _PendingResultSnapshot? _pendingSnapshot;

  Future<void> initialize() async {
    _onMessageSubscription = FirebaseMessaging.onMessage.listen(
      _handleFirebaseMessage,
    );

    _onOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleFirebaseMessage,
    );

    _dashboardStateSubscription =
        dashboardBloc.stream.listen(_handleDashboardState);
  }

  void _handleDashboardState(DashboardState state) {
    if (!_waitingForActionStatus || !isMounted() || (state.isloading ?? false)) {
      return;
    }

    if (_pendingStateType == _DashboardPendingStateType.transactionApproved) {
      final status = state.transactionApprovedModel?.status;
      final message = state.transactionApprovedModel?.message ?? '';
      final currentSnapshot = _PendingResultSnapshot(status: status, message: message);
      if (status == null || status == 222 || currentSnapshot == _pendingSnapshot) {
        return;
      }

      _consumePendingAction(status: status, message: message);
      return;
    }

    if (_pendingStateType == _DashboardPendingStateType.statusModel) {
      final status = state.statusModel?.status;
      final message = state.statusModel?.message ?? '';
      final currentSnapshot = _PendingResultSnapshot(status: status, message: message);
      if (status == null || status == 222 || currentSnapshot == _pendingSnapshot) {
        return;
      }

      _consumePendingAction(status: status, message: message);
    }
  }

  void _consumePendingAction({required int status, required String message}) {
    _waitingForActionStatus = false;
    _pendingStateType = null;
    _pendingSnapshot = null;

    if (status == 0) {
      CustomToast.showError(
        context,
        'Sorry!',
        message.isNotEmpty ? message : 'Transaction failed',
      );
      Navigator.pushNamedAndRemoveUntil(context, 'dashboard', (r) => false);
      return;
    }

    if (status == 1) {
      CustomToast.showSuccess(
        context,
        'Hey!',
        message.isNotEmpty ? message : 'Transaction completed',
      );
      Navigator.pushNamedAndRemoveUntil(context, 'dashboard', (r) => false);
    }
  }

  void _setPendingStatusWatch(_DashboardPendingStateType type) {
    _waitingForActionStatus = true;
    _pendingStateType = type;

    if (type == _DashboardPendingStateType.transactionApproved) {
      _pendingSnapshot = _PendingResultSnapshot(
        status: dashboardBloc.state.transactionApprovedModel?.status,
        message: dashboardBloc.state.transactionApprovedModel?.message ?? '',
      );
      return;
    }

    _pendingSnapshot = _PendingResultSnapshot(
      status: dashboardBloc.state.statusModel?.status,
      message: dashboardBloc.state.statusModel?.message ?? '',
    );
  }

  void _handleFirebaseMessage(RemoteMessage message) {
    final category = message.data['category']?.toString();
    if (category == null || category.isEmpty || !isMounted()) return;

    _routeCategoryAction(message);
  }

  void _routeCategoryAction(RemoteMessage message) {
    final data = message.data;
    final category = data['category']?.toString() ?? '';
    final uniqueId = data['unique_id']?.toString() ?? '';
    final title = message.notification?.title ?? 'Action Required';
    final body = message.notification?.body ?? '';

    final actionKey = '${category}_$uniqueId';
    if (category.startsWith('iban_confirm_') ||
        category == 'confirm_transaction' ||
        category == 'move_cryptoeur_to_iban' ||
        category == 'web_login_verified') {
      if (_processedActionKeys.contains(actionKey)) return;
      if (_processedActionKeys.length >= 200) _processedActionKeys.clear();
      _processedActionKeys.add(actionKey);
    }

    switch (category) {
      case 'deposit_iban':
        dashboardBloc.add(DashboarddataEvent());
        break;

      case 'iban_confirm_transaction':
        _openApprovePopup(
          title: title,
          body: body,
          onConfirm: () {
            _closeOpenDialog();
            _setPendingStatusWatch(_DashboardPendingStateType.statusModel);
            dashboardBloc.add(ApproveMoveWalletsEvent(
              uniqueId: uniqueId,
              completed: 'Completed',
            ));
          },
          onDecline: () {
            _closeOpenDialog();
            _setPendingStatusWatch(_DashboardPendingStateType.statusModel);
            dashboardBloc.add(ApproveMoveWalletsEvent(
              uniqueId: uniqueId,
              completed: 'Canceled',
            ));
          },
        );
        break;

      case 'confirm_transaction':
        _openApprovePopup(
          title: title,
          body: body,
          onConfirm: () {
            _closeOpenDialog();
            _setPendingStatusWatch(
              _DashboardPendingStateType.transactionApproved,
            );
            dashboardBloc.add(ApproveTransactionEvent(
              uniqueId: uniqueId,
              completed: 'Completed',
            ));
          },
          onDecline: () {
            _closeOpenDialog();
            _setPendingStatusWatch(
              _DashboardPendingStateType.transactionApproved,
            );
            dashboardBloc.add(ApproveTransactionEvent(
              uniqueId: uniqueId,
              completed: 'Canceled',
            ));
          },
        );
        break;

      case 'move_cryptoeur_to_iban':
        _openApprovePopup(
          title: title,
          body: body,
          onConfirm: () {
            _closeOpenDialog();
            _setPendingStatusWatch(_DashboardPendingStateType.statusModel);
            dashboardBloc.add(ApproveEurotoIbanEvent(
              uniqueId: uniqueId,
              completed: 'Completed',
            ));
          },
          onDecline: () {
            _closeOpenDialog();
            _setPendingStatusWatch(_DashboardPendingStateType.statusModel);
            dashboardBloc.add(ApproveEurotoIbanEvent(
              uniqueId: uniqueId,
              completed: 'Canceled',
            ));
          },
        );
        break;

      case 'iban_confirm_transaction_crypto':
        _openApprovePopup(
          title: title,
          body: body,
          onConfirm: () {
            _closeOpenDialog();
            _setPendingStatusWatch(_DashboardPendingStateType.statusModel);
            dashboardBloc.add(ApproveEurotoCryptoEvent(
              uniqueId: uniqueId,
              completed: 'Completed',
            ));
          },
          onDecline: () {
            _closeOpenDialog();
            _setPendingStatusWatch(_DashboardPendingStateType.statusModel);
            dashboardBloc.add(ApproveEurotoCryptoEvent(
              uniqueId: uniqueId,
              completed: 'Canceled',
            ));
          },
        );
        break;

      case 'web_login_verified':
        _openApprovePopup(
          title: title,
          body: body,
          onConfirm: () {
            _closeOpenDialog();
            _setPendingStatusWatch(_DashboardPendingStateType.statusModel);
            dashboardBloc.add(ApproveBrowserLoginEvent(
              uniqueId: uniqueId,
              loginStatus: 1,
            ));
          },
          onDecline: () {
            _closeOpenDialog();
            _setPendingStatusWatch(_DashboardPendingStateType.statusModel);
            dashboardBloc.add(ApproveBrowserLoginEvent(
              uniqueId: uniqueId,
              loginStatus: 3,
            ));
          },
        );
        break;

      case 'trx_biometric_confirmation':
        if (uniqueId.isEmpty) break;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TrxConfirmationScreen(uniqueId: uniqueId),
          ),
        );
        break;

      case 'request_for_sessiondata':
        if (uniqueId.isNotEmpty) {
          dashboardBloc.add(RequestForSessionDataEvent(uniqueId: uniqueId));
        }
        break;

      case 'custom_open_link':
        final url = (data['url'] ?? '').toString();
        final customTitle = (data['title'] ?? '').toString();
        final customBody = (data['body'] ?? '').toString();

        DefaultCustomDialogWidget.showWarningDialog(
          context: context,
          title: customTitle,
          subTitle: customBody,
          btnCancelText: 'Cancel',
          btnOkText: url.isNotEmpty ? 'View' : 'Ok',
          btnOkOnPress: url.isNotEmpty
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WebViewScreen(url: url),
                    ),
                  );
                }
              : null,
        );
        break;

      case 'ticket_chat':
        if (uniqueId.isNotEmpty) {
          dashboardBloc.add(DashboarddataEvent());
          dashboardBloc.add(checkcardEvent());
        }
        break;

      case 'device_info':
        _handleDeviceInfo();
        break;

      case 'current-location':
      case 'user_current_location':
        _handleLocation();
        break;

      default:
        debugPrint('[Dashboard Push] Unhandled category: $category');
    }
  }

  void _openApprovePopup({
    required String title,
    required String body,
    required VoidCallback onConfirm,
    required VoidCallback onDecline,
  }) {
    ApproveNotfications.approveTransaction(
      context: context,
      title: title,
      body: body,
      onConfirm: onConfirm,
      onDecline: onDecline,
    );
  }

  void _closeOpenDialog() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleDeviceInfo() async {
    final userDeviceInfo = UserDataManager().getUserDeviceInfo();

    if (userDeviceInfo.toString().isNotEmpty) {
      dashboardBloc.add(DeviceInfoEvent());
      return;
    }

    try {
      await PermissionManager.checkAndRequestPermissions(
        context,
        onDataCollected: (jsonData) {
          UserDataManager().userDeviceInfoSave(jsonData.toString());
        },
      );
      dashboardBloc.add(DeviceInfoEvent());
    } catch (_) {
      dashboardBloc.add(DashboarddataEvent());
    }
  }

  Future<void> _handleLocation() async {
    try {
      PermissionStatus status = await Permission.location.status;

      if (status.isDenied || status.isRestricted || status.isLimited) {
        await PermissionManager.checkAndRequestPermissions(
          context,
          onDataCollected: (jsonData) {
            UserDataManager().userDeviceInfoSave(jsonData.toString());
          },
        );
        status = await Permission.location.status;
      }

      if (status.isPermanentlyDenied) {
        await openAppSettings();
        return;
      }

      if (!status.isGranted) return;

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        final location = loc.Location();
        final turnedOn = await location.requestService();
        if (!turnedOn) return;
      }

      await LocationService().getCurrentLocation();
      dashboardBloc.add(UserLocationEvent(screen: 'dashboard'));
    } catch (e) {
      debugPrint('location flow failed: $e');
    }
  }

  void dispose() {
    _onMessageSubscription?.cancel();
    _onOpenedAppSubscription?.cancel();
    _dashboardStateSubscription?.cancel();
  }
}

enum _DashboardPendingStateType { statusModel, transactionApproved }

class _PendingResultSnapshot {
  const _PendingResultSnapshot({required this.status, required this.message});

  final int? status;
  final String message;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _PendingResultSnapshot &&
        other.status == status &&
        other.message == message;
  }

  @override
  int get hashCode => Object.hash(status, message);
}


