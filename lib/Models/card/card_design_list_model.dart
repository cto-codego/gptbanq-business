// To parse this JSON data, do
//
//     final cardDesignListModel = cardDesignListModelFromJson(jsonString);

import 'dart:convert';

CardDesignListModel cardDesignListModelFromJson(String str) =>
    CardDesignListModel.fromJson(json.decode(str));

String cardDesignListModelToJson(CardDesignListModel data) =>
    json.encode(data.toJson());

class CardDesignListModel {
  final int? status;
  final String? message;
  final List<CardDesignList>? cardDesignList;

  CardDesignListModel({
    this.status,
    this.message,
    this.cardDesignList,
  });

  factory CardDesignListModel.fromJson(Map<String, dynamic> json) =>
      CardDesignListModel(
        status: json["status"],
        message: json["message"],
        cardDesignList: json["card"] == null
            ? []
            : List<CardDesignList>.from(
                json["card"]!.map((x) => CardDesignList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "card": cardDesignList == null
            ? []
            : List<dynamic>.from(cardDesignList!.map((x) => x.toJson())),
      };
}

class CardDesignList {
  final String? id;
  final String? image;

  CardDesignList({
    this.id,
    this.image,
  });

  factory CardDesignList.fromJson(Map<String, dynamic> json) => CardDesignList(
        id: json["id"],
        image: json["image"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "image": image,
      };
}
