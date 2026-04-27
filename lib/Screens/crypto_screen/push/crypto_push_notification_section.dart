import 'dart:async';

import 'package:gptbanqbusiness/Screens/crypto_screen/bloc/crypto_bloc.dart';
import 'package:gptbanqbusiness/cutom_weidget/notification_pop.dart';
import 'package:gptbanqbusiness/widgets/toast/custom_toast.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class CryptoPushNotificationSection {
  CryptoPushNotificationSection({
    required this.context,
    required this.cryptoBloc,
    required this.isMounted,
  });

  final BuildContext context;
  final CryptoBloc cryptoBloc;
  final bool Function() isMounted;

  StreamSubscription<RemoteMessage>? _onMessageSubscription;
  StreamSubscription<RemoteMessage>? _onOpenedAppSubscription;
  StreamSubscription<CryptoState>? _cryptoStateSubscription;
  final Set<String> _processedActionKeys = <String>{};
  bool _waitingForActionStatus = false;
  _PendingResultSnapshot? _pendingSnapshot;

  Future<void> initialize() async {
    _onMessageSubscription = FirebaseMessaging.onMessage.listen(
      _handleFirebaseMessage,
    );

    _onOpenedAppSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _handleFirebaseMessage,
    );

    _cryptoStateSubscription = cryptoBloc.stream.listen(_handleCryptoState);
  }

  void _handleCryptoState(CryptoState state) {
    if (!_waitingForActionStatus || !isMounted() || (state.isloading ?? false)) return;

    final status = state.statusModel?.status;
    final message = state.statusModel?.message ?? '';
    final currentSnapshot = _PendingResultSnapshot(status: status, message: message);
    if (status == null || status == 222 || currentSnapshot == _pendingSnapshot) return;

    if (status == 0) {
      _waitingForActionStatus = false;
      _pendingSnapshot = null;
      CustomToast.showError(
        context,
        'Sorry!',
        message.isNotEmpty ? message : 'Transaction failed',
      );
      Navigator.pushNamedAndRemoveUntil(context, 'cryptoScreen', (r) => false);
      return;
    }

    if (status == 1) {
      _waitingForActionStatus = false;
      _pendingSnapshot = null;
      CustomToast.showSuccess(
        context,
        'Hey!',
        message.isNotEmpty ? message : 'Transaction completed',
      );
      Navigator.pushNamedAndRemoveUntil(context, 'cryptoScreen', (r) => false);
    }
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

    if (category != 'iban_confirm_transaction' &&
        category != 'confirm_transaction') {
      return;
    }

    final actionKey = '${category}_$uniqueId';
    if (_processedActionKeys.contains(actionKey)) return;
    if (_processedActionKeys.length >= 200) _processedActionKeys.clear();
    _processedActionKeys.add(actionKey);

    if (category == 'iban_confirm_transaction') {
      _openApprovePopup(
        title: title,
        body: body,
        onConfirm: () {
          _closeOpenDialog();
          _pendingSnapshot = _PendingResultSnapshot(
            status: cryptoBloc.state.statusModel?.status,
            message: cryptoBloc.state.statusModel?.message ?? '',
          );
          _waitingForActionStatus = true;
          cryptoBloc.add(ApproveMoveWalletsEvent(
            uniqueId: uniqueId,
            completed: 'Completed',
          ));
        },
        onDecline: () {
          _closeOpenDialog();
          _pendingSnapshot = _PendingResultSnapshot(
            status: cryptoBloc.state.statusModel?.status,
            message: cryptoBloc.state.statusModel?.message ?? '',
          );
          _waitingForActionStatus = true;
          cryptoBloc.add(ApproveMoveWalletsEvent(
            uniqueId: uniqueId,
            completed: 'Canceled',
          ));
        },
      );
      return;
    }

    _openApprovePopup(
      title: title,
      body: body,
      onConfirm: () {
        _closeOpenDialog();
        _pendingSnapshot = _PendingResultSnapshot(
          status: cryptoBloc.state.statusModel?.status,
          message: cryptoBloc.state.statusModel?.message ?? '',
        );
        _waitingForActionStatus = true;
        cryptoBloc.add(ApproveTransactionEvent(
          uniqueId: uniqueId,
          completed: 'Completed',
        ));
      },
      onDecline: () {
        _closeOpenDialog();
        _pendingSnapshot = _PendingResultSnapshot(
          status: cryptoBloc.state.statusModel?.status,
          message: cryptoBloc.state.statusModel?.message ?? '',
        );
        _waitingForActionStatus = true;
        cryptoBloc.add(ApproveTransactionEvent(
          uniqueId: uniqueId,
          completed: 'Canceled',
        ));
      },
    );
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

  void dispose() {
    _onMessageSubscription?.cancel();
    _onOpenedAppSubscription?.cancel();
    _cryptoStateSubscription?.cancel();
  }
}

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
