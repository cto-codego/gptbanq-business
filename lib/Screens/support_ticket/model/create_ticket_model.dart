// To parse this JSON data, do
//
//     final createTicketModel = createTicketModelFromJson(jsonString);

import 'dart:convert';

CreateTicketModel createTicketModelFromJson(String str) => CreateTicketModel.fromJson(json.decode(str));

String createTicketModelToJson(CreateTicketModel data) => json.encode(data.toJson());

class CreateTicketModel {
  final bool? status;
  final String? message;
  final CreateTicketDetails? createTicketDetails;

  CreateTicketModel({
    this.status,
    this.message,
    this.createTicketDetails,
  });

  factory CreateTicketModel.fromJson(Map<String, dynamic> json) => CreateTicketModel(
    status: json["status"],
    message: json["message"],
    createTicketDetails: json["data"] == null ? null : CreateTicketDetails.fromJson(json["data"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": createTicketDetails?.toJson(),
  };
}

class CreateTicketDetails {
  final int? ticketId;

  CreateTicketDetails({
    this.ticketId,
  });

  factory CreateTicketDetails.fromJson(Map<String, dynamic> json) => CreateTicketDetails(
    ticketId: json["ticket_id"],
  );

  Map<String, dynamic> toJson() => {
    "ticket_id": ticketId,
  };
}
