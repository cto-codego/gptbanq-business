import 'dart:convert';
import 'dart:io';

import 'package:gptbanqbusiness/Models/status_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/create_ticket_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/support_ticket_chat_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/support_ticket_list_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/ticket_categories_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/ticket_message_list_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/ticket_message_send_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/user_get_ticket_token_model.dart';
import 'package:gptbanqbusiness/Screens/support_ticket/model/user_metadata_model.dart';
import 'package:gptbanqbusiness/networking/network_manager.dart';
import 'package:gptbanqbusiness/networking/network_manager_ticket_section.dart';
import 'package:gptbanqbusiness/utils/api_exception.dart';
import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';

import '../../../networking/app_config.dart';
import '../model/ticket_details_model.dart';
import '../model/ticket_list_model.dart';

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

  //user open ticket section

  Future userTicketGetTokenApi() async {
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
          urlEndPoint: AppConfig.userGetTicketTokenApi);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      debugPrint("support ticket: $response");

      return UserGetTicketTokenModel.fromJson(jsonResponse);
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

  Future userMetaDataApi() async {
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
          urlEndPoint: AppConfig.getUserMetaDataApi);

      Map<String, dynamic> jsonResponse = jsonDecode(response!.data);
      debugPrint("support ticket: $response");

      final metdata = jsonResponse["metdata"];
      if (metdata != null) {
        await UserDataManager().userMetaDataSave(jsonEncode(metdata));
      }

      return UserMetaDataModel.fromJson(jsonResponse);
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

  Future<dynamic> getTicketCategoriesApi() async {
    try {
      Response? response = await NetworkManager().callTicketApi(
        method: HttpMethod.Get,
        urlEndPoint: AppConfig.ticketCategoriesApi, // 'tickets/categories'
      );

      final data = response?.data;

      // ✅ Dio response data sometimes already Map, sometimes String
      final jsonResponse = (data is String)
          ? jsonDecode(data)
          : (data is Map ? data : {'raw': data});

      debugPrint("ticket categories: $jsonResponse");
      return TicketCategoriesModel.fromJson(jsonResponse);
    } catch (e) {
      debugPrint("getTicketCategoriesApi error: $e");
      rethrow;
    }
  }

  Future<dynamic> getTicketListApi() async {
    try {
      Response? response = await NetworkManager().callTicketApi(
        method: HttpMethod.Get,
        urlEndPoint: AppConfig.ticketListApi, // 'tickets/categories'
      );

      final data = response?.data;

      // ✅ Dio response data sometimes already Map, sometimes String
      final jsonResponse = (data is String)
          ? jsonDecode(data)
          : (data is Map ? data : {'raw': data});

      debugPrint("ticket categories: $jsonResponse");
      return TicketListModel.fromJson(jsonResponse);
    } catch (e) {
      debugPrint("getTicketCategoriesApi error: $e");
      rethrow;
    }
  }

  Future<dynamic> ticketDetailsApi({required String ticketId}) async {
    try {
      Response? response = await NetworkManager().callTicketApi(
        method: HttpMethod.Get,
        urlEndPoint: "${AppConfig.ticketDetailsApi}/$ticketId", // 'tickerId",
      );

      final data = response?.data;

      // ✅ Dio response data sometimes already Map, sometimes String
      final jsonResponse = (data is String)
          ? jsonDecode(data)
          : (data is Map ? data : {'raw': data});

      debugPrint("ticket categories: $jsonResponse");
      return TicketDetailsModel.fromJson(jsonResponse);
    } catch (e) {
      debugPrint("getTicketCategoriesApi error: $e");
      rethrow;
    }
  }

  Future<dynamic> ticketMessageApi({required String ticketId}) async {
    try {
      Response? response = await NetworkManager().callTicketApi(
        method: HttpMethod.Get,
        urlEndPoint:
            "${AppConfig.ticketMessageList}/$ticketId/messages", // 'tickerId",
      );

      final data = response?.data;

      // ✅ Dio response data sometimes already Map, sometimes String
      final jsonResponse = (data is String)
          ? jsonDecode(data)
          : (data is Map ? data : {'raw': data});

      debugPrint("ticket categories: $jsonResponse");
      return TicketMessageListModel.fromJson(jsonResponse);
    } catch (e) {
      debugPrint("getTicketCategoriesApi error: $e");
      rethrow;
    }
  }

  Future<dynamic> userTicketSendMessageApi({
    required String ticketId,
    required String message,
    List<File> files = const [],
  }) async {
    try {
      final formData = FormData();

      formData.fields.add(MapEntry('message', message));

      for (final f in files) {
        if (!await f.exists()) continue;
        final fileName = f.path.split('/').last;

        formData.files.add(
          MapEntry(
            'files', // ✅ Postman: key = files
            await MultipartFile.fromFile(f.path, filename: fileName),
          ),
        );
      }

      // ✅ debug print like createTicket
      await debugPrintCreateTicketFormData(formData, originalFiles: files);

      final Response? response = await NetworkManager().callTicketApi(
        method: HttpMethod.Post,
        urlEndPoint: "${AppConfig.ticketSendMessageApi}/$ticketId/message",
        formData: formData,
        isMedia: true,
      );

      final data = response?.data;
      final jsonResponse = (data is String)
          ? jsonDecode(data)
          : (data is Map ? data : {'raw': data});

      debugPrint("send message: $jsonResponse");
      return TicketMessageSendModel.fromJson(jsonResponse);
    } catch (e) {
      debugPrint("userTicketSendMessageApi error: $e");
      rethrow;
    }
  }


  Future<dynamic> createTicketApi({
    required String subject,
    required String categoryId,
    required String priority,
    required String message,
    List<File> files = const [],
  }) async {
    try {
      // ✅ metadata string from secure storage (already JSON string)
      final metaDataStr =
          await UserDataManager().getUserMetaData(); // "" or "{...}"

      final formData = FormData();

      formData.fields.addAll([
        MapEntry('subject', subject),
        MapEntry('category_id', categoryId.toString()),
        MapEntry('priority', priority),
        MapEntry('message', message),

        // ✅ Postman: metadata is TEXT (JSON string)
        if (metaDataStr.trim().isNotEmpty)
          MapEntry('metadata', metaDataStr.trim()),
      ]);

      // ✅ files (multiple)
      for (final f in files) {
        if (!await f.exists()) continue;

        final fileName = f.path.split('/').last;
        formData.files.add(
          MapEntry(
            'files', // if backend needs files[] then change to 'files[]'
            await MultipartFile.fromFile(
              f.path,
              filename: fileName,
            ),
          ),
        );
      }
      await debugPrintCreateTicketFormData(formData, originalFiles: files);

      Response? response = await NetworkManager().callTicketApi(
        method: HttpMethod.Post,
        urlEndPoint: AppConfig.createTicketApi, // e.g. 'tickets'
        formData: formData,
        isMedia: true,
      );

      final data = response?.data;

      final jsonResponse = (data is String)
          ? jsonDecode(data)
          : (data is Map ? data : {'raw': data});

      debugPrint("create ticket: $jsonResponse");
      return CreateTicketModel.fromJson(jsonResponse);
    } catch (e) {
      debugPrint("createTicketApi error: $e");
      rethrow;
    }
  }

  Future<void> debugPrintCreateTicketFormData(
    FormData fd, {
    List<File> originalFiles = const [],
  }) async {
    debugPrint("━━━━━━━━━━━━ CREATE TICKET FormData ━━━━━━━━━━━━");

    // Fields
    for (final f in fd.fields) {
      final v = f.value;
      // metadata বড় হলে truncate করে দেখাবে
      final shown = (v.length > 250) ? "${v.substring(0, 250)}..." : v;
      debugPrint("🧾 FIELD ${f.key} = $shown");
    }

    // Files (FormData side)
    for (final entry in fd.files) {
      final mf = entry.value; // MultipartFile
      debugPrint(
        "📎 FILE field=${entry.key}, filename=${mf.filename}, contentType=${mf.contentType}",
      );
    }

    // Files (real file size)
    for (final file in originalFiles) {
      try {
        final exists = await file.exists();
        final size = exists ? await file.length() : 0;
        debugPrint(
            "📦 LOCAL FILE: ${file.path} | exists=$exists | size=$size bytes");
      } catch (e) {
        debugPrint("❌ LOCAL FILE read error: ${file.path} -> $e");
      }
    }

    debugPrint("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
  }
}
