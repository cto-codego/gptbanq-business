// To parse this JSON data, do
//
//     final userAppStatusModel = UserAppStatusModel.fromJson(jsonMap);

import 'dart:convert';

UserAppStatusModel userAppStatusModelFromJson(String str) =>
    UserAppStatusModel.fromJson(json.decode(str) as Map<String, dynamic>);

String userAppStatusModelToJson(UserAppStatusModel data) =>
    json.encode(data.toJson());

class UserAppStatusModel {
  int? status;
  String? message;
  String? title;
  String? email;
  String? version;
  int? locationhide; // prefer int?
  Button? button; // nullable
  String? language;

  UserAppStatusModel({
    this.status,
    this.title,
    this.email,
    this.version,
    this.locationhide,
    this.button,
    this.message,
    this.language,
  });

  factory UserAppStatusModel.fromJson(Map<String, dynamic> json) {
    // status could come as number or string
    final rawStatus = json['status'];
    final int? parsedStatus = (rawStatus is int)
        ? rawStatus
        : int.tryParse(rawStatus?.toString() ?? '');

    return UserAppStatusModel(
      status: parsedStatus,
      title: json['title'] as String?,
      email: json['email'] as String?,
      version: json['version'] as String?,
      locationhide: (json['locationhide'] is int)
          ? json['locationhide'] as int
          : int.tryParse(json['locationhide']?.toString() ?? ''),
      button: (json['button'] is Map<String, dynamic>)
          ? Button.fromJson(json['button'] as Map<String, dynamic>)
          : null,
      // ✅ guard missing/nullable button
      message: json['message'] as String?,
      language: json['language'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'status': status,
      'title': title,
      'email': email,
      'version': version,
      'locationhide': locationhide,
      'message': message,
      'language': language,
    };
    if (button != null) {
      map['button'] = button!.toJson(); // ✅ include only when present
    }
    return map;
  }
}

class Button {
  final String? appDarkButtonColor;
  final String? appLightButtonColor;
  final String? transferButtonColor;
  final String? depositButtonColor;

  Button({
    this.appDarkButtonColor,
    this.appLightButtonColor,
    this.transferButtonColor,
    this.depositButtonColor,
  });

  factory Button.fromJson(Map<String, dynamic> json) => Button(
    appDarkButtonColor: json['app_dark_button_color'] as String?,
    appLightButtonColor: json['app_light_button_color'] as String?,
    transferButtonColor: json['transfer_button_color'] as String?,
    depositButtonColor: json['deposit_button_color'] as String?,
  );

  Map<String, dynamic> toJson() => {
    if (appDarkButtonColor != null)
      'app_dark_button_color': appDarkButtonColor,
    if (appLightButtonColor != null)
      'app_light_button_color': appLightButtonColor,
    if (transferButtonColor != null)
      'transfer_button_color': transferButtonColor,
    if (depositButtonColor != null)
      'deposit_button_color': depositButtonColor,
  };
}
