// To parse this JSON data, do
//
//     final ticketDetailsModel = ticketDetailsModelFromJson(jsonString);

import 'dart:convert';

TicketDetailsModel ticketDetailsModelFromJson(String str) =>
    TicketDetailsModel.fromJson(json.decode(str));

String ticketDetailsModelToJson(TicketDetailsModel data) =>
    json.encode(data.toJson());

class TicketDetailsModel {
  final bool? status;
  final String? message;
  final IndTicketDetails? indTicketDetails;

  TicketDetailsModel({
    this.status,
    this.message,
    this.indTicketDetails,
  });

  factory TicketDetailsModel.fromJson(Map<String, dynamic> json) =>
      TicketDetailsModel(
        status: json["status"],
        message: json["message"],
        indTicketDetails: json["data"] == null ? null : IndTicketDetails.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": indTicketDetails?.toJson(),
      };
}

class IndTicketDetails {
  final int? id;
  final String? ticketNo;
  final int? userId;
  final int? categoryId;
  final String? subject;
  final String? description;
  final String? metadata;
  final String? priority;
  final String? status;
  final int? assignedAdminId;
  final DateTime? lastMessageAt;
  final dynamic closedAt;
  final dynamic closedByAdminId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  IndTicketDetails({
    this.id,
    this.ticketNo,
    this.userId,
    this.categoryId,
    this.subject,
    this.description,
    this.metadata,
    this.priority,
    this.status,
    this.assignedAdminId,
    this.lastMessageAt,
    this.closedAt,
    this.closedByAdminId,
    this.createdAt,
    this.updatedAt,
  });

  factory IndTicketDetails.fromJson(Map<String, dynamic> json) => IndTicketDetails(
        id: json["id"],
        ticketNo: json["ticket_no"],
        userId: json["user_id"],
        categoryId: json["category_id"],
        subject: json["subject"],
        description: json["description"],
        metadata: json["metadata"],
        priority: json["priority"],
        status: json["status"],
        assignedAdminId: json["assigned_admin_id"],
        lastMessageAt: json["last_message_at"] == null
            ? null
            : DateTime.parse(json["last_message_at"]),
        closedAt: json["closed_at"],
        closedByAdminId: json["closed_by_admin_id"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "ticket_no": ticketNo,
        "user_id": userId,
        "category_id": categoryId,
        "subject": subject,
        "description": description,
        "metadata": metadata,
        "priority": priority,
        "status": status,
        "assigned_admin_id": assignedAdminId,
        "last_message_at": lastMessageAt?.toIso8601String(),
        "closed_at": closedAt,
        "closed_by_admin_id": closedByAdminId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
