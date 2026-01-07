import 'package:firebase_messaging/firebase_messaging.dart';
import 'push_action.dart';
import 'push_bus.dart';

class PushRouter {
  void route(RemoteMessage msg) {
    final data = msg.data;
    final category = data['category']?.toString();
    if (category == null) return;

    switch (category) {

      case 'deposit_iban':
      case 'ticket_chat':
        PushBus.I.emit(const RefreshDashboard());
        return;

      case 'trx_biometric_confirmation':
        final id = data['unique_id'];
        if (id != null) {
          PushBus.I.emit(OpenTransactionConfirmation(id.toString()));
        }
        return;

      case 'custom_open_link':
        PushBus.I.emit(OpenWebLink(
          (data['title'] ?? '').toString(),
          (data['body'] ?? '').toString(),
          (data['url'] ?? '').toString(),
        ));
        return;

      case 'confirm_transaction':
      case 'iban_confirm_transaction':
      case 'move_cryptoeur_to_iban':
      case 'iban_confirm_transaction_crypto':
        final id = data['unique_id'];
        if (id != null) {
          PushBus.I.emit(
            ShowApprovalUI(
              title: msg.notification?.title ?? '',
              body: msg.notification?.body ?? '',
              uniqueId: id.toString(),
              category: category,
            ),
          );
        }
        return;
    }
  }
}
