import 'package:gptbanqbusiness/utils/user_data_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'network_manager.dart'; // NetworkManager + HttpMethod

extension TicketApiSection on NetworkManager {
  String _joinUrl(String base, String path) {
    final b = base.trim().replaceAll(RegExp(r'/+$'), '');
    final p = path.trim().replaceAll(RegExp(r'^/+'), '');
    return '$b/$p';
  }

  /// If saved ticketApiUrl is `https://domain.com/api` -> ok
  /// If saved ticketApiUrl is `https://domain.com` -> add `/api`
  String _ensureApiBase(String base) {
    final b = base.trim().replaceAll(RegExp(r'/+$'), '');
    if (b.endsWith('/api') || b.contains('/api/')) return b;
    return _joinUrl(b, 'api');
  }

  /// ✅ Ticket API call (dynamic base url + x-tenant-host + bearer token)
  Future<Response?> callTicketApi({
    required HttpMethod method,
    required String urlEndPoint, // e.g. 'tickets/categories'
    Map<String, dynamic>? queryParameters,
    Options? options,
    Map<String, dynamic>? body,
    FormData? formData,
    bool isMedia = false,

    // optional override
    String? overrideBaseUrl,
    String? overrideTenant,
    String? overrideToken,
  }) async {
    // ✅ reuse existing interceptors/logging from old NetworkManager
    setDioOptions();

    final savedBase = overrideBaseUrl?.trim().isNotEmpty == true
        ? overrideBaseUrl!.trim()
        : (await UserDataManager().getTicketApiUrl()).trim();

    final base = _ensureApiBase(savedBase);

    final tenant = overrideTenant?.trim().isNotEmpty == true
        ? overrideTenant!.trim()
        : (await UserDataManager().getTenant()).trim();

    final token = overrideToken?.trim().isNotEmpty == true
        ? overrideToken!.trim()
        : (await UserDataManager().getUserTicketToken()).trim();

    if (base.isEmpty) {
      return Response(
        requestOptions: RequestOptions(path: urlEndPoint),
        statusCode: 0,
        data: {'message': 'Ticket base url missing (ticketApiUrl not saved)'},
      );
    }

    final requestURL = _joinUrl(base, urlEndPoint);
    debugPrint("🎫 Ticket Request URL: $requestURL");

    // ✅ merge headers (match Postman)
    final opt = options ?? Options();
    opt.headers = {
      ...?opt.headers,
      if (tenant.isNotEmpty) 'x-tenant-host': tenant, // ✅ required
      if (token.isNotEmpty) 'Authorization': 'Bearer $token', // ✅ if required
      'Accept': 'application/json',
    };

    try {
      Response resp;
      switch (method) {
        case HttpMethod.Get:
          resp = await dio.get(
            requestURL,
            queryParameters: queryParameters,
            options: opt,
          );
          break;

        case HttpMethod.Post:
          resp = await dio.post(
            requestURL,
            queryParameters: queryParameters,
            options: opt,
            data: isMedia ? formData : body,
          );
          break;

        case HttpMethod.Put:
          resp = await dio.put(
            requestURL,
            queryParameters: queryParameters,
            options: opt,
            data: isMedia ? formData : body,
          );
          break;

        case HttpMethod.Patch:
          resp = await dio.patch(
            requestURL,
            queryParameters: queryParameters,
            options: opt,
            data: isMedia ? formData : body,
          );
          break;

        case HttpMethod.Delete:
          resp = await dio.delete(
            requestURL,
            queryParameters: queryParameters,
            options: opt,
          );
          break;
      }

      return resp;
    } on DioException catch (e) {
      return Response(
        requestOptions: e.requestOptions,
        statusCode: e.response?.statusCode ?? 0,
        data: e.response?.data ??
            {'message': e.message ?? 'Ticket request error'},
      );
    }
  }
}
