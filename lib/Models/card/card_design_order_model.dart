// To parse this JSON data, do
//
//     final cardDesignOrderModel = cardDesignOrderModelFromJson(jsonString);

import 'dart:convert';

CardDesignOrderModel cardDesignOrderModelFromJson(String str) =>
    CardDesignOrderModel.fromJson(json.decode(str));

String cardDesignOrderModelToJson(CardDesignOrderModel data) =>
    json.encode(data.toJson());

class CardDesignOrderModel {
  final int? status;
  final String? message;

  CardDesignOrderModel({
    this.status,
    this.message,
  });

  factory CardDesignOrderModel.fromJson(Map<String, dynamic> json) =>
      CardDesignOrderModel(
        status: json["status"],
        message: json["message"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
      };
}
