import 'dart:convert';

class CardLimitDefaultTypeModel {
  final int? status;
  final String? message;
  final List<CardLimit>? cardLimit;

  CardLimitDefaultTypeModel({
    this.status,
    this.message,
    this.cardLimit,
  });

  factory CardLimitDefaultTypeModel.fromRawJson(String str) =>
      CardLimitDefaultTypeModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CardLimitDefaultTypeModel.fromJson(Map<String, dynamic> json) =>
      CardLimitDefaultTypeModel(
        status: json["status"],
        message: json["message"],
        cardLimit: json["cardLimit"] == null
            ? []
            : List<CardLimit>.from(
                json["cardLimit"]!.map((x) => CardLimit.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "cardLimit": cardLimit == null
            ? []
            : List<dynamic>.from(cardLimit!.map((x) => x.toJson())),
      };
}

class CardLimit {
  final String? limitId;
  final String? type;
  final String? currency;
  final String? maxAmount;
  final String? maxAttempts;
  final String? period;
  final String? lastupdate;

  CardLimit({
    this.limitId,
    this.type,
    this.currency,
    this.maxAmount,
    this.maxAttempts,
    this.period,
    this.lastupdate,
  });

  factory CardLimit.fromRawJson(String str) =>
      CardLimit.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CardLimit.fromJson(Map<String, dynamic> json) => CardLimit(
        limitId: json["limit_id"],
        type: json["type"],
        currency: json["currency"],
        maxAmount: json["maxAmount"],
        maxAttempts: json["maxAttempts"],
        period: json["period"],
        lastupdate: json["lastupdate"],
      );

  Map<String, dynamic> toJson() => {
        "limit_id": limitId,
        "type": type,
        "currency": currency,
        "maxAmount": maxAmount,
        "maxAttempts": maxAttempts,
        "period": period,
        "lastupdate": lastupdate,
      };
}
