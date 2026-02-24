import 'dart:convert';
import 'dart:io';

import 'package:gptbanqbusiness/Models/Card_details_model.dart';
import 'package:gptbanqbusiness/Models/Dashboard_model.dart';
import 'package:gptbanqbusiness/Models/application.dart';
import 'package:gptbanqbusiness/Models/beneficiary/swift_add_beneficiary_model.dart';
import 'package:gptbanqbusiness/Models/card/card_active_model.dart';
import 'package:gptbanqbusiness/Models/card/card_beneficiary_list_model.dart';
import 'package:gptbanqbusiness/Models/card/card_block_unblock_model.dart';
import 'package:gptbanqbusiness/Models/card/card_design_list_model.dart';
import 'package:gptbanqbusiness/Models/card/card_design_order_model.dart';
import 'package:gptbanqbusiness/Models/card/card_details_model.dart';
import 'package:gptbanqbusiness/Models/card/card_iban_get_custom_account_model.dart';
import 'package:gptbanqbusiness/Models/card/card_iban_list_model.dart';
import 'package:gptbanqbusiness/Models/card/card_limit_default_type_model.dart';
import 'package:gptbanqbusiness/Models/card/card_limit_type_model.dart';
import 'package:gptbanqbusiness/Models/card/card_list_model.dart';
import 'package:gptbanqbusiness/Models/card/card_order_confirm_model.dart';
import 'package:gptbanqbusiness/Models/card/card_order_details_model.dart';
import 'package:gptbanqbusiness/Models/card/card_order_type_model.dart';
import 'package:gptbanqbusiness/Models/card/card_replace_model.dart';
import 'package:gptbanqbusiness/Models/card/card_settings_model.dart';
import 'package:gptbanqbusiness/Models/card/card_to_card_transfer_fee_model.dart';
import 'package:gptbanqbusiness/Models/card/card_topup_confirm_model.dart';
import 'package:gptbanqbusiness/Models/card/card_topup_fee_model.dart';
import 'package:gptbanqbusiness/Models/card/card_type_model.dart';
import 'package:gptbanqbusiness/Models/card/delete_card_beneficiary_model.dart';
import 'package:gptbanqbusiness/Models/card/delete_card_limit_model.dart';
import 'package:gptbanqbusiness/Models/card_ordermodel.dart';
import 'package:gptbanqbusiness/Models/convert/convert_currency_list_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/create_iban_list_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/deposit_dashboard_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/iban_currency_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/iban_kyc_check_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/no_response_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/notification_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/swift_deposit_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/terms_pdf_model.dart';
import 'package:gptbanqbusiness/Models/dashboard/transaction_list_model.dart';
import 'package:gptbanqbusiness/Models/debit_card_model.dart';
import 'package:gptbanqbusiness/Models/debitcardinfo_model.dart';
import 'package:gptbanqbusiness/Models/gift_card/buy_gift_card_confirm_model.dart';
import 'package:gptbanqbusiness/Models/gift_card/gift_card_delete_model.dart';
import 'package:gptbanqbusiness/Models/gift_card/gift_card_details_model.dart';
import 'package:gptbanqbusiness/Models/gift_card/gift_card_get_fee_data_model.dart';
import 'package:gptbanqbusiness/Models/gift_card/gift_card_get_fee_type_model.dart';
import 'package:gptbanqbusiness/Models/gift_card/gift_card_list_model.dart';
import 'package:gptbanqbusiness/Models/gift_card/gift_card_share_model.dart';
import 'package:gptbanqbusiness/Models/iban_list/iban_list.dart';
import 'package:gptbanqbusiness/Models/pdf_model.dart';
import 'package:gptbanqbusiness/Models/status_model.dart';
import 'package:gptbanqbusiness/Models/transaction_approved_model.dart';
import 'package:gptbanqbusiness/Models/transactiondetailsModel.dart';
import 'package:gptbanqbusiness/Models/trx_biometric_confirmation_notifications_model.dart';
import 'package:gptbanqbusiness/Models/wallet_transfer/wallet_transfer_iban_list_model.dart';
import 'package:gptbanqbusiness/networking/app_config.dart';
import 'package:gptbanqbusiness/networking/network_manager.dart';
import 'package:gptbanqbusiness/utils/api_exception.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';


class DashboardRespotary {
  Future getTermsAndConditionsApi() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String ibanId = await UserDataManager().getDashboardIban();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": "iban",
        "device_type": Platform.isAndroid ? "android" : "ios"
      };

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());

      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.termsAndCon);

      debugPrint("response : $response");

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

  Future getdashboard() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String ibanId = await UserDataManager().getDashboardIban();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "iban_id": ibanId
      };

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());

      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointGetallwallet);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return DashboardModel.fromJson(jsonResponse);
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



  Future<StatusModel> approveBrowserLogin(
      {String? uniqueId, int? loginStatus}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": uniqueId,
        "status": loginStatus,
      };

      debugPrint("approveBrowserLogin bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointApproveBrowserLogin);

      debugPrint("response : $response");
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

  // Future<UpdateModel> checkupdatefun(
  //     {String? uniqueId, int? loginStatus}) async {
  //   try {
  //     String userId = await UserDataManager().getUserId();
  //     String token = await UserDataManager().getToken();
  //
  //     Map<String, dynamic> bodyData = {
  //       "authkey": AppConfig.authKey,
  //       "secretkey": AppConfig.secretKey,
  //       "whitelablel": AppConfig.whiteLabel,
  //       "user_id": userId,
  //       "token": token,
  //     };
  //
  //     debugPrint("approveBrowserLogin bodyData");
  //     debugPrint(bodyData.toString());
  //     Response? response = await NetworkManager().callApi(
  //         method: HttpMethod.Post,
  //         body: bodyData,
  //         urlEndPoint: AppConfig.endPointcheckappversion);
  //
  //     debugPrint("response : $response");
  //     Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
  //     return UpdateModel.fromJson(jsonResponse);
  //   } on ApiException catch (e) {
  //     debugPrint(e.toString());
  //     // ignore: use_rethrow_when_possible
  //     throw (e);
  //   } catch (e) {
  //     debugPrint(e.toString());
  //     // ignore: use_rethrow_when_possible
  //     throw (e);
  //   }
  // }

  Future Sendemail({String? email, iban}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "email": email,
        "iban_id": iban
      };

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointSharemail);

      debugPrint("response : $response");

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

  Future closenotify({String? id}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "noti_id": id,
      };

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointclosenotifcation);

      debugPrint("response : $response");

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

  Future ordercard({String? type}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": type,
      };

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointordercard);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return DebitFees.fromJson(jsonResponse);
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

  Future debitcardinform({String? cardId, String? pin}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "card_id": cardId,
        "pin": pin
      };
      debugPrint("fetchCardDetail bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointgetcarddetails);

      debugPrint("response Debit card : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return Debitcardinfo.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<StatusModel> updateCardSetting({
    String? cardId,
    String? settingName,
    String? settingValue,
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
        "card_id": cardId,
        "setting_name": settingName,
        "setting_value": settingValue,
      };

      debugPrint("fetchCardDetail bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointUpdateCardSettings);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future movebalance({String? amount, ibanid}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        'amount': amount,
        "type": "debit",
        "iban_id": ibanid
      };

      debugPrint(bodyData.toString());

      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointMovebalancetodebit);

      debugPrint("move wallet to debit : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<StatusModel> approvmovewalletsfun(
      {String? uniqueId, String? completed}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": uniqueId,
        "status": completed,
      };

      debugPrint("ApproveVirtualCarLoadEvent bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointconfirmmovewallet);

      debugPrint("ApproveVirtualCarLoadEvent response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future checkcard() async {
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

      debugPrint("fetchCardDetail bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointIbancheckcard);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return Cardordermodel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<StatusModel> resetCardPin({
    String? cardId,
    String? cardPin,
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
        "card_id": cardId,
        "card_pin": cardPin,
      };

      debugPrint("fetchCardDetail bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointResetCardPin);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future DebitCarddetails() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "card_id": '',
      };

      debugPrint(" bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointCreditcarddetails);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return CardDetails.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future transactiondetails({String? id}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": id,
      };

      debugPrint(" bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointtrxdetails);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return Transactiondetailsmodel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future approveTransaction({String? uniqueId, String? completed}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": uniqueId,
        "status": completed,
      };

      debugPrint("approveBrowserLogin bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointApproveTransaction);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return TransactionApprovedModel.fromJson(jsonResponse);
      }
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<StatusModel> approveEurotoiban(
      {String? uniqueId, String? completed}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": uniqueId,
        "status": completed,
      };

      debugPrint("approveBrowserLogin bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointApproveeurotoiban);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<StatusModel> approveEurotocrypto(
      {String? uniqueId, String? completed}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": uniqueId,
        "status": completed,
      };

      debugPrint("approveBrowserLogin bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointApproveeurotocrypto);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future Dawnloadinvoice({String? id}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": id,
      };

      debugPrint(" bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointdawnloainvoice);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return Pdfmodel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future debitCardactivate({String? cardnumber, String? activate}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "card_number": cardnumber,
        "active_code": activate
      };

      debugPrint("prepaidCardFee bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointdebitCardActivatenew);

      debugPrint("prepaidCardFeeresponse : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<StatusModel> activatedeitCard(
      {String? cardNumber, String? cvv, String? mm, String? yy}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "card_number": cardNumber,
        "cvv": cvv,
        "mm": mm,
        "yy": yy,
      };

      debugPrint("activatePrepaidCard bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointdebitcard_activate);

      debugPrint("activatePrepaidCard response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future debitcardfees({String? type}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": type,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointdebitcard_fees);

      debugPrint("Debit card fees : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return DebitFees.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future<StatusModel> deitCardOrder() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "account_id": Application.accountId,
      };

      debugPrint("prepaidCardOrder bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
        method: HttpMethod.Post,
        body: bodyData,
        urlEndPoint: AppConfig.endPointdebitcard_order,
      );

      debugPrint("prepaidCardOrder : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response?.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  //gift card api
  Future giftCardList() async {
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

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.giftCardList);

      debugPrint("Debit card fees : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return GiftCardListModel.fromJson(jsonResponse);
      }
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

  Future giftCardGetFeeType() async {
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

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.giftCardGetFeeType);

      debugPrint("Debit card fees : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        UserDataManager().giftCardSave(jsonResponse["cardType"][0] ?? "");
        UserDataManager()
            .giftCardIbanSave(jsonResponse["iban"][0]["iban_id"] ?? "");

        debugPrint("${jsonResponse["cardType"][0]}");
        debugPrint("${jsonResponse["iban"][0]["iban_id"]}");
        return GiftCardGetFeeTypeModel.fromJson(jsonResponse);
      }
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

  Future giftCardGetFeeData({required String amount}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String card = await UserDataManager().getGiftCard();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": card,
        "amount": amount,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.giftCardGetFeeData);

      debugPrint("Debit card fees : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return GiftCardGetFeeDataModel.fromJson(jsonResponse);
      }
      // return GiftCardGetFeeDataModel.fromJson(jsonResponse);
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

  Future giftCardOrderConfirm() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String card = await UserDataManager().getGiftCard();
      String iban = await UserDataManager().getGiftCardIban();
      String amount = await UserDataManager().getGiftCardAmount();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": card,
        "iban_id": iban,
        "amount": amount,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.giftCardOrderConfirm);

      debugPrint("Debit card fees : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      return BuyGiftCardConfirmModel.fromJson(jsonResponse);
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

  Future giftCardDetails() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getGiftCardIban();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "card_id": cardId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.giftCardDetails);

      debugPrint("Debit card fees : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return GiftCardDetailsModel.fromJson(jsonResponse);
      }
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

  Future giftCardDelete() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getGiftCardDeleteCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "card_id": cardId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.giftCardDelete);

      debugPrint("Debit card fees : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      return GiftCardDeleteModel.fromJson(jsonResponse);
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

  Future giftCardShare() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getGiftCardDeleteCardId();
      String email = await UserDataManager().getGiftCardShareEmail();
      String name = await UserDataManager().getGiftCardShareName();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "card_id": cardId,
        "email": email,
        "name": name,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.giftCardShare);

      debugPrint("Debit card fees : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      return GiftCardShareModel.fromJson(jsonResponse);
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

  Future cardList() async {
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

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardList);

      debugPrint("card List : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardListModel.fromJson(jsonResponse);
      }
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

  Future cardOrderType() async {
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

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardOrderType);

      debugPrint("card type : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardOrderTypeModel.fromJson(jsonResponse);
      }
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

  Future cardType() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardType = await UserDataManager().getCardType();
      String type = await UserDataManager().getCard();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": type,
        "cardType": cardType,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardType);

      debugPrint("card type : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        UserDataManager().userAddressSave(jsonResponse["address"].toString());
        UserDataManager().userCitySave(jsonResponse["postalcode"].toString());
        UserDataManager().userPostalCodeSave(jsonResponse["city"].toString());
        UserDataManager().userCountySave(
            jsonResponse["shipping"]["country"][0]["country_code"].toString());

        return CardTypeModel.fromJson(jsonResponse);
      }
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

  Future cardOrderDetails() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardType = await UserDataManager().getCardType();
      String type = await UserDataManager().getCard();
      String country = await UserDataManager().getUserCountry();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": type,
        "cardType": cardType,
        "service": "order",
        "country": country,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardServiceFee);

      debugPrint("card details : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        UserDataManager()
            .cardShippingCostSave(jsonResponse["shipping_cost"].toString());
        return CardOderDetailsModel.fromJson(jsonResponse);
      }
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

  Future cardOrderConfirm({required String ibanId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String type = await UserDataManager().getCard();
      String cardType = await UserDataManager().getCardType();
      String country = await UserDataManager().getUserCountry();
      String address = await UserDataManager().getUserAddress();
      String city = await UserDataManager().getUserCity();
      String postalCode = await UserDataManager().getUserPostalCode();
      String shippingCost = await UserDataManager().getCardShippingCost();
      String cardHolder = await UserDataManager().getCardHolder();
      String cardDesignOrderId = await UserDataManager().getCArdDesignOrderId();


      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "service": "order",
        "type": type,
        "cardType": cardType,
        "iban_id": ibanId,
        "card_holder": cardHolder,
        "shipping_cost": shippingCost,
        "address": address,
        "city": city,
        "country": country,
        "zipcode": postalCode,
        "card_design_id": cardDesignOrderId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardOrderConfirm);

      debugPrint("card order confirm : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardOrderConfirmModel.fromJson(jsonResponse);
      }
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

  Future cardDetails() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardDetails);

      debugPrint("card details : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        // Decode the JSON string
        Map<String, dynamic> data = jsonResponse;

        String dailyLimit = data['card']['card_setting']['daily_limit'];
        String contactlessLimit =
            data['card']['card_setting']['contactless_limit'];
        String onlineValue = data['card']['card_setting']['online'];
        String contactlessValue = data['card']['card_setting']['contactless'];
        String recurringValue = data['card']['card_setting']['recurring'];
        String pinBlockUnblock = data['card']['card_setting']['atml_block'];
        String senderId = data['card']['cid'];

        UserDataManager().cardDailyLimitSave(dailyLimit);
        UserDataManager().cardContactlessLimitSave(contactlessLimit);
        UserDataManager().cardOnlineSave(onlineValue);
        UserDataManager().cardContactlessSave(contactlessValue);
        UserDataManager().cardRecurringSave(recurringValue);
        UserDataManager().pinBlockUnblockSave(pinBlockUnblock);
        UserDataManager().cardToCardTransferSenderIdSave(senderId);

        return UserCardDetailsModel.fromJson(jsonResponse);
      }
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

  Future cardLimitType() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardLimitTypeApi);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      return CardLimitTypeModel.fromJson(jsonResponse);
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

  Future deleteCardLimitTypeApi({required String limitId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "limit_id": limitId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.deleteCardLimitTypeApi);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      return DeleteCardLimitModel.fromJson(jsonResponse);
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

  Future deviceInfo() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String deviceInfo = await UserDataManager().getUserDeviceInfo();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "device_info": deviceInfo,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.deiceInfo);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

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

  Future userCurrentLocation({required String screen}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String email = await UserDataManager().getUserEmail();
      String token = await UserDataManager().getToken();
      String deviceInfo = await UserDataManager().getUserDeviceInfo();
      String longs = await UserDataManager().getLongData();
      String lat = await UserDataManager().getLetData();
      String userName = await UserDataManager().getUserNameData();

      Map<String, dynamic> bodyData = {
        "uname": userName,
        "user_id": userId,
        "whitelabel_id": AppConfig.whiteLabel,
        "email": email,
        "longs": longs,
        "lat": lat,
        "screen": screen,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          userBaseUrl2: true,
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.userCurrentLocation);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      return NoResponseModel.fromJson(jsonResponse);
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

  Future cardActive() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();
      String cardNumber = await UserDataManager().getActiveCardNumber();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "cardnumber": cardNumber,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardActiveDetails);

      debugPrint("card active : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardActiveModel.fromJson(jsonResponse);
      }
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

  Future cardSettings() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();
      String dailyLimit = await UserDataManager().getCardDailyLimit();
      String contactlessLimit =
          await UserDataManager().getCardContactlessLimit();
      String online = await UserDataManager().getCardOnline();
      String contactless = await UserDataManager().getCardContactless();
      String recurring = await UserDataManager().getCardRecurring();
      String pinBlock = await UserDataManager().getPinBlockUnblock();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "daily_limit": dailyLimit,
        "contactless_limit": contactlessLimit,
        "online": online,
        "contactless": contactless,
        "recurring": recurring,
        "atml_block": pinBlock,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardSetting);

      debugPrint("card Settings : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardSettingsModel.fromJson(jsonResponse);
      }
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

  Future cardBlockUnblock() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();
      String blockUnblock = await UserDataManager().getCardBlockUnblockStatus();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "status": blockUnblock,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardBlockUnblock);

      debugPrint("card Block Unblock : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardBlockUnblockModel.fromJson(jsonResponse);
      }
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

  Future cardReplace() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardReplace);

      debugPrint("card Replace : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardReplaceModel.fromJson(jsonResponse);
      }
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

  Future cardIbanList() async {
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

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardIbanList);

      debugPrint("card Iban List : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        String selectedIban = jsonResponse["ibaninfo"][0]["iban_id"];
        UserDataManager().cardIbanSelectSave(selectedIban);
        return CardIbanListModel.fromJson(jsonResponse);
      }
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

  Future cardTopupFee({required String ibanId}) async {
    try {
      debugPrint("iban id: $ibanId");
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();
      String amount = await UserDataManager().getPrepaidCardAmount();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "amount": amount,
        "iban_id": ibanId
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardTopupAmount);

      debugPrint("cardTopupFee : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardTopUpFeeModel.fromJson(jsonResponse);
      }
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

  Future cardTopupConfirm({required String ibanId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();
      String amount = await UserDataManager().getPrepaidCardAmount();
      // String iban = await UserDataManager().getCardIbanSelected();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "amount": amount,
        "iban_id": ibanId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardTopupConfirm);

      debugPrint("cardTopupConfirm : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardTopUpConfirmModel.fromJson(jsonResponse);
      }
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

  Future cardLimitDefaultType() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardLimitDefaultTypeApi);

      debugPrint("update card limit : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

      return CardLimitDefaultTypeModel.fromJson(jsonResponse);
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

  Future addCardLimitType(
      {required String maxAmount,
      required String type,
      required String maxAttempts,
      required String currency,
      required String editType,
      required String period}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "type": type,
        "maxAmount": maxAmount,
        "maxAttempts": maxAttempts,
        "period": period,
        "currency": currency,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.addCardLimitTypeApi);

      debugPrint("update card limit : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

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

  Future updateCardLimitType(
      {required String maxAmount,
      required String maxAttempts,
      required String limitId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "maxAmount": maxAmount,
        "maxAttempts": maxAttempts,
        "limit_id": limitId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.updateCardLimitTypeApi);

      debugPrint("update card limit : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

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

  Future cardChangePinApi({required String pin}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardId = await UserDataManager().getCardId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cid": cardId,
        "pin": pin,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardChangePinApi);

      debugPrint("update card limit : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      debugPrint(jsonResponse.toString());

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

  Future trxBiometricConfirmationDetails({String? uniqueId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": uniqueId,
      };

      debugPrint("trx_biometric_confirmation details bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.trxPaymentDetails);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return TrxBiometricConfirmationNotificationsModel.fromJson(
            jsonResponse);
      }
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

  Future trxBiometricConfirmOrCancel(
      {String? uniqueId, String? loginStatus}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": uniqueId,
        "status": loginStatus,
      };

      debugPrint("trx_biometric_confirmation bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.trxPaymentConfirmOrCancel);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return TransactionApprovedModel.fromJson(jsonResponse);
      }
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

  Future getCardBeneficiaryList({String? uniqueId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token
      };

      debugPrint("Card beneficiary List Body");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardBeneficiaryList);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardBeneficiaryListModel.fromJson(jsonResponse);
      }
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

  Future addCardBeneficiary() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String email = await UserDataManager().getAddCardBeneficiaryEmail();
      String card = await UserDataManager().getAddCardBeneficiaryCard();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "email": email,
        "card": card,
      };

      debugPrint("Add Card beneficiary body");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.addCardBeneficiary);

      debugPrint("response : $response");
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

  Future deleteCardBeneficiary() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardBeneficiaryId = await UserDataManager().getCardBeneficiaryId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cbeneficary_id": cardBeneficiaryId,
      };

      debugPrint("delete card beneficiary bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.deleteCardBeneficiary);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return DeleteCardBeneficiaryModel.fromJson(jsonResponse);
      }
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

  Future cardToCardTransferFees() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardBeneficiaryId = await UserDataManager().getCardBeneficiaryId();
      String amount = await UserDataManager().getCardToCardTransferAmount();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cbeneficary_id": cardBeneficiaryId,
        "amount": amount,
      };

      debugPrint("card to card transfer details bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardToCardTransferFee);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CardToCardTransferFeeModel.fromJson(jsonResponse);
      }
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

  Future cardToCardTransferConfirm({String? uniqueId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String cardBeneficiaryId = await UserDataManager().getCardBeneficiaryId();
      String amount = await UserDataManager().getCardToCardTransferAmount();
      String senderId = await UserDataManager().getCardToCardTransferSenderId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "cbeneficary_id": cardBeneficiaryId,
        "amount": amount,
        "sender_cid": senderId,
      };

      debugPrint("trx_biometric_confirmation details bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardToCardTransferConfirm);

      debugPrint("response : $response");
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

  Future downloadTransactionStatement() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String ibanID = await UserDataManager().getUserIban();
      String fromDate = await UserDataManager().getFromDate();
      String toDate = await UserDataManager().getToDate();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "iban_id": ibanID,
        "from_date": fromDate,
        "to_date": toDate,
      };

      debugPrint("download transaction statement details bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.downloadTransactionStatement);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      return TransactionListModel.fromJson(jsonResponse);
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

  Future ibanlist() async {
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

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.endPointDashboardIbanlist);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return IbanlistModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future Createiban(
      {String? label, currency, iban, required int isWallet}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "label": label,
        "currency": currency,
        "iswallet": isWallet,
        "iban": iban,
      };

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.createIban);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  /*get iban currency */
  Future getIbanCurrency() async {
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

      debugPrint("iban currency bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.getIbanMultipleCurrency);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return IbanCurrencyModel.fromJson(jsonResponse);
      }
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

  Future getIbanList({required String currency}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "currency": currency,
      };

      debugPrint("iban currency bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.getIbanMultipleList);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      if (jsonResponse["status"] == 0) {
        return StatusModel.fromJson(jsonResponse);
      } else {
        return CreateIbanListModel.fromJson(jsonResponse);
      }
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

  Future getibanSumSubVerified(
      {required String currency, required String iban}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "currency": currency,
        "iban": iban,
      };

      debugPrint("iban sum sub check bodyData");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.ibanCheckSumSubVerified);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      return IbanKycCheckModel.fromJson(jsonResponse);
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

  Future swiftCountryList() async {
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

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.swiftCountry);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return SwiftAddBeneficiaryModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future swiftDepositData() async {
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

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.swiftDepositData);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return SwiftDepositModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future swiftTermsData(
      {required String type, required String deviceType}) async {
    try {
      String userId = await UserDataManager().getUserId();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "type": type,
        "device_type": deviceType,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.sdkKycUdatetc);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return StatusModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future depositAccountDetails({required String ibanId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "iban_id": ibanId,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.depositAccountDetails);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return DepositDashboardModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future getConvertCurrencyList({required String buyCurrency}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "buy_currency": buyCurrency,
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.convertCurrencyList);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return ConvertCurrencyListModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future termsPdf() async {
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

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.termsAndConditionApi);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return TermsPdfModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future cardIbanGetCustomAccountDetails() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();
      String type = await UserDataManager().getCard();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": "orderCard",
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.ibanGetCustomAccount);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return CardIbanGetCustomAccountsModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future cardTopUpIbanGetCustomAccountDetails() async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "type": "cardTopup",
      };

      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.ibanGetCustomAccount);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return CardIbanGetCustomAccountsModel.fromJson(jsonResponse);
    } on ApiException catch (e) {
      debugPrint(e.toString());
      rethrow;
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }

  Future walletTransferIbanList({required String ibanId}) async {
    try {
      String userId = await UserDataManager().getUserId();
      String token = await UserDataManager().getToken();

      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "iban_id": ibanId,
      };

      debugPrint(" 📒📒📒 bodyData 📒📒📒");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.walletTransferIbanList);

      debugPrint("Wallet Transfer Iban List : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return WalletTransferIbanListModel.fromJson(jsonResponse);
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

  Future requestForSessionDataApi({required String uniqueId}) async {
    String userId = await UserDataManager().getUserId();
    String token = await UserDataManager().getToken();

    String sessionData = await UserDataManager().getUserDeviceInfo();

    try {
      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "unique_id": uniqueId,
        "sessiondata": sessionData,
      };
      debugPrint("bodyData : ");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.codegoRequestForSessionDataApi);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      return NoResponseModel.fromJson(jsonResponse);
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

  Future updateNotificationApi({required String notificationId}) async {
    String userId = await UserDataManager().getUserId();
    String token = await UserDataManager().getToken();

    try {
      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "id": notificationId,
      };
      debugPrint("bodyData : ");
      debugPrint(bodyData.toString());
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.updateNotificationStatus);

      debugPrint("response : $response");
      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);

      return NoResponseModel.fromJson(jsonResponse);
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


  Future getNotification() async {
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

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());

      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.notificationApi);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return NotificationModel.fromJson(jsonResponse);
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


  Future getCardDesignList() async {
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

      debugPrint("allWallet bodyData");
      debugPrint(bodyData.toString());

      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.cardDesignListApi);

      debugPrint("response : $response");

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      return CardDesignListModel.fromJson(jsonResponse);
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

  // Future getCardDesignOrder({required String cardDesignOrderId}) async {
  //   try {
  //     String userId = await UserDataManager().getUserId();
  //     String token = await UserDataManager().getToken();
  //
  //     Map<String, dynamic> bodyData = {
  //       "authkey": AppConfig.authKey,
  //       "secretkey": AppConfig.secretKey,
  //       "whitelablel": AppConfig.whiteLabel,
  //       "user_id": userId,
  //       "token": token,
  //       "card_design_id": cardDesignOrderId,
  //     };
  //
  //     debugPrint("allWallet bodyData");
  //     debugPrint(bodyData.toString());
  //
  //     Response? response = await NetworkManager().callApi(
  //         method: HttpMethod.Post,
  //         body: bodyData,
  //         urlEndPoint: AppConfig.cardDesignOrderApi);
  //
  //     debugPrint("response : $response");
  //
  //     Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
  //     return CardDesignOrderModel.fromJson(jsonResponse);
  //   } on ApiException catch (e) {
  //     debugPrint(e.toString());
  //     // ignore: use_rethrow_when_possible
  //     throw (e);
  //   } catch (e) {
  //     debugPrint(e.toString());
  //     // ignore: use_rethrow_when_possible
  //     throw (e);
  //   }
  // }

}
