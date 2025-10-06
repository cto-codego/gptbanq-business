import 'dart:convert';

import 'package:gptbanqbusiness/Models/application.dart';
import 'package:gptbanqbusiness/Screens/no_network_connection/no_network_connection.dart';
import 'package:gptbanqbusiness/utils/connectionStatusSingleton.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../Screens/Splash_screen/Welcom_screen.dart';
import 'app_config.dart';
import 'logger.dart';

enum HttpMethod { Get, Post, Put, Patch, Delete }

class NetworkManager {
  static final NetworkManager _singleton = NetworkManager._internal();

  factory NetworkManager() {
    return _singleton;
  }

  NetworkManager._internal();

  Dio dio = Dio();

  static bool _navigatingToLogin = false;
  bool _interceptorAdded = false;

  void setDioOptions() {
    dio.options.contentType = Headers.jsonContentType;
    dio.options.headers = {
      'User-Agent': AppConfig.userAgent,
    };

    if (!_interceptorAdded) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            // log request
            AppLogger.instance.httpRequest(
              method: options.method,
              uri: options.uri,
              headers: Map<String, dynamic>.from(options.headers),
              query: options.queryParameters,
              body: options.data,
            );
            handler.next(options);
          },
          onResponse: (response, handler) {
            // 401 via payload or status
            if (_isUnauthorizedPayload(response.data) ||
                response.statusCode == 401) {
              _redirectToLogin();
              handler.reject(
                DioException(
                  requestOptions: response.requestOptions,
                  response: response,
                  type: DioExceptionType.badResponse,
                  error: 'Unauthorized',
                ),
              );
              return;
            }

            // log response (status + human label)
            final code = response.statusCode ?? 0;
            AppLogger.instance.httpResponse(
              method: response.requestOptions.method,
              uri: response.requestOptions.uri,
              statusCode: code,
              message: _statusLabel(code),
              normalized: {
                'status': code,
                'label': _statusLabel(code),
                'raw': response.data,
              },
            );

            handler.next(response);
          },
          onError: (error, handler) {
            // log error
            AppLogger.instance.httpError(
              method: error.requestOptions.method,
              uri: error.requestOptions.uri,
              statusCode: error.response?.statusCode,
              data: error.response?.data,
              message: error.message,
              error: error,
              stackTrace: error.stackTrace,
            );
            handler.next(error);
          },
        ),
      );
      _interceptorAdded = true;
    }
  }

  Future<Response?> callApi({
    required HttpMethod method,
    required String urlEndPoint,
    Map<String, dynamic>? queryParameters,
    Options? options,
    Map<String, dynamic>? body,
    FormData? formData,
    bool isMedia = false,
    String? customUserAgent,
  }) async {
    setDioOptions();

    if (customUserAgent != null) {
      dio.options.headers['User-Agent'] = customUserAgent;
    }

    var requestURL = AppConfig.baseUrl + urlEndPoint;
    debugPrint("Request URL: $requestURL");

    if (await ConnectionStatusSingleton.getInstance().isConnectedToInternet()) {
      try {
        Response resp;
        switch (method) {
          case HttpMethod.Get:
            resp = await dio.get(
              requestURL,
              queryParameters: queryParameters,
              options: options,
            );
            break;
          case HttpMethod.Post:
            resp = await dio.post(
              requestURL,
              queryParameters: queryParameters,
              options: options,
              data: isMedia ? formData : body,
            );
            break;
          case HttpMethod.Put:
            resp = await dio.put(
              requestURL,
              queryParameters: queryParameters,
              options: options,
              data: formData,
            );
            break;
          case HttpMethod.Patch:
            resp = await dio.patch(
              requestURL,
              queryParameters: queryParameters,
              options: options,
              data: formData,
            );
            break;
          case HttpMethod.Delete:
            resp = await dio.delete(
              requestURL,
              options: options,
            );
            break;
        }

        // extra status log at call-site boundary
        final code = resp.statusCode ?? 0;
        AppLogger.instance.i(
          "API ${resp.requestOptions.method} ${resp.requestOptions.uri} → $code ${_statusLabel(code)}",
        );

        return resp;
      } on DioException catch (error) {
        final resp = error.response;
        final data =
            resp?.data ?? {'message': error.message ?? 'Request error'};
        final fallback = Response(
          data: data,
          statusCode: resp?.statusCode ?? 0,
          requestOptions:
          resp?.requestOptions ?? RequestOptions(path: requestURL),
        );

        // log the mapped status for fallback too
        final code = fallback.statusCode ?? 0;
        AppLogger.instance.w(
          "API ${fallback.requestOptions.method} ${fallback.requestOptions.uri} → $code ${_statusLabel(code)}",
        );

        return fallback;
      }
    } else {
      debugPrint("No internet connection.");
      Application.navKey.currentState!.push(
        MaterialPageRoute(builder: (context) => NoNetworkConnectionScreen()),
      );
      final offline = Response(
        requestOptions: RequestOptions(path: requestURL),
        statusCode: 0,
        data: {'message': 'No internet connection'},
      );

      AppLogger.instance.httpResponse(
        method: 'GET',
        uri: Uri.parse(requestURL),
        statusCode: 0,
        message: _statusLabel(0),
        normalized: offline.data,
      );

      return offline;
    }
  }

  // ---- Helpers ----

  String _statusLabel(int code) {
    switch (code) {
      case 200:
        return 'OK';
      case 201:
        return 'Created';
      case 204:
        return 'No Content';
      case 400:
        return 'Bad Request';
      case 401:
        return 'Unauthorized';
      case 403:
        return 'Forbidden';
      case 404:
        return 'Not Found';
      case 409:
        return 'Conflict';
      case 422:
        return 'Unprocessable Entity';
      case 500:
        return 'Internal Server Error';
      case 502:
        return 'Bad Gateway';
      case 503:
        return 'Service Unavailable';
      case 504:
        return 'Gateway Timeout';
      case 0:
        return 'Network error';
      default:
        return 'Request failed';
    }
  }

  bool _isUnauthorizedPayload(dynamic data) {
    if (data is String) {
      try {
        data = jsonDecode(data);
      } catch (_) {
        return false;
      }
    }
    if (data is Map) {
      final status = data['status'];
      final msg = (data['text'] ?? data['message'])?.toString().toLowerCase();
      if (status == 0 && msg != null) {
        return msg.contains('unauthorized access') ||
            msg.contains('unaurhorized access');
      }
    }
    return false;
  }

  void _redirectToLogin() {
    if (_navigatingToLogin) return;
    _navigatingToLogin = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = Application.navKey.currentState;
      if (nav == null) {
        _navigatingToLogin = false;
        return;
      }
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => WelcomeScreen()),
            (route) => false,
      );
      _navigatingToLogin = false;
    });
  }
}
