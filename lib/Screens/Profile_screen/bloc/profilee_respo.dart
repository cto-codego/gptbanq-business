import 'dart:convert';

import 'package:gptbanqbusiness/Models/profile/chnage_password_model.dart';
import 'package:gptbanqbusiness/Models/profile/logout_model.dart';
import 'package:gptbanqbusiness/Models/profile/pay_with_model.dart';
import 'package:gptbanqbusiness/Models/profile_info.dart';
import 'package:gptbanqbusiness/Models/status_model.dart';
import 'package:gptbanqbusiness/networking/network_manager.dart';
import 'package:gptbanqbusiness/utils/api_exception.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';

import '../../../networking/app_config.dart';

class ProfileRespo {
  Future getprofiledata() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
      };

      debugPrint("profile bodyData");
      debugPrint(bodyData.toString().toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointprofile);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return ProfileModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    } catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    }
  }

  Future logout() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
      };

      debugPrint("profile bodyData");
      debugPrint(bodyData.toString().toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointlogout);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return LogoutModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    } catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    }
  }

  Future changePassword(
      {required String oldPassword,
      required String newPassword,
      required String confirmPassword}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "oldpassword": oldPassword,
        "password": newPassword,
        "confirm_password": confirmPassword,
      };

      debugPrint("profile bodyData");
      debugPrint(bodyData.toString().toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.changePassword);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return ChangePasswordModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    } catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    }
  }

  Future changePasswordOtp({
    required String requestId,
    required String otp,
  }) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "request_id": requestId,
        "otp": otp,
      };

      debugPrint("profile bodyData");
      debugPrint(bodyData.toString().toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.changePasswordOtp);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    } catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    }
  }

  Future payWith({
    required int payWith,
  }) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "paywith": payWith,
      };

      debugPrint("payWith bodyData");
      debugPrint(bodyData.toString().toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.payWith);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return PayWithModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    } catch (e) {
      debugPrint(e.toString().toString());
      // ignore: use_rethrow_when_possible
      throw (e);
    }
  }
}
