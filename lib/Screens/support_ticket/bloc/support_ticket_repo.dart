import 'dart:convert';
import 'dart:io';

import 'package:gptbanqbusiness/Models/status_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/support_ticket_chat_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/support_ticket_list_model.dart';
import 'package:gptbanqbusiness/networking/network_manager.dart';
import 'package:gptbanqbusiness/utils/api_exception.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../../networking/app_config.dart';

class SupportTicketRepo {
  Future supportTicketListApi() async {
    String userId = await UserDataManager().getUserId();
    String token = await UserDataManager().getToken();

    try {
      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
      };

      debugPrint("Support ticket list: $bodyData");
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.supportTicketDataListApi);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      debugPrint("support ticket: $response");

      return SupportTicketListModel.fromJson(jsonResponse);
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

  Future supportTicketChatDetailsApi({required String tId}) async {
    String userId = await UserDataManager().getUserId();
    String token = await UserDataManager().getToken();

    try {
      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "tid": tId,
      };

      debugPrint("Support ticket list: $bodyData");
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.supportTicketChatDetailsApi);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      debugPrint("support ticket: $response");

      return SupportTicketChatModel.fromJson(jsonResponse);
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

  Future supportTicketSendMessageApi(
      {required String tId, required String message}) async {
    String userId = await UserDataManager().getUserId();
    String token = await UserDataManager().getToken();

    try {
      Map<String, dynamic> bodyData = {
        "authkey": AppConfig.authKey,
        "secretkey": AppConfig.secretKey,
        "whitelablel": AppConfig.whiteLabel,
        "user_id": userId,
        "token": token,
        "tid": tId,
        "message": message,
      };

      debugPrint("Support ticket list: $bodyData");
      Response? response = await NetworkManager().callApi(
          method: HttpMethod.Post,
          body: bodyData,
          urlEndPoint: AppConfig.supportTicketSendMessageApi);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      debugPrint("support ticket: $response");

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

  Future<StatusModel> supportTicketSendFileApi({
    required String tId,
    required File file,
  }) async {
    if (!await file.exists()) {
      throw ArgumentError('File not found: ${file.path}');
    }

    final userId = await UserDataManager().getUserId();
    final token = await UserDataManager().getToken();

    final requestUrl =
        "${AppConfig.baseUrl}${AppConfig.supportTicketSendFileApi}";
    debugPrint("Request URL: $requestUrl");

    var request = http.MultipartRequest('POST', Uri.parse(requestUrl));

    // Add headers
    request.headers.addAll({
      'User-Agent': AppConfig.userAgent,
    });

    // Add fields
    request.fields.addAll({
      'authkey': AppConfig.authKey,
      'secretkey': AppConfig.secretKey,
      'whitelablel': AppConfig.whiteLabel,
      'user_id': userId,
      'token': token,
      'tid': tId,
    });

    // Detect MIME
    final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';

    if (mimeType == 'application/pdf') {
      // PDF
      var pdfFile = await http.MultipartFile.fromPath(
        'chat_file',
        file.path,
        contentType: MediaType('application', 'pdf'),
      );
      request.files.add(pdfFile);
      debugPrint("chat_file (pdf): ${pdfFile.filename}");
    } else {
      // Image or other
      final mimeSplit = mimeType.split('/');
      var imageFile = await http.MultipartFile.fromPath(
        'chat_file',
        file.path,
        contentType: MediaType(mimeSplit[0], mimeSplit[1]),
      );
      request.files.add(imageFile);
      debugPrint("chat_file (image): ${imageFile.filename}");
    }

    try {
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final jsonResponse = jsonDecode(responseBody);
        return StatusModel.fromJson(jsonResponse);
      } else {
        throw Exception("Upload failed: ${response.reasonPhrase}");
      }
    } catch (e) {
      debugPrint(e.toString());
      rethrow;
    }
  }
}
