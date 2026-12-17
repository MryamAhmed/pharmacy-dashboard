// Dart imports:
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

// Project imports:
import '../../../core/constants/app_endpoints.dart';
import '../../../core/constants/request_constants.dart';
import '../../../flavors.dart';

/// Singleton HTTP client wrapping [Dio].
///
/// All HTTP calls go through this — never instantiate `Dio()` directly.
/// Auth headers are managed here via [setAuthToken]; data sources must not
/// set them manually.
class DioClientService {
  DioClientService() {
    final baseOptions = BaseOptions(
      baseUrl: Flavor.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    );
    _dio = Dio(baseOptions);
    _dio.interceptors.addAll([
      if (Flavor.enableNetworkLogger)
        PrettyDioLogger(
          requestBody: true,
          // The pharmacies response embeds full-size base64 logos (MBs of
          // text) that flood the terminal and hide every later log. This
          // logger skips that one response; the interceptor below prints it
          // instead, with long strings shortened.
          filter: (options, args) =>
              !(args.isResponse &&
                  options.path.endsWith(AppEndPoints.pharmacies)),
        ),
      // Prints the pharmacies response with long strings (base64 images)
      // shortened — see the filter on the logger above.
      if (Flavor.enableNetworkLogger)
        InterceptorsWrapper(
          onResponse: (response, handler) {
            if (response.requestOptions.path.endsWith(
              AppEndPoints.pharmacies,
            )) {
              debugPrint(
                '╔╣ Response ║ GET ║ Status: ${response.statusCode}\n'
                '${const JsonEncoder.withIndent('  ').convert(_shortenStrings(response.data))}',
              );
            }
            return handler.next(response);
          },
        ),
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers[RequestConstants.contentType] =
              RequestConstants.kApplicationJson;
          if (_authToken != null) {
            options.headers[RequestConstants.authorization] =
                '${RequestConstants.bearer} $_authToken';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          // Session expiry is handled globally here (not per-feature): any 401
          // notifies the registered [onUnauthorized] listener (wired by
          // GeneralCubit to clear the session and bounce to login).
          if (error.response?.statusCode == 401) {
            onUnauthorized?.call();
          }
          return handler.next(error);
        },
      ),
    ]);
  }

  /// Copy of [value] (decoded JSON) where every string longer than 80
  /// characters becomes `<N chars>`, so logs stay readable. Only used for
  /// logging — the real response is never modified.
  static Object? _shortenStrings(Object? value) {
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _shortenStrings(v)));
    }
    if (value is List) return value.map(_shortenStrings).toList();
    if (value is String && value.length > 80) return '<${value.length} chars>';
    return value;
  }

  late final Dio _dio;
  CancelToken _cancelToken = CancelToken();

  /// The underlying configured [Dio].
  Dio get dio => _dio;

  String? _authToken;

  /// Invoked whenever any request fails with HTTP 401. GeneralCubit registers
  /// itself here so a single place owns "session expired → log out".
  void Function()? onUnauthorized;

  void setAuthToken(String token) {
    _authToken = token;
  }

  void clearAuthToken() {
    _authToken = null;
  }

  Future<Response<dynamic>> get({
    required String url,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? data,
    Options? options,
  }) => _dio.get(
    url,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: _cancelToken,
  );

  Future<Response<dynamic>> post({
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _dio.post(
    url,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: _cancelToken,
  );

  Future<Response<dynamic>> put({
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _dio.put(
    url,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: _cancelToken,
  );

  Future<Response<dynamic>> patch({
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _dio.patch(
    url,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: _cancelToken,
  );

  Future<Response<dynamic>> delete({
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) => _dio.delete(
    url,
    data: data,
    queryParameters: queryParameters,
    options: options,
    cancelToken: _cancelToken,
  );

  void cancelAllRequests({Object? reason}) {
    _cancelToken.cancel(reason);
    // A cancelled token stays cancelled — without a fresh one every later
    // request would fail immediately.
    _cancelToken = CancelToken();
  }
}
