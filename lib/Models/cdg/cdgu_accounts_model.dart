import 'dart:convert';

CdguAccountsModel cdguAccountsModelFromJson(String str) =>
    CdguAccountsModel.fromJson(json.decode(str));

String cdguAccountsModelToJson(CdguAccountsModel data) =>
    json.encode(data.toJson());

class CdguAccountsModel {
  final int? status;
  final String? message;
  final List<CdguAccount>? accounts;

  CdguAccountsModel({
    this.status,
    this.message,
    this.accounts,
  });

  factory CdguAccountsModel.fromJson(Map<String, dynamic> json) {
    return CdguAccountsModel(
      status: json['status'],
      message: json['message']?.toString() ?? '',
      accounts: json['accounts'] == null
          ? []
          : List<CdguAccount>.from(
              json['accounts'].map((x) => CdguAccount.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'accounts': accounts == null
            ? []
            : List<dynamic>.from(accounts!.map((x) => x.toJson())),
      };
}

class CdguAccount {
  final String? type;
  final String? ibanId;
  final String? label;
  final String? currency;
  final String? provider;
  final String? balance;
  final String? labelBalance;

  CdguAccount({
    this.type,
    this.ibanId,
    this.label,
    this.currency,
    this.provider,
    this.balance,
    this.labelBalance,
  });

  factory CdguAccount.fromJson(Map<String, dynamic> json) => CdguAccount(
        type: json['type']?.toString(),
        ibanId: json['iban_id']?.toString(),
        label: json['label']?.toString(),
        currency: json['currency']?.toString(),
        provider: json['provider']?.toString(),
        balance: json['balance']?.toString(),
        labelBalance: json['label_balance']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'type': type,
        'iban_id': ibanId,
        'label': label,
        'currency': currency,
        'provider': provider,
        'balance': balance,
        'label_balance': labelBalance,
      };
}
