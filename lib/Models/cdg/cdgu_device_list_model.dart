import 'dart:convert';

CdguDeviceListModel cdguDeviceListModelFromJson(String str) =>
    CdguDeviceListModel.fromJson(json.decode(str));

String cdguDeviceListModelToJson(CdguDeviceListModel data) =>
    json.encode(data.toJson());

class CdguDeviceListModel {
  final int? status;
  final String? message;
  final int? isCdg;
  final List<CdguDatum>? data;
  final List<int>? quantity;

  CdguDeviceListModel({
    this.status,
    this.message,
    this.isCdg,
    this.data,
    this.quantity,
  });

  factory CdguDeviceListModel.fromJson(Map<String, dynamic> json) {
    final dynamic quantityValue = json['quantity'];
    final List<int> parsedQuantity = _parseQuantity(quantityValue);

    return CdguDeviceListModel(
      status: json['status'],
      message: json['message']?.toString(),
      isCdg: _toInt(json['is_cdgu'] ?? json['is_cdg']),
      data: json['data'] == null
          ? []
          : List<CdguDatum>.from(
              json['data'].map((x) => CdguDatum.fromJson(x))),
      quantity: parsedQuantity,
    );
  }

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'is_cdgu': isCdg,
        'data': data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        'quantity': quantity == null
            ? []
            : List<dynamic>.from(quantity!.map((x) => x)),
      };

  static List<int> _parseQuantity(dynamic value) {
    if (value is List) {
      return value
          .map((e) => _toInt(e))
          .whereType<int>()
          .toSet()
          .toList()
        ..sort();
    }
    return List<int>.generate(49, (index) => index + 1);
  }
}

class CdguDatum {
  final String? id;
  final String? type;
  final String? image;
  final String? image2;
  final String? coin;
  final String? deviceCostUsdc;
  final String? deviceCostEur;
  final String? shippingCostUsdc;
  final String? shippingCostEur;
  final String? fxRate;
  final String? activationFeeUsdc;
  final String? userProfitUsdc;
  final String? endUserProfitUsdc;
  final String? labelDeviceCostEur;
  final String? labelDeviceCostUsdc;
  final String? labelShippingCostEur;
  final String? labelShippingCostUsdc;
  final String? labelProfit;
  final String? labelEnduserProfitUsd;
  final String? contractYearsTotal;
  final String? contractLabel;
  final String? labelProfitPhase1;
  final String? labelProfitPhase2;
  final String? totalContractRevenue;

  CdguDatum({
    this.id,
    this.type,
    this.image,
    this.image2,
    this.coin,
    this.deviceCostUsdc,
    this.deviceCostEur,
    this.shippingCostUsdc,
    this.shippingCostEur,
    this.fxRate,
    this.activationFeeUsdc,
    this.userProfitUsdc,
    this.endUserProfitUsdc,
    this.labelDeviceCostEur,
    this.labelDeviceCostUsdc,
    this.labelShippingCostEur,
    this.labelShippingCostUsdc,
    this.labelProfit,
    this.labelEnduserProfitUsd,
    this.contractYearsTotal,
    this.contractLabel,
    this.labelProfitPhase1,
    this.labelProfitPhase2,
    this.totalContractRevenue,
  });

  factory CdguDatum.fromJson(Map<String, dynamic> json) {
    return CdguDatum(
      id: _firstString(json, const ['id', 'device_id']),
      type: _firstString(json, const ['type', 'device_type']) ?? 'CDG USDC',
      image: _firstString(json, const ['image']),
      image2: _firstString(json, const ['image_2', 'image2']),
      coin: _firstString(json, const ['coin']),
      deviceCostUsdc: _firstString(json, const [
        'device_cost_usdc',
        'deviceCostUsdc',
        'device_cost',
      ]),
      deviceCostEur: _firstString(json, const [
        'device_cost_eur',
        'deviceCostEur',
      ]),
      shippingCostUsdc: _firstString(json, const [
        'shipping_cost_usdc',
        'shippingCostUsdc',
        'shippingCost',
      ]),
      shippingCostEur: _firstString(json, const [
        'shipping_cost_eur',
        'shippingCostEur',
      ]),
      fxRate: _firstString(json, const [
        'fx_rate',
        'eur_to_usdc_rate',
        'conversion_rate',
        'conversionRate',
      ]),
      activationFeeUsdc: _firstString(json, const [
        'activation_fee_usdc',
        'activationFeeUsdc',
        'activate_fee',
      ]),
      userProfitUsdc: _firstString(json, const [
        'user_profit_usdc',
        'label_profit',
        'profit_usdc',
      ]),
      endUserProfitUsdc: _firstString(json, const [
        'end_user_profit_usdc',
        'label_enduser_profit_usd',
        'label_enduser_profit',
      ]),
      labelDeviceCostEur: _firstString(json, const ['label_device_cost']),
      labelDeviceCostUsdc:
          _firstString(json, const ['label_device_cost_usdc']),
      labelShippingCostEur: _firstString(json, const ['label_shippingCost']),
      labelShippingCostUsdc:
          _firstString(json, const ['label_shippingCost_usdc']),
      labelProfit: _firstString(json, const ['label_profit']),
      labelEnduserProfitUsd:
          _firstString(json, const ['label_enduser_profit_usd']),
        contractYearsTotal: _firstString(json, const ['contract_years_total']),
        contractLabel: _firstString(json, const ['contract_label']),
        labelProfitPhase1: _firstString(json, const ['label_profit_phase1']),
        labelProfitPhase2: _firstString(json, const ['label_profit_phase2']),
        totalContractRevenue:
            _firstString(json, const ['total_contract_revenue']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'image': image,
        'image_2': image2,
        'coin': coin,
        'device_cost_usdc': deviceCostUsdc,
        'device_cost_eur': deviceCostEur,
        'shipping_cost_usdc': shippingCostUsdc,
        'shipping_cost_eur': shippingCostEur,
        'fx_rate': fxRate,
        'activation_fee_usdc': activationFeeUsdc,
        'user_profit_usdc': userProfitUsdc,
        'end_user_profit_usdc': endUserProfitUsdc,
        'label_device_cost': labelDeviceCostEur,
        'label_device_cost_usdc': labelDeviceCostUsdc,
        'label_shippingCost': labelShippingCostEur,
        'label_shippingCost_usdc': labelShippingCostUsdc,
        'label_profit': labelProfit,
        'label_enduser_profit_usd': labelEnduserProfitUsd,
        'contract_years_total': contractYearsTotal,
        'contract_label': contractLabel,
        'label_profit_phase1': labelProfitPhase1,
        'label_profit_phase2': labelProfitPhase2,
        'total_contract_revenue': totalContractRevenue,
      };
}

String? _firstString(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return value.toString();
    }
  }
  return null;
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
