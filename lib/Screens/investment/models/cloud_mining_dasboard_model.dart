// To parse this JSON data, do
//
//     final cloudMiningDashboardModel = cloudMiningDashboardModelFromJson(jsonString);

import 'dart:convert';

CloudMiningDashboardModel cloudMiningDashboardModelFromJson(String str) =>
    CloudMiningDashboardModel.fromJson(json.decode(str));

String cloudMiningDashboardModelToJson(CloudMiningDashboardModel data) =>
    json.encode(data.toJson());

class CloudMiningDashboardModel {
  final int? status;
  final String? message;
  final String? btcAddress;
  final String? btcImage;
  final String? btcBalance;
  final String? transactionUrl;
  final String? totalHashrate;
  final String? totalPowerKw;
  final int? totalActive;
  final List<OrderList>? activeOrderList;
  final int? totalInProcess;
  final List<OrderList>? inprocessOrderList;

  CloudMiningDashboardModel({
    this.status,
    this.message,
    this.btcAddress,
    this.btcImage,
    this.btcBalance,
    this.transactionUrl,
    this.totalHashrate,
    this.totalPowerKw,
    this.totalActive,
    this.activeOrderList,
    this.totalInProcess,
    this.inprocessOrderList,
  });

  factory CloudMiningDashboardModel.fromJson(Map<String, dynamic> json) =>
      CloudMiningDashboardModel(
        status: json["status"],
        message: json["message"],
        btcAddress: json["btc_address"],
        btcImage: json["btc_image"],
        btcBalance: json["btc_balance"],
        transactionUrl: json["transaction_url"],
        totalHashrate: json["total_hashrate"],
        totalPowerKw: json["total_power_kw"],
        totalActive: json["total_active"],
        activeOrderList: json["active_order_list"] == null
            ? []
            : List<OrderList>.from(
                json["active_order_list"]!.map((x) => OrderList.fromJson(x))),
        totalInProcess: json["total_in_process"],
        inprocessOrderList: json["inprocess_order_list"] == null
            ? []
            : List<OrderList>.from(json["inprocess_order_list"]!
                .map((x) => OrderList.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "btc_address": btcAddress,
        "btc_image": btcImage,
        "btc_balance": btcBalance,
        "transaction_url": transactionUrl,
        "total_hashrate": totalHashrate,
        "total_power_kw": totalPowerKw,
        "total_active": totalActive,
        "active_order_list": activeOrderList == null
            ? []
            : List<dynamic>.from(activeOrderList!.map((x) => x.toJson())),
        "total_in_process": totalInProcess,
        "inprocess_order_list": inprocessOrderList == null
            ? []
            : List<dynamic>.from(inprocessOrderList!.map((x) => x.toJson())),
      };
}

class OrderList {
  final String? model;
  final String? status;
  final String? totalMachine;
  final String? totalHashrateThS;
  final String? totalElectryCost;
  final String? totalDailyNetProfitUsd;
  final String? totalPowerKw;
  final String? electricityCostPerKwh;
  final DateTime? nextEnergyCostDate;

  OrderList({
    this.model,
    this.status,
    this.totalMachine,
    this.totalHashrateThS,
    this.totalElectryCost,
    this.totalDailyNetProfitUsd,
    this.totalPowerKw,
    this.electricityCostPerKwh,
    this.nextEnergyCostDate,
  });

  factory OrderList.fromJson(Map<String, dynamic> json) => OrderList(
        model: json["model"],
        status: json["status"],
        totalMachine: json["total_machine"],
        totalHashrateThS: json["total_hashrate_th_s"],
        totalElectryCost: json["total_electry_cost"],
        totalDailyNetProfitUsd: json["total_daily_net_profit_usd"],
        totalPowerKw: json["total_power_kw"],
        electricityCostPerKwh: json["electricity_cost_per_kwh"],
        nextEnergyCostDate: json["next_energy_cost_date"] == null
            ? null
            : DateTime.parse(json["next_energy_cost_date"]),
      );

  Map<String, dynamic> toJson() => {
        "model": model,
        "status": status,
        "total_machine": totalMachine,
        "total_hashrate_th_s": totalHashrateThS,
        "total_electry_cost": totalElectryCost,
        "total_daily_net_profit_usd": totalDailyNetProfitUsd,
        "total_power_kw": totalPowerKw,
        "electricity_cost_per_kwh": electricityCostPerKwh,
        "next_energy_cost_date":
            "${nextEnergyCostDate!.year.toString().padLeft(4, '0')}-${nextEnergyCostDate!.month.toString().padLeft(2, '0')}-${nextEnergyCostDate!.day.toString().padLeft(2, '0')}",
      };
}
