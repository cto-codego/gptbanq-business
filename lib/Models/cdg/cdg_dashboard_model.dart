// To parse this JSON data, do
//
//     final cdgDashboardModel = cdgDashboardModelFromJson(jsonString);

import 'dart:convert';

CdgDashboardModel cdgDashboardModelFromJson(String str) =>
    CdgDashboardModel.fromJson(json.decode(str));

String cdgDashboardModelToJson(CdgDashboardModel data) =>
    json.encode(data.toJson());

class CdgDashboardModel {
  final int? status;
  final String? message;
  final String? coin;
  final String? logo;
  final String? balance;
  final String? usdBalance;
  final String? price;
  final int? totalDevice;
  final int? totalWorking;
  final int? totalOffline;
  final String? popupText;
  final int? stakeUnStakeButton;
  final int? convertBtn;
  final String? stakeBtn;
  final String? unStakeBtn;
  final String? unStakeAlert;
  final List<Device>? device;
  final List<Device>? offline;
  final List<Device>? working;

  CdgDashboardModel(
      {this.status,
      this.message,
      this.coin,
      this.logo,
      this.balance,
      this.usdBalance,
      this.price,
      this.totalDevice,
      this.totalWorking,
      this.totalOffline,
      this.stakeUnStakeButton,
      this.device,
      this.offline,
      this.working,
      this.stakeBtn,
      this.unStakeBtn,
      this.unStakeAlert,
      this.convertBtn,
      this.popupText});

  factory CdgDashboardModel.fromJson(Map<String, dynamic> json) =>
      CdgDashboardModel(
        status: json["status"],
        message: json["message"],
        coin: json["coin"],
        logo: json["logo"],
        balance: json["balance"],
        usdBalance: json["usd_balance"],
        price: json["price"],
        totalDevice: json["total_device"],
        totalWorking: json["total_working"],
        totalOffline: json["total_offline"],
        popupText: json["popup_text"],
        stakeUnStakeButton: json["stake_untsake_button"],
        stakeBtn: json["stake_btn"],
        unStakeBtn: json["unstake_btn"],
        unStakeAlert: json["unstake_alert"],
        convertBtn: json["convert_btn"],
        device: json["device"] == null
            ? []
            : List<Device>.from(json["device"]!.map((x) => Device.fromJson(x))),
        offline: json["offline"] == null
            ? []
            : List<Device>.from(
                json["offline"]!.map((x) => Device.fromJson(x))),
        working: json["working"] == null
            ? []
            : List<Device>.from(
                json["working"]!.map((x) => Device.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "status": status,
        "message": message,
        "coin": coin,
        "logo": logo,
        "balance": balance,
        "usd_balance": usdBalance,
        "price": price,
        "total_device": totalDevice,
        "total_working": totalWorking,
        "total_offline": totalOffline,
        "popup_text": popupText,
        "stake_untsake_button": stakeUnStakeButton,
        "stake_btn": stakeBtn,
        "unstake_btn": unStakeBtn,
        "convert_btn": convertBtn,
        "unstake_alert": unStakeAlert,
        "device": device == null
            ? []
            : List<dynamic>.from(device!.map((x) => x.toJson())),
        "offline": offline == null
            ? []
            : List<dynamic>.from(offline!.map((x) => x.toJson())),
        "working": working == null
            ? []
            : List<dynamic>.from(working!.map((x) => x.toJson())),
      };
}

class Device {
  final String? orderId;
  final String? serialNumber;
  final String? status;
  final String? image;
    final int? contractPhase;
    final String? profitPerDay;
    final String? phase;
    final int? daysActive;
    final int? daysRemaining;
    final int? phase2In;

  Device({
    this.orderId,
    this.serialNumber,
    this.status,
    this.image,
        this.contractPhase,
        this.profitPerDay,
        this.phase,
        this.daysActive,
        this.daysRemaining,
        this.phase2In,
  });

  factory Device.fromJson(Map<String, dynamic> json) => Device(
        orderId: json["order_id"],
        serialNumber: json["serial_number"],
        status: json["status"],
        image: json["image"],
                contractPhase: json["contract_phase"],
                profitPerDay: json["profit_per_day"],
                phase: json["phase"],
                daysActive: json["days_active"],
                daysRemaining: json["days_remaining"],
                phase2In: json["phase2_in"],
      );

  Map<String, dynamic> toJson() => {
        "order_id": orderId,
        "serial_number": serialNumber,
        "status": status,
        "image": image,
                "contract_phase": contractPhase,
                "profit_per_day": profitPerDay,
                "phase": phase,
                "days_active": daysActive,
                "days_remaining": daysRemaining,
                "phase2_in": phase2In,
      };
}
