import 'package:logger/logger.dart';

class AppLogger {
  AppLogger._();
  static final AppLogger instance = AppLogger._();

  final Logger _log = Logger(
    printer: PrettyPrinter(
      methodCount: 1,
      errorMethodCount: 5,
      lineLength: 90,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
      colors: true,
    ),
  );

  void v(dynamic message) => _log.t(message);
  void d(dynamic message) => _log.d(message);
  void i(dynamic message) => _log.i(message);
  void w(dynamic message) => _log.w(message);
  void e(dynamic message, [Object? error, StackTrace? stackTrace]) =>
      _log.e(message, error: error, stackTrace: stackTrace);

  void httpRequest({
    required String method,
    required Uri uri,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? query,
    dynamic body,
  }) {
    _log.i(
      "→ $method $uri"
          "${headers != null ? "\nHeaders: $headers" : ""}"
          "${query != null ? "\nQuery: $query" : ""}"
          "${body != null ? "\nBody: $body" : ""}",
    );
  }

  void httpResponse({
    required String method,
    required Uri uri,
    required int? statusCode,
    required String message,
    dynamic normalized,
  }) {
    _log.i(
      "← $method $uri → $statusCode $message"
          "${normalized != null ? "\nNormalized: $normalized" : ""}",
    );
  }

  void httpError({
    required String method,
    required Uri uri,
    int? statusCode,
    dynamic data,
    String? message,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log.e(
      "✖ $method $uri"
          "${statusCode != null ? "\nStatus: $statusCode" : ""}"
          "${data != null ? "\nData: $data" : ""}"
          "${message != null ? "\nMessage: $message" : ""}",
      error: error,
      stackTrace: stackTrace,
    );
  }
}
