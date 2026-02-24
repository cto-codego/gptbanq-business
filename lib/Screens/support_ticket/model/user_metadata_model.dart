// To parse this JSON data, do
//
//     final userMetaDataModel = userMetaDataModelFromJson(jsonString);

import 'dart:convert';

UserMetaDataModel userMetaDataModelFromJson(String str) =>
    UserMetaDataModel.fromJson(json.decode(str));

String userMetaDataModelToJson(UserMetaDataModel data) =>
    json.encode(data.toJson());

class UserMetaDataModel {
  final int? status;
  final String? message;
  final Metdata? metdata;

  UserMetaDataModel({
    this.status,
    this.message,
    this.metdata,
  });

  factory UserMetaDataModel.fromJson(Map<String, dynamic> json) =>
      UserMetaDataModel(
        status: json["status"],
        message: json["message"],
        metdata:
            json["metdata"] == null ? null : Metdata.fromJson(json["metdata"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "metdata": metdata?.toJson(),
      };
}

class Metdata {
  final User? user;
  final List<Account>? accounts;
  final List<dynamic>? card;
  final List<CryptWalletBalance>? cryptWalletBalance;
  final List<AccountTransaction>? accountTransaction;
  final List<dynamic>? cardTransaction;
  final List<CryptoTransaction>? cryptoTransaction;

  Metdata({
    this.user,
    this.accounts,
    this.card,
    this.cryptWalletBalance,
    this.accountTransaction,
    this.cardTransaction,
    this.cryptoTransaction,
  });

  factory Metdata.fromJson(Map<String, dynamic> json) => Metdata(
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        accounts: json["accounts"] == null
            ? []
            : List<Account>.from(
                json["accounts"]!.map((x) => Account.fromJson(x))),
        card: json["card"] == null
            ? []
            : List<dynamic>.from(json["card"]!.map((x) => x)),
        cryptWalletBalance: json["crypt_wallet_balance"] == null
            ? []
            : List<CryptWalletBalance>.from(json["crypt_wallet_balance"]!
                .map((x) => CryptWalletBalance.fromJson(x))),
        accountTransaction: json["account_transaction"] == null
            ? []
            : List<AccountTransaction>.from(json["account_transaction"]!
                .map((x) => AccountTransaction.fromJson(x))),
        cardTransaction: json["card_transaction"] == null
            ? []
            : List<dynamic>.from(json["card_transaction"]!.map((x) => x)),
        cryptoTransaction: json["crypto_transaction"] == null
            ? []
            : List<CryptoTransaction>.from(json["crypto_transaction"]!
                .map((x) => CryptoTransaction.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "accounts": accounts == null
            ? []
            : List<dynamic>.from(accounts!.map((x) => x.toJson())),
        "card": card == null ? [] : List<dynamic>.from(card!.map((x) => x)),
        "crypt_wallet_balance": cryptWalletBalance == null
            ? []
            : List<dynamic>.from(cryptWalletBalance!.map((x) => x.toJson())),
        "account_transaction": accountTransaction == null
            ? []
            : List<dynamic>.from(accountTransaction!.map((x) => x.toJson())),
        "card_transaction": cardTransaction == null
            ? []
            : List<dynamic>.from(cardTransaction!.map((x) => x)),
        "crypto_transaction": cryptoTransaction == null
            ? []
            : List<dynamic>.from(cryptoTransaction!.map((x) => x.toJson())),
      };
}

class AccountTransaction {
  final String? transactionId;
  final String? paymentMode;
  final String? type;
  final String? reasonPayment;
  final String? amount;
  final String? status;
  final DateTime? created;

  AccountTransaction({
    this.transactionId,
    this.paymentMode,
    this.type,
    this.reasonPayment,
    this.amount,
    this.status,
    this.created,
  });

  factory AccountTransaction.fromJson(Map<String, dynamic> json) =>
      AccountTransaction(
        transactionId: json["transaction_id"],
        paymentMode: json["payment_mode"],
        type: json["type"],
        reasonPayment: json["reason_payment"],
        amount: json["amount"],
        status: json["status"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
      );

  Map<String, dynamic> toJson() => {
        "transaction_id": transactionId,
        "payment_mode": paymentMode,
        "type": type,
        "reason_payment": reasonPayment,
        "amount": amount,
        "status": status,
        "created": created?.toIso8601String(),
      };
}

class Account {
  final String? provider;
  final String? balance;
  final String? iban;
  final String? bic;

  Account({
    this.provider,
    this.balance,
    this.iban,
    this.bic,
  });

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        provider: json["provider"],
        balance: json["balance"],
        iban: json["iban"],
        bic: json["bic"],
      );

  Map<String, dynamic> toJson() => {
        "provider": provider,
        "balance": balance,
        "iban": iban,
        "bic": bic,
      };
}

class CryptWalletBalance {
  final String? coin;
  final String? balance;

  CryptWalletBalance({
    this.coin,
    this.balance,
  });

  factory CryptWalletBalance.fromJson(Map<String, dynamic> json) =>
      CryptWalletBalance(
        coin: json["coin"],
        balance: json["balance"],
      );

  Map<String, dynamic> toJson() => {
        "coin": coin,
        "balance": balance,
      };
}

class CryptoTransaction {
  final String? coin;
  final String? trxType;
  final dynamic transactionId;
  final String? status;
  final String? amount;
  final String? fees;
  final String? total;
  final String? description;
  final String? created;

  CryptoTransaction({
    this.coin,
    this.trxType,
    this.transactionId,
    this.status,
    this.amount,
    this.fees,
    this.total,
    this.description,
    this.created,
  });

  factory CryptoTransaction.fromJson(Map<String, dynamic> json) =>
      CryptoTransaction(
        coin: json["coin"],
        trxType: json["trx_type"],
        transactionId: json["transaction_id"],
        status: json["status"],
        amount: json["amount"],
        fees: json["fees"],
        total: json["total"],
        description: json["description"],
        created: json["created"],
      );

  Map<String, dynamic> toJson() => {
        "coin": coin,
        "trx_type": trxType,
        "transaction_id": transactionId,
        "status": status,
        "amount": amount,
        "fees": fees,
        "total": total,
        "description": description,
        "created": created,
      };
}

class User {
  final String? name;
  final String? surname;
  final String? email;
  final String? username;
  final String? phoneNumber;
  final String? accountType;
  final String? nationality;
  final String? residency;
  final String? kycStatus;
  final String? accountStatus;
  final String? blockUnblockStatus;

  User({
    this.name,
    this.surname,
    this.email,
    this.username,
    this.phoneNumber,
    this.accountType,
    this.nationality,
    this.residency,
    this.kycStatus,
    this.accountStatus,
    this.blockUnblockStatus,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        name: json["name"],
        surname: json["surname"],
        email: json["email"],
        username: json["username"],
        phoneNumber: json["phone_number"],
        accountType: json["account_type"],
        nationality: json["nationality"],
        residency: json["residency"],
        kycStatus: json["kyc_status"],
        accountStatus: json["account_status"],
        blockUnblockStatus: json["block_unblock_status"],
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "surname": surname,
        "email": email,
        "username": username,
        "phone_number": phoneNumber,
        "account_type": accountType,
        "nationality": nationality,
        "residency": residency,
        "kyc_status": kycStatus,
        "account_status": accountStatus,
        "block_unblock_status": blockUnblockStatus,
      };
}
