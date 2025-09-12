// To parse this JSON data, do
//
//     final supportTicketListModel = supportTicketListModelFromJson(jsonString);

import 'dart:convert';

SupportTicketListModel supportTicketListModelFromJson(String str) =>
    SupportTicketListModel.fromJson(json.decode(str));

String supportTicketListModelToJson(SupportTicketListModel data) =>
    json.encode(data.toJson());

class SupportTicketListModel {
  final int? status;
  final String? message;
  final List<Ticket>? tikets;

  SupportTicketListModel({
    this.status,
    this.message,
    this.tikets,
  });

  factory SupportTicketListModel.fromJson(Map<String, dynamic> json) =>
      SupportTicketListModel(
        status: json["status"],
        message: json["message"],
        tikets: json["tikets"] == null
            ? []
            : List<Ticket>.from(json["tikets"]!.map((x) => Ticket.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "tikets": tikets == null
            ? []
            : List<dynamic>.from(tikets!.map((x) => x.toJson())),
      };
}

class Ticket {
  final String? tid;
  final String? ticketId;
  final String? title;
  final String? type;
  final String? status;
  final DateTime? created;
  final String? timeAgo;

  Ticket({
    this.tid,
    this.ticketId,
    this.title,
    this.type,
    this.status,
    this.created,
    this.timeAgo,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
        tid: json["tid"],
        ticketId: json["ticket_id"],
        title: json["title"],
        type: json["type"],
        status: json["status"],
        created:
            json["created"] == null ? null : DateTime.parse(json["created"]),
        timeAgo: json["timeAgo"],
      );

  Map<String, dynamic> toJson() => {
        "tid": tid,
        "ticket_id": ticketId,
        "title": title,
        "type": type,
        "status": status,
        "created": created?.toIso8601String(),
        "timeAgo": timeAgo,
      };
}
