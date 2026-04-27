import 'dart:convert';

CdguQrCodeModel cdguQrCodeModelFromJson(String str) =>
    CdguQrCodeModel.fromJson(json.decode(str));

String cdguQrCodeModelToJson(CdguQrCodeModel data) =>
    json.encode(data.toJson());

class CdguQrCodeModel {
  final int? status;
  final String? message;
  final String? cdguId;
  final String? coin;
  final String? activateFee;

  CdguQrCodeModel({
    this.status,
    this.message,
    this.cdguId,
    this.coin,
    this.activateFee,
  });

  factory CdguQrCodeModel.fromJson(Map<String, dynamic> json) =>
      CdguQrCodeModel(
        status: _toInt(json['status']),
        message: json['message']?.toString() ?? '',
        cdguId: json['cdgu_id']?.toString() ?? '',
        coin: json['coin']?.toString() ?? '',
        activateFee: json['activate_fee']?.toString() ?? '0.00',
      );

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'cdgu_id': cdguId,
        'coin': coin,
        'activate_fee': activateFee,
      };
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
