// To parse this JSON data, do
//
//     final userGetTicketTokenModel = userGetTicketTokenModelFromJson(jsonString);

import 'dart:convert';

UserGetTicketTokenModel userGetTicketTokenModelFromJson(String str) =>
    UserGetTicketTokenModel.fromJson(json.decode(str));

String userGetTicketTokenModelToJson(UserGetTicketTokenModel data) =>
    json.encode(data.toJson());

class UserGetTicketTokenModel {
  final int? status;
  final String? message;
  final String? accessToken;
  final String? tenant;
  final String? ticketApiUrl;

  UserGetTicketTokenModel({
    this.status,
    this.message,
    this.accessToken,
    this.tenant,
    this.ticketApiUrl,
  });

  factory UserGetTicketTokenModel.fromJson(Map<String, dynamic> json) =>
      UserGetTicketTokenModel(
        status: json["status"],
        message: json["message"],
        accessToken: json["access_token"],
        tenant: json["tenant"],
        ticketApiUrl: json["ticketapiurl"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "access_token": accessToken,
        "tenant": tenant,
        "ticketapiurl": ticketApiUrl,
      };
}
