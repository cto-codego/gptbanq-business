import 'dart:convert';

CloudMiningDeviceListModel cloudMiningDeviceListModelFromJson(String str) =>
    CloudMiningDeviceListModel.fromJson(json.decode(str));

String cloudMiningDeviceListModelToJson(CloudMiningDeviceListModel data) =>
    json.encode(data.toJson());

// ---------- helpers ----------
double? asDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  if (v is String) {
    final s = v.trim();
    if (s.isEmpty) return null;
    return double.tryParse(s.replaceAll(',', ''));
  }
  return null;
}

String? asString(dynamic v) => v?.toString();

String formatDouble(double? v, {int maxDecimals = 6}) {
  if (v == null) return "-";
  String s = v.toStringAsFixed(maxDecimals);
  s = s.replaceAll(RegExp(r'0+$'), '');
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  return s;
}
// --------------------------------

class CloudMiningDeviceListModel {
  final dynamic status; // server may send int or string
  final String? message;
  final Data? data;

  CloudMiningDeviceListModel({this.status, this.message, this.data});

  factory CloudMiningDeviceListModel.fromJson(Map<String, dynamic> json) =>
      CloudMiningDeviceListModel(
        status: json["status"] is String
            ? int.tryParse((json["status"] as String).trim())
            : json["status"],
        message: asString(json["message"]),
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  final String? btnName; // "Order Now"
  final double? btcPriceUsd;
  final double? electricityCostUsdPerKwh;
  final double? hashpriceUsdPerThDay;
  final List<Machine> machines;

  Data({
    this.btnName,
    this.btcPriceUsd,
    this.electricityCostUsdPerKwh,
    this.hashpriceUsdPerThDay,
    this.machines = const [],
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        btnName: asString(json["btn_name"]),
        // FIXED
        btcPriceUsd: asDouble(json["btc_price_usd"]),
        electricityCostUsdPerKwh:
            asDouble(json["electricity_cost_usd_per_kwh"]),
        hashpriceUsdPerThDay: asDouble(json["hashprice_usd_per_th_day"]),
        machines: (json["machines"] as List<dynamic>?)
                ?.map((x) => Machine.fromJson(x))
                .toList() ??
            const [],
      );

  Map<String, dynamic> toJson() => {
        "btn_name": btnName,
        "btc_price_usd": btcPriceUsd,
        "electricity_cost_usd_per_kwh": electricityCostUsdPerKwh,
        "hashprice_usd_per_th_day": hashpriceUsdPerThDay,
        "machines": machines.map((x) => x.toJson()).toList(),
      };

  // formatted getters for UI
  String get btcPriceUsdStr => formatDouble(btcPriceUsd);

  String get electricityCostUsdPerKwhStr =>
      formatDouble(electricityCostUsdPerKwh);

  String get hashpriceUsdPerThDayStr => formatDouble(hashpriceUsdPerThDay);
}

class Machine {
  final String? tc;
  final double? dailyEnergyCostUsd;
  final double? dailyNetProfitUsd;
  final double? dailyRevenueUsd;

  final String? deviceId; // may come as int -> stored as String
  final double? electricityCostPerKwh;
  final double? hashrateThS;
  final String? model;
  final double? monthlyEnergyCostUsd;
  final double? monthlyRevenueUsd;
  final double? powerKw;
  final double? priceMachineUsd;
  final double? priceSetupUsd;
  final dynamic roiDays; // keep as-is if server sends double
  final double? totalCostUsd;
  final String? image;

  Machine({
    this.tc,
    this.dailyEnergyCostUsd,
    this.dailyNetProfitUsd,
    this.dailyRevenueUsd,
    this.deviceId,
    this.electricityCostPerKwh,
    this.hashrateThS,
    this.model,
    this.monthlyEnergyCostUsd,
    this.monthlyRevenueUsd,
    this.powerKw,
    this.priceMachineUsd,
    this.priceSetupUsd,
    this.roiDays,
    this.totalCostUsd,
    this.image,
  });

  factory Machine.fromJson(Map<String, dynamic> json) => Machine(
        tc: asString(json["tc"]),
        dailyEnergyCostUsd: asDouble(json["daily_energy_cost_usd"]),
        dailyNetProfitUsd: asDouble(json["daily_net_profit_usd"]),
        dailyRevenueUsd: asDouble(json["daily_revenue_usd"]),
        deviceId: asString(json["device_id"]),
        // handles int -> "1"
        electricityCostPerKwh: asDouble(json["electricity_cost_per_kwh"]),
        hashrateThS: asDouble(json["hashrate_th_s"]),
        model: asString(json["model"]),
        monthlyEnergyCostUsd: asDouble(json["monthly_energy_cost_usd"]),
        monthlyRevenueUsd: asDouble(json["monthly_revenue_usd"]),
        powerKw: asDouble(json["power_kw"]),
        priceMachineUsd: asDouble(json["price_machine_usd"]),
        priceSetupUsd: asDouble(json["price_setup_usd"]),
        roiDays: json["roi_days"],
        totalCostUsd: asDouble(json["total_cost_usd"]),
        image: asString(json["image"]),
      );

  Map<String, dynamic> toJson() => {
        "tc": tc,
        "daily_energy_cost_usd": dailyEnergyCostUsd,
        "daily_net_profit_usd": dailyNetProfitUsd,
        "daily_revenue_usd": dailyRevenueUsd,
        "device_id": deviceId,
        "electricity_cost_per_kwh": electricityCostPerKwh,
        "hashrate_th_s": hashrateThS,
        "model": model,
        "monthly_energy_cost_usd": monthlyEnergyCostUsd,
        "monthly_revenue_usd": monthlyRevenueUsd,
        "power_kw": powerKw,
        "price_machine_usd": priceMachineUsd,
        "price_setup_usd": priceSetupUsd,
        "roi_days": roiDays,
        "total_cost_usd": totalCostUsd,
        "image": image,
      };

  // formatted getters for UI
  String get dailyEnergyCostUsdStr => formatDouble(dailyEnergyCostUsd);

  String get dailyNetProfitUsdStr => formatDouble(dailyNetProfitUsd);

  String get dailyRevenueUsdStr => formatDouble(dailyRevenueUsd);

  String get electricityCostPerKwhStr => formatDouble(electricityCostPerKwh);

  String get hashrateThSStr => formatDouble(hashrateThS);

  String get monthlyEnergyCostUsdStr => formatDouble(monthlyEnergyCostUsd);

  String get monthlyRevenueUsdStr => formatDouble(monthlyRevenueUsd);

  String get powerKwStr => formatDouble(powerKw);

  String get priceMachineUsdStr => formatDouble(priceMachineUsd);

  String get priceSetupUsdStr => formatDouble(priceSetupUsd);

  String get totalCostUsdStr => formatDouble(totalCostUsd);
}
