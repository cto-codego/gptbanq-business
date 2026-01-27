import 'dart:convert';

import 'package:gptbanqbusiness/Models/application.dart';
import 'package:gptbanqbusiness/Screens/no_network_connection/no_network_connection.dart';
import 'package:gptbanqbusiness/utils/connectionStatusSingleton.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../utils/user_data_manager.dart';
import '../widgets/toast/custom_server_toast.dart';
import 'app_config.dart';
import 'logger.dart';

enum HttpMethod { Get, Post, Put, Patch, Delete }

class NetworkManager {
  static final NetworkManager _singleton = NetworkManager._internal();

  factory NetworkManager() => _singleton;

  NetworkManager._internal();

  Dio dio = Dio();

  static bool _navigatingToLogin = false;
  bool _interceptorAdded = false;

  // 🔒 Minimal additions:
  static bool _toastLock = false;

  // Show toast once (throttle ~1.1s)
  void _showToastOnce(String title, String message) {
    if (_toastLock) return;
    _toastLock = true;

    final overlay = Application.navKey.currentState?.overlay;
    if (overlay != null) {
      CustomServerToast.showError(
        Application.navKey.currentContext ??
            Application.navKey.currentState!.context,
        title,
        message,
      );
    } else {
      debugPrint("⚠️ Skipped toast: No Overlay found.");
    }

    Future.delayed(const Duration(milliseconds: 1100))
        .then((_) => _toastLock = false);
  }

  // Debounced navigation that keeps your onGenerateRoute transitions
  void _safePushNamedAndRemoveUntil(String routeName) {
    if (_navigatingToLogin) return;
    final nav = Application.navKey.currentState;
    if (nav == null) return;

    _navigatingToLogin = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!nav.mounted) {
        _navigatingToLogin = false;
        return;
      }
      nav.pushNamedAndRemoveUntil(routeName, (route) => false);
      Future.delayed(const Duration(milliseconds: 500))
          .then((_) => _navigatingToLogin = false);
    });
  }

  void setDioOptions() {
    dio.options.contentType = Headers.jsonContentType;
    dio.options.headers = {'User-Agent': AppConfig.userAgent};

    if (!_interceptorAdded) {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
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
            final data = response.data;
            if (_handleStatusResponse(data, response.statusCode)) {
              handler.reject(
                DioException(
                  requestOptions: response.requestOptions,
                  response: response,
                  type: DioExceptionType.badResponse,
                  error: 'Session or authorization issue',
                ),
              );
              return;
            }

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
    bool userBaseUrl2 = false,
  }) async {
    setDioOptions();

    if (customUserAgent != null) {
      dio.options.headers['User-Agent'] = customUserAgent;
    }

    var requestURL =
        (userBaseUrl2 == false ? AppConfig.baseUrl : AppConfig.subBaseUrl2) +
            urlEndPoint;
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
      case 450:
        return 'Session Refresh Required';
      case 455:
        return 'Session Expired (Logout)';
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

  // 🔹 Checks both status code & payload-based session cases
  bool _handleStatusResponse(dynamic data, int? httpStatus) {
    if (data is String) {
      try {
        data = jsonDecode(data);
      } catch (_) {
        return false;
      }
    }

    if (data is Map) {
      final status = data['status'];
      final message =
          (data['message'] ?? data['text'] ?? 'Your session has expired.')
              .toString()
              .trim();

      if (status == 450) {
        _reloadFromSplash(message: message);
        return true;
      } else if (status == 455) {
        _logoutAndClearAll(message: message);
        return true;
      } else if (status == 0 && message.isNotEmpty) {
        final msg = message.toLowerCase();
        if (msg.contains('unauthorized access') ||
            msg.contains('unaurhorized access')) {
          _handleUnauthorizedAccess(message: message);
          return true;
        }
      }
    }

    // handle direct HTTP statuses too
    if (httpStatus == 450) {
      _reloadFromSplash(
          message: "Your session is being refreshed. Please wait...");
      return true;
    } else if (httpStatus == 455 || httpStatus == 401) {
      _logoutAndClearAll(
          message: "Your session has expired. Please log in again.");
      return true;
    }

    return false;
  }

  // 🔹 Unauthorized Access → clear all & redirect
  void _handleUnauthorizedAccess({required String message}) async {
    debugPrint("⚠️ Unauthorized access detected → clearing all secure data...");
    await UserDataManager().clearUserSessionData();

    // ✅ Minimal change: throttled toast + named route with transitions
    _showToastOnce("Unauthorized!", message);
    _safePushNamedAndRemoveUntil('welcomeScreen');
  }

  // 🔹 Handle 450 – Reload app
  void _reloadFromSplash({String? message}) {
    debugPrint("🔄 Session refresh triggered (450)");

    // ✅ Minimal change: throttled toast + named route with transitions
    _showToastOnce("Sorry!", message ?? "Your session is being refreshed.");
    _safePushNamedAndRemoveUntil('/'); // SplashScreen in your router
  }

  // 🔹 Handle 455 – Logout completely
  void _logoutAndClearAll({String? message}) async {
    try {
      debugPrint("🚪 Logging out user (455) and clearing secure data...");
      await UserDataManager().clearUserSessionData();

      // ✅ Minimal change: throttled toast + named route with transitions
      _showToastOnce(
        "Sorry!",
        message ?? "Your session has expired. Please log in again.",
      );
      _safePushNamedAndRemoveUntil('welcomeScreen');
    } catch (e) {
      debugPrint("❌ Error during logout cleanup: $e");
    }
  }
}
