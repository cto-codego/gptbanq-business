import 'dart:convert';

class CardLimitTypeModel {
  final int? status;
  final String? message;
  final List<CardLimitType>? type;
  final List<String>? period;
  final List<String>? currency;

  CardLimitTypeModel({
    this.status,
    this.message,
    this.type,
    this.period,
    this.currency,
  });

  factory CardLimitTypeModel.fromRawJson(String str) =>
      CardLimitTypeModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CardLimitTypeModel.fromJson(Map<String, dynamic> json) =>
      CardLimitTypeModel(
        status: json["status"],
        message: json["message"],
        type: json["type"] == null
            ? []
            : List<CardLimitType>.from(json["type"]!.map((x) => CardLimitType.fromJson(x))),
        period: json["period"] == null
            ? []
            : List<String>.from(json["period"]!.map((x) => x)),
        currency: json["currency"] == null
            ? []
            : List<String>.from(json["currency"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "type": type == null
            ? []
            : List<dynamic>.from(type!.map((x) => x.toJson())),
        "period":
            period == null ? [] : List<dynamic>.from(period!.map((x) => x)),
        "currency":
            currency == null ? [] : List<dynamic>.from(currency!.map((x) => x)),
      };
}

class CardLimitType {
  final String? type;
  final String? label;

  CardLimitType({
    this.type,
    this.label,
  });

  factory CardLimitType.fromRawJson(String str) => CardLimitType.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CardLimitType.fromJson(Map<String, dynamic> json) => CardLimitType(
        type: json["type"],
        label: json["label"],
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "label": label,
      };
}
