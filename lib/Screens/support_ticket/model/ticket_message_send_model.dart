// To parse this JSON data, do
//
//     final ticketMessageSendModel = ticketMessageSendModelFromJson(jsonString);

import 'dart:convert';

TicketMessageSendModel ticketMessageSendModelFromJson(String str) => TicketMessageSendModel.fromJson(json.decode(str));

String ticketMessageSendModelToJson(TicketMessageSendModel data) => json.encode(data.toJson());

class TicketMessageSendModel {
  final bool? status;
  final String? message;
  final dynamic data;

  TicketMessageSendModel({
    this.status,
    this.message,
    this.data,
  });

  factory TicketMessageSendModel.fromJson(Map<String, dynamic> json) => TicketMessageSendModel(
    status: json["status"],
    message: json["message"],
    data: json["data"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data,
  };
}
