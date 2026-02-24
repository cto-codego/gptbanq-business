// To parse this JSON data, do
//
//     final ticketMessageListModel = ticketMessageListModelFromJson(jsonString);

import 'dart:convert';

TicketMessageListModel ticketMessageListModelFromJson(String str) =>
    TicketMessageListModel.fromJson(json.decode(str));

String ticketMessageListModelToJson(TicketMessageListModel data) =>
    json.encode(data.toJson());

class TicketMessageListModel {
  final bool? status;
  final String? message;
  final List<TicketMessageList>? ticketMessageList;

  TicketMessageListModel({
    this.status,
    this.message,
    this.ticketMessageList,
  });

  factory TicketMessageListModel.fromJson(Map<String, dynamic> json) =>
      TicketMessageListModel(
        status: json["status"],
        message: json["message"],
        ticketMessageList: json["data"] == null
            ? []
            : List<TicketMessageList>.from(json["data"]!.map((x) => TicketMessageList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": ticketMessageList == null
            ? []
            : List<dynamic>.from(ticketMessageList!.map((x) => x.toJson())),
      };
}

class TicketMessageList {
  final int? id;
  final String? senderType;
  final int? senderUserId;
  final int? senderAdminId;
  final String? message;
  final DateTime? createdAt;
  final List<Attachment>? attachments;
  final String? fileUrl;
  final String? fileName;
  final String? fileType;
  final int? fileSize;

  TicketMessageList({
    this.id,
    this.senderType,
    this.senderUserId,
    this.senderAdminId,
    this.message,
    this.createdAt,
    this.attachments,
    this.fileUrl,
    this.fileName,
    this.fileType,
    this.fileSize,
  });

  factory TicketMessageList.fromJson(Map<String, dynamic> json) => TicketMessageList(
        id: json["id"],
        senderType: json["sender_type"],
        senderUserId: json["sender_user_id"],
        senderAdminId: json["sender_admin_id"],
        message: json["message"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        attachments: json["attachments"] == null
            ? []
            : List<Attachment>.from(
                json["attachments"]!.map((x) => Attachment.fromJson(x))),
        fileUrl: json["file_url"],
        fileName: json["file_name"],
        fileType: json["file_type"],
        fileSize: json["file_size"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "sender_type": senderType,
        "sender_user_id": senderUserId,
        "sender_admin_id": senderAdminId,
        "message": message,
        "created_at": createdAt?.toIso8601String(),
        "attachments": attachments == null
            ? []
            : List<dynamic>.from(attachments!.map((x) => x.toJson())),
        "file_url": fileUrl,
        "file_name": fileName,
        "file_type": fileType,
        "file_size": fileSize,
      };
}

class Attachment {
  final int? id;
  final String? fileName;
  final String? fileUrl;
  final String? fileType;
  final int? fileSize;

  Attachment({
    this.id,
    this.fileName,
    this.fileUrl,
    this.fileType,
    this.fileSize,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) => Attachment(
        id: json["id"],
        fileName: json["file_name"],
        fileUrl: json["file_url"],
        fileType: json["file_type"],
        fileSize: json["file_size"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "file_name": fileName,
        "file_url": fileUrl,
        "file_type": fileType,
        "file_size": fileSize,
      };
}
