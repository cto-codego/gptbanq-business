// To parse this JSON data, do
//
//     final userGetPinModel = userGetPinModelFromJson(jsonString);

import 'dart:convert';

UserGetPinModel userGetPinModelFromJson(String str) =>
    UserGetPinModel.fromJson(json.decode(str));

String userGetPinModelToJson(UserGetPinModel data) =>
    json.encode(data.toJson());

class UserGetPinModel {
  int? status;
  String? token;
  String? defaultWallet;
  String? symbol;
  dynamic hidepage;
  String? risk;
  int? isIban;
  int? isEu;
  String? message;
  String? uname;
  int? showgc;
  int? tcInvestment;
  int? tcCrypto;
  int? isWallet;
  int? isCardEu;
  int? hidecdg;
  int? hideinvest;
  int? tcCdg;
  int? moduleinvestment;
  int? hideshocloudmine;
  int? termsAndCon;
  int? supportTicket;
  int? hideMasternode;
  String? termsAndConPdf;

  UserGetPinModel({
    this.status,
    this.token,
    this.uname,
    this.defaultWallet,
    this.symbol,
    this.hidepage,
    this.risk,
    this.isEu,
    this.isIban,
    this.message,
    this.showgc,
    this.tcInvestment,
    this.isWallet,
    this.isCardEu,
    this.hidecdg,
    this.hideinvest,
    this.tcCdg,
    this.moduleinvestment,
    this.hideshocloudmine,
    this.tcCrypto,
    this.termsAndCon,
    this.termsAndConPdf,
    this.supportTicket,
    this.hideMasternode,
  });

  factory UserGetPinModel.fromJson(Map<String, dynamic> json) =>
      UserGetPinModel(
        status: json["status"],
        uname: json["uname"],
        token: json["token"],
        defaultWallet: json["default_wallet"],
        symbol: json["symbol"],
        hidepage: json["hidepage"],
        risk: json["risk"],
        isIban: json["is_iban"],
        isEu: json["is_eu"],
        message: json["message"],
        showgc: json["showgc"],
        tcInvestment: json["tc_investment"],
        tcCrypto: json["tc_crypto"],
        isWallet: json["is_wallet"],
        isCardEu: json["is_card_eu"],
        hidecdg: json["hidecdg"],
        hideinvest: json["hideinvest"],
        tcCdg: json["tc_cdg"],
        moduleinvestment: json["moduleinvestment"],
        hideshocloudmine: json["hideshocloudmine"],
        termsAndCon: json["termsAndCon"],
        termsAndConPdf: json["termsAndConPdf"],
        supportTicket: json["support_ticket"],
        hideMasternode: json["hide_masternode"],
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "uname": uname,
        "token": token,
        "default_wallet": defaultWallet,
        "symbol": symbol,
        "hidepage": hidepage,
        "risk": risk,
        "is_iban": isIban,
        "is_eu": isEu,
        "message": message,
        "showgc": showgc,
        "tc_investment": tcInvestment,
        "tc_crypto": tcCrypto,
        "is_wallet": isWallet,
        "is_card_eu": isCardEu,
        "hidecdg": hidecdg,
        "hideinvest": hideinvest,
        "tc_cdg": tcCdg,
        "moduleinvestment": moduleinvestment,
        "hideshocloudmine": hideshocloudmine,
        "termsAndCon": termsAndCon,
        "termsAndConPdf": termsAndConPdf,
        "support_ticket": supportTicket,
        "hide_masternode": hideMasternode,
      };
}
