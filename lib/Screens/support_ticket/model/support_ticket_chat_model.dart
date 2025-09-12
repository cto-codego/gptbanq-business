// To parse this JSON data, do
//
//     final supportTicketChatModel = supportTicketChatModelFromJson(jsonString);

import 'dart:convert';

SupportTicketChatModel supportTicketChatModelFromJson(String str) => SupportTicketChatModel.fromJson(json.decode(str));

String supportTicketChatModelToJson(SupportTicketChatModel data) => json.encode(data.toJson());

class SupportTicketChatModel {
  final int? status;
  final String? message;
  final Result? result;

  SupportTicketChatModel({
    this.status,
    this.message,
    this.result,
  });

  factory SupportTicketChatModel.fromJson(Map<String, dynamic> json) => SupportTicketChatModel(
    status: json["status"],
    message: json["message"],
    result: json["result"] == null ? null : Result.fromJson(json["result"]),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "result": result?.toJson(),
  };
}

class Result {
  final Ticket? ticket;
  final Info? info;
  final List<Chat>? chat;

  Result({
    this.ticket,
    this.info,
    this.chat,
  });

  factory Result.fromJson(Map<String, dynamic> json) => Result(
    ticket: json["ticket"] == null ? null : Ticket.fromJson(json["ticket"]),
    info: json["info"] == null ? null : Info.fromJson(json["info"]),
    chat: json["chat"] == null ? [] : List<Chat>.from(json["chat"]!.map((x) => Chat.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "ticket": ticket?.toJson(),
    "info": info?.toJson(),
    "chat": chat == null ? [] : List<dynamic>.from(chat!.map((x) => x.toJson())),
  };
}

class Chat {
  final String? msgType;
  final String? msgId;
  final String? message;
  final String? file;
  final String? isSentByUser;
  final String? adminName;
  final String? userName;
  final String? isRead;
  final String? isFile;
  final String? timeAgo;

  Chat({
    this.msgType,
    this.msgId,
    this.message,
    this.file,
    this.isSentByUser,
    this.adminName,
    this.userName,
    this.isRead,
    this.isFile,
    this.timeAgo,
  });

  factory Chat.fromJson(Map<String, dynamic> json) => Chat(
    msgType: json["msg_type"],
    msgId: json["msg_id"],
    message: json["message"],
    file: json["file"],
    isSentByUser: json["is_sent_by_user"],
    adminName: json["admin_name"],
    userName: json["user_name"],
    isRead: json["is_read"],
    isFile: json["is_file"],
    timeAgo: json["timeAgo"],
  );

  Map<String, dynamic> toJson() => {
    "msg_type": msgType,
    "msg_id": msgId,
    "message": message,
    "file": file,
    "is_sent_by_user": isSentByUser,
    "admin_name": adminName,
    "user_name": userName,
    "is_read": isRead,
    "is_file": isFile,
    "timeAgo": timeAgo,
  };
}

class Info {
  final String? transactionId;
  final String? paymentMode;
  final String? type;
  final String? paymentReason;
  final String? amount;
  final String? beneficiaryName;
  final String? description;
  final String? status;
  final DateTime? transactionDate;

  Info({
    this.transactionId,
    this.paymentMode,
    this.type,
    this.paymentReason,
    this.amount,
    this.beneficiaryName,
    this.description,
    this.status,
    this.transactionDate,
  });

  factory Info.fromJson(Map<String, dynamic> json) => Info(
    transactionId: json["transaction_id"],
    paymentMode: json["payment_mode"],
    type: json["type"],
    paymentReason: json["payment_reason"],
    amount: json["amount"],
    beneficiaryName: json["beneficiary_name"],
    description: json["description"],
    status: json["status"],
    transactionDate: json["transaction_date"] == null ? null : DateTime.parse(json["transaction_date"]),
  );

  Map<String, dynamic> toJson() => {
    "transaction_id": transactionId,
    "payment_mode": paymentMode,
    "type": type,
    "payment_reason": paymentReason,
    "amount": amount,
    "beneficiary_name": beneficiaryName,
    "description": description,
    "status": status,
    "transaction_date": transactionDate?.toIso8601String(),
  };
}

class Ticket {
  final String? infoIcon;
  final String? tid;
  final String? ticketId;
  final String? status;
  final DateTime? created;

  Ticket({
    this.infoIcon,
    this.tid,
    this.ticketId,
    this.status,
    this.created,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    infoIcon: json["info_icon"],
    tid: json["tid"],
    ticketId: json["ticket_id"],
    status: json["status"],
    created: json["created"] == null ? null : DateTime.parse(json["created"]),
  );

  Map<String, dynamic> toJson() => {
    "info_icon": infoIcon,
    "tid": tid,
    "ticket_id": ticketId,
    "status": status,
    "created": created?.toIso8601String(),
  };
}
