import 'dart:convert';

CdguProfitLogModel cdguProfitLogModelFromJson(String str) =>
    CdguProfitLogModel.fromJson(json.decode(str));

String cdguProfitLogModelToJson(CdguProfitLogModel data) =>
    json.encode(data.toJson());

class CdguProfitLogModel {
  final int? status;
  final String? message;
  final String? year;
  final String? serialNumber;
  final String? totalEnduserProfit;
  final String? deviceStatus;
  final List<CdguProfitLogEntry>? logs;

  CdguProfitLogModel({
    this.status,
    this.message,
    this.year,
    this.serialNumber,
    this.totalEnduserProfit,
    this.deviceStatus,
    this.logs,
  });

  factory CdguProfitLogModel.fromJson(Map<String, dynamic> json) =>
      CdguProfitLogModel(
        status: _toInt(json['status']) ?? 0,
        message: json['message']?.toString() ?? '',
        year: json['year']?.toString() ?? '',
        serialNumber: json['serial_number']?.toString() ?? '',
        totalEnduserProfit: json['total_enduser_profit']?.toString() ?? '',
        deviceStatus: json['device_status']?.toString() ?? '',
        logs: (json['log'] as List?)
                ?.map((e) => CdguProfitLogEntry.fromJson(
                    (e as Map).cast<String, dynamic>()))
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'status': status,
        'message': message,
        'year': year,
        'serial_number': serialNumber,
        'total_enduser_profit': totalEnduserProfit,
        'device_status': deviceStatus,
        'log': logs?.map((e) => e.toJson()).toList() ?? [],
      };
}

class CdguProfitLogEntry {
  final String? paidDate;
  final String? profit;
  final String? hours;
  final int? minute;
  final String? uptimePercentage;
  final String? labelProfit;

  CdguProfitLogEntry({
    this.paidDate,
    this.profit,
    this.hours,
    this.minute,
    this.uptimePercentage,
    this.labelProfit,
  });

  factory CdguProfitLogEntry.fromJson(Map<String, dynamic> json) =>
      CdguProfitLogEntry(
        paidDate: json['paiddate']?.toString() ?? '',
        profit: json['profit']?.toString() ?? '',
        hours: json['hours']?.toString() ?? '',
        minute: _toInt(json['mintue']),
        uptimePercentage: json['uptimepercentage']?.toString() ?? '',
        labelProfit: json['label_profit']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'paiddate': paidDate,
        'profit': profit,
        'hours': hours,
        'mintue': minute,
        'uptimepercentage': uptimePercentage,
        'label_profit': labelProfit,
      };
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}
