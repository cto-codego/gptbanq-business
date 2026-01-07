part of 'transfer_bloc.dart';

@immutable
class TransferEvent {}

class binficarylistEvent extends TransferEvent {
  final String ibanId;

  binficarylistEvent({required this.ibanId});
}

class AddExternalbenficaryEvent extends TransferEvent {
  final String? firstname, lastname, bic, image, email, iban, companyname, type;

  AddExternalbenficaryEvent(
      {this.email,
      this.iban,
      this.image,
      this.firstname,
      this.bic,
      this.lastname,
      this.companyname,
      this.type});
}

class SendmoneyEvent extends TransferEvent {
  final String? refrence, uniquid, amount, paymentoption, iban;

  SendmoneyEvent(
      {this.amount,
      this.refrence,
      this.uniquid,
      this.paymentoption,
      this.iban});
}

class SwipconfirmEvent extends TransferEvent {
  final String? uniqueId;

  SwipconfirmEvent({this.uniqueId});
}

class DeleteBeneficiaryEvent extends TransferEvent {
  final String? uniqueId;

  DeleteBeneficiaryEvent({this.uniqueId});
}

class ApproveibanTransactionEvent extends TransferEvent {
  final String completed, lat, long, uniqueId;

  ApproveibanTransactionEvent(
      {required this.completed,
      required this.lat,
      required this.long,
      required this.uniqueId});
}

class ApproveibanSwiftTransactionEvent extends TransferEvent {
  final String completed, lat, long, uniqueId;

  ApproveibanSwiftTransactionEvent(
      {required this.completed,
      required this.lat,
      required this.long,
      required this.uniqueId});
}

class SepatypesEvent extends TransferEvent {}

class RegulaupdateBiometric extends TransferEvent {
  final String? facematch, kycid, userimage;

  RegulaupdateBiometric({this.facematch, this.kycid, this.userimage});
}

class getibanlistEvent extends TransferEvent {
  final String beneficiaryId;

  getibanlistEvent({required this.beneficiaryId});
}

class GetSwiftCountryListEvent extends TransferEvent {}

class GetDynamicBeneficiaryFieldListEvent extends TransferEvent {
  final String country, currency, accountType;

  GetDynamicBeneficiaryFieldListEvent(
      {required this.country,
      required this.currency,
      required this.accountType});
}

class AddDynamicBeneficiaryEvent extends TransferEvent {
  final String? country,
      currency,
      accountType,
      recipientCountry,
      image,
      beneficiaryIdentificationType,
      beneficiaryIdentificationValue;
  final Map<String, dynamic> dynamicFrom;

  AddDynamicBeneficiaryEvent({
    required this.country,
    required this.currency,
    required this.accountType,
    required this.recipientCountry,
    required this.dynamicFrom,
    this.image,
    this.beneficiaryIdentificationType,
    this.beneficiaryIdentificationValue,
  });
}

class SwiftSendmoneyEvent extends TransferEvent {
  final String? refrence,
      uniquid,
      amount,
      paymentoption,
      iban,
      sendNotification,
      seOnSession,
      paymentCode;
  final int? swiftShared;

  SwiftSendmoneyEvent({
    this.amount,
    this.refrence,
    this.uniquid,
    this.paymentoption,
    this.iban,
    this.swiftShared,
    this.seOnSession,
    this.paymentCode,
    this.sendNotification,
  });
}

class GetSwiftPaymentCodeEvent extends TransferEvent {
  final String id;

  GetSwiftPaymentCodeEvent({
    required this.id,
  });
}
