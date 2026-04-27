// To parse this JSON data, do
//
//     final cryptoWithdrawModel = cryptoWithdrawModelFromJson(jsonString);

import 'dart:convert';

CryptoWithdrawModel cryptoWithdrawModelFromJson(String str) => CryptoWithdrawModel.fromJson(json.decode(str));

String cryptoWithdrawModelToJson(CryptoWithdrawModel data) => json.encode(data.toJson());

class CryptoWithdrawModel {
  final int? status;
  final String? message;
  final String? uniqueId;
  final int? facebiometric;

  CryptoWithdrawModel({
    this.status,
    this.message,
    this.facebiometric,
    this.uniqueId,
  });

  factory CryptoWithdrawModel.fromJson(Map<String, dynamic> json) => CryptoWithdrawModel(
    status: json["status"],
    message: json["message"],
    facebiometric: json["facebiometric"],
    uniqueId: json["unique_id"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "facebiometric": facebiometric,
    "unique_id": uniqueId,
  };
}
