// To parse this JSON data, do
//
//     final ticketCategoriesModel = ticketCategoriesModelFromJson(jsonString);

import 'dart:convert';

TicketCategoriesModel ticketCategoriesModelFromJson(String str) =>
    TicketCategoriesModel.fromJson(json.decode(str));

String ticketCategoriesModelToJson(TicketCategoriesModel data) =>
    json.encode(data.toJson());

class TicketCategoriesModel {
  final bool? status;
  final String? message;
  final List<Datum>? data;

  TicketCategoriesModel({
    this.status,
    this.message,
    this.data,
  });

  factory TicketCategoriesModel.fromJson(Map<String, dynamic> json) =>
      TicketCategoriesModel(
        status: json["status"],
        message: json["message"],
        data: json["data"] == null
            ? []
            : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class Datum {
  final int? id;
  final String? name;

  Datum({
    this.id,
    this.name,
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
        id: json["id"],
        name: json["name"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}
