// To parse this JSON data, do
//
//     final ticketListModel = ticketListModelFromJson(jsonString);

import 'dart:convert';

TicketListModel ticketListModelFromJson(String str) =>
    TicketListModel.fromJson(json.decode(str));

String ticketListModelToJson(TicketListModel data) =>
    json.encode(data.toJson());

class TicketListModel {
  final bool? status;
  final String? message;
  final List<TicketListDetails>? ticketListDetails;

  TicketListModel({
    this.status,
    this.message,
    this.ticketListDetails,
  });

  factory TicketListModel.fromJson(Map<String, dynamic> json) =>
      TicketListModel(
        status: json["status"],
        message: json["message"],
        ticketListDetails: json["data"] == null
            ? []
            : List<TicketListDetails>.from(
                json["data"]!.map((x) => TicketListDetails.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": ticketListDetails == null
            ? []
            : List<dynamic>.from(ticketListDetails!.map((x) => x.toJson())),
      };
}

class TicketListDetails {
  final int? id;
  final String? ticketNo;
  final String? subject;
  final int? categoryId;
  final String? categoryName;
  final String? priority;
  final String? status;
  final DateTime? lastMessageAt;
  final DateTime? createdAt;
  final dynamic closedAt;

  TicketListDetails({
    this.id,
    this.ticketNo,
    this.subject,
    this.categoryId,
    this.categoryName,
    this.priority,
    this.status,
    this.lastMessageAt,
    this.createdAt,
    this.closedAt,
  });

  factory TicketListDetails.fromJson(Map<String, dynamic> json) =>
      TicketListDetails(
        id: json["id"],
        ticketNo: json["ticket_no"],
        subject: json["subject"],
        categoryId: json["category_id"],
        categoryName: json["category_name"],
        priority: json["priority"],
        status: json["status"],
        lastMessageAt: json["last_message_at"] == null
            ? null
            : DateTime.parse(json["last_message_at"]),
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        closedAt: json["closed_at"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "ticket_no": ticketNo,
        "subject": subject,
        "category_id": categoryId,
        "category_name": categoryName,
        "priority": priority,
        "status": status,
        "last_message_at": lastMessageAt?.toIso8601String(),
        "created_at": createdAt?.toIso8601String(),
        "closed_at": closedAt,
      };
}
