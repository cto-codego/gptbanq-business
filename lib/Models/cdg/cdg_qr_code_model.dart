import 'dart:convert';

CdgQrCodeModel cdgQrCodeModelFromJson(String str) =>
    CdgQrCodeModel.fromJson(json.decode(str));

String cdgQrCodeModelToJson(CdgQrCodeModel data) => json.encode(data.toJson());

class CdgQrCodeModel {
  final int? status;
  final String? message;
  final String? cdgId;
  final String? coin;
  final String? activateFee;

  CdgQrCodeModel({
    this.status,
    this.message,
    this.cdgId,
    this.coin,
    this.activateFee,
  });

  factory CdgQrCodeModel.fromJson(Map<String, dynamic> json) => CdgQrCodeModel(
        status: _toInt(json["status"]),
        message: json["message"]?.toString() ?? '',
        cdgId: json["cdg_id"]?.toString() ?? '',
        coin: json["coin"]?.toString() ?? '',
        activateFee: json["activate_fee"]?.toString() ?? '0.00',
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "cdg_id": cdgId,
        "coin": coin,
        "activate_fee": activateFee,
      };
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
