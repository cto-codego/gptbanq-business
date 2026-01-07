import 'dart:convert';

import 'package:gptbanqbusiness/Models/status_model.dart';
import 'package:gptbanqbusiness/networking/app_config.dart';
import 'package:gptbanqbusiness/networking/network_manager.dart';
import 'package:gptbanqbusiness/utils/api_exception.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../../../utils/get_imei.dart';

class SplashRepo {
  Future getLanguage() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
       String imei = (await UserDataManager().getImei()).trim();
    if (imei.isEmpty) {
      imei = await DeviceIMEI().creatrandom();
    }
      String language = await UserDataManager().getDefaultLanguage();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "imei": imei,
        "language": language
      };

      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.languageApi);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    } catch (e) {
      debugPrint(e.toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    }
  }
}
