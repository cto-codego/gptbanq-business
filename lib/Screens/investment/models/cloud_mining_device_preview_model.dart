// ---------- helpers ----------
double? parseDouble(String? v) {
  if (v == null || v.trim().isEmpty) return null;
  return double.tryParse(v.replaceAll(',', ''));
}
// --------------------------------

class CloudMiningDevicePreviewModel {
  final int? status;
  final String? message;
  final PreviewMachine? machine;
  final List<PayFrom>? payFrom;
  final List<int>? quantity;

  CloudMiningDevicePreviewModel({
    this.status,
    this.message,
    this.machine,
    this.payFrom,
    this.quantity,
  });

  factory CloudMiningDevicePreviewModel.fromJson(Map<String, dynamic> json) =>
      CloudMiningDevicePreviewModel(
        status: json["status"],
        message: json["message"]?.toString(),
        machine: json["machine"] == null
            ? null
            : PreviewMachine.fromJson(json["machine"]),
        payFrom: (json["pay_from"] as List<dynamic>?)
            ?.map((x) => PayFrom.fromJson(x))
            .toList(),
        quantity: (json["quantity"] as List<dynamic>?)
            ?.map((x) => x is num ? x.toInt() : int.tryParse("$x") ?? 0)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "machine": machine?.toJson(),
    "pay_from": payFrom?.map((x) => x.toJson()).toList(),
    "quantity": quantity,
  };
}

class PreviewMachine {
  final String? note;
  final String? subTotalLabel;
  final String? electricityLabel;
  final String? symbol;
  final String? btcPriceUsd;
  final String? electricityCostUsdPerKwh;
  final String? hashpriceUsdPerThDay;
  final DevicePreview? preview;

  PreviewMachine({
    this.note,
    this.subTotalLabel,
    this.electricityLabel,
    this.symbol,
    this.btcPriceUsd,
    this.electricityCostUsdPerKwh,
    this.hashpriceUsdPerThDay,
    this.preview,
  });

  factory PreviewMachine.fromJson(Map<String, dynamic> json) => PreviewMachine(
    note: json["note"]?.toString(),
    subTotalLabel: json["sub_total_label"]?.toString(),
    electricityLabel: json["electricity_label"]?.toString(),
    symbol: json["symbol"]?.toString(),
    btcPriceUsd: json["btc_price_usd"]?.toString(),
    electricityCostUsdPerKwh:
    json["electricity_cost_usd_per_kwh"]?.toString(),
    hashpriceUsdPerThDay: json["hashprice_usd_per_th_day"]?.toString(),
    preview: json["preview"] == null
        ? null
        : DevicePreview.fromJson(json["preview"]),
  );

  Map<String, dynamic> toJson() => {
    "note": note,
    "sub_total_label": subTotalLabel,
    "electricity_label": electricityLabel,
    "symbol": symbol,
    "btc_price_usd": btcPriceUsd,
    "electricity_cost_usd_per_kwh": electricityCostUsdPerKwh,
    "hashprice_usd_per_th_day": hashpriceUsdPerThDay,
    "preview": preview?.toJson(),
  };

  // helpers
  double? get btcPriceUsdNum => parseDouble(btcPriceUsd);
  double? get electricityCostUsdPerKwhNum =>
      parseDouble(electricityCostUsdPerKwh);
  double? get hashpriceUsdPerThDayNum => parseDouble(hashpriceUsdPerThDay);
}

class DevicePreview {
  final String? image;
  final String? deviceId;
  final String? model;

  final String? dailyEnergyCostUsd;
  final String? dailyNetProfitUsd;
  final String? dailyRevenueUsd;
  final String? electricityCostPerKwh;
  final String? powerKw;
  final String? hashrateThS;
  final String? roiDays;
  final String? monthlyEnergyCostUsd;
  final String? priceMachineUsd;
  final String? priceSetupUsd;
  final String? totalCostUsd;
  final String? totalPay;

  DevicePreview({
    this.image,
    this.deviceId,
    this.model,
    this.dailyEnergyCostUsd,
    this.dailyNetProfitUsd,
    this.dailyRevenueUsd,
    this.electricityCostPerKwh,
    this.powerKw,
    this.hashrateThS,
    this.roiDays,
    this.monthlyEnergyCostUsd,
    this.priceMachineUsd,
    this.priceSetupUsd,
    this.totalCostUsd,
    this.totalPay,
  });

  factory DevicePreview.fromJson(Map<String, dynamic> json) => DevicePreview(
    image: json["image"]?.toString(),
    deviceId: json["device_id"]?.toString(),
    model: json["model"]?.toString(),
    dailyEnergyCostUsd: json["daily_energy_cost_usd"]?.toString(),
    dailyNetProfitUsd: json["daily_net_profit_usd"]?.toString(),
    dailyRevenueUsd: json["daily_revenue_usd"]?.toString(),
    electricityCostPerKwh: json["electricity_cost_per_kwh"]?.toString(),
    powerKw: json["power_kw"]?.toString(),
    hashrateThS: json["hashrate_th_s"]?.toString(),
    roiDays: json["roi_days"]?.toString(),
    monthlyEnergyCostUsd: json["monthly_energy_cost_usd"]?.toString(),
    priceMachineUsd: json["price_machine_usd"]?.toString(),
    priceSetupUsd: json["price_setup_usd"]?.toString(),
    totalCostUsd: json["total_cost_usd"]?.toString(),
    totalPay: json["total_pay"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "image": image,
    "device_id": deviceId,
    "model": model,
    "daily_energy_cost_usd": dailyEnergyCostUsd,
    "daily_net_profit_usd": dailyNetProfitUsd,
    "daily_revenue_usd": dailyRevenueUsd,
    "electricity_cost_per_kwh": electricityCostPerKwh,
    "power_kw": powerKw,
    "hashrate_th_s": hashrateThS,
    "roi_days": roiDays,
    "monthly_energy_cost_usd": monthlyEnergyCostUsd,
    "price_machine_usd": priceMachineUsd,
    "price_setup_usd": priceSetupUsd,
    "total_cost_usd": totalCostUsd,
    "total_pay": totalPay,
  };
}

class PayFrom {
  final String? availableBalance;
  final String? ibanId;
  final String? label;
  final String? currency;
  final String? balance;
  final String? iban;
  final String? showlabel;

  PayFrom({
    this.availableBalance,
    this.ibanId,
    this.label,
    this.currency,
    this.balance,
    this.iban,
    this.showlabel,
  });

  factory PayFrom.fromJson(Map<String, dynamic> json) => PayFrom(
    availableBalance: json["availableBalance"]?.toString(),
    ibanId: json["iban_id"]?.toString(),
    label: json["label"]?.toString(),
    currency: json["currency"]?.toString(),
    balance: json["balance"]?.toString(),
    iban: json["iban"]?.toString(),
    showlabel: json["showlabel"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "availableBalance": availableBalance,
    "iban_id": ibanId,
    "label": label,
    "currency": currency,
    "balance": balance,
    "iban": iban,
    "showlabel": showlabel,
  };
}
