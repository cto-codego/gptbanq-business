import 'dart:convert';

class DeleteCardLimitModel {
  final int? status;
  final String? message;

  DeleteCardLimitModel({
    this.status,
    this.message,
  });

  factory DeleteCardLimitModel.fromRawJson(String str) =>
      DeleteCardLimitModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DeleteCardLimitModel.fromJson(Map<String, dynamic> json) =>
      DeleteCardLimitModel(
        status: json["status"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
  };
}
