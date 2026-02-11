import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telecom_app/core/constants/api_endpoints.dart';

class AuthInterceptor extends QueuedInterceptor {
  final SharedPreferences _prefs;
  Dio? _tokenDio;

  AuthInterceptor({required SharedPreferences prefs}) : _prefs = prefs;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  String? get accessToken => _prefs.getString(_accessTokenKey);
  String? get refreshToken => _prefs.getString(_refreshTokenKey);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _prefs.setString(_accessTokenKey, accessToken);
    await _prefs.setString(_refreshTokenKey, refreshToken);
  }

  Future<void> clearTokens() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
  }

  bool get isAuthenticated => accessToken != null;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = accessToken;
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // Don't retry refresh or login requests
    final path = err.requestOptions.path;
    if (path == ApiEndpoints.refresh || path == ApiEndpoints.login) {
      return handler.next(err);
    }

    final token = refreshToken;
    if (token == null) {
      return handler.next(err);
    }

    try {
      _tokenDio ??= Dio(BaseOptions(
        baseUrl: err.requestOptions.baseUrl,
        headers: {'Content-Type': 'application/json'},
      ));

      final response = await _tokenDio!.post(
        ApiEndpoints.refresh,
        data: {'refresh_token': token},
      );

      final newAccessToken = response.data['access_token'] as String;
      final newRefreshToken = response.data['refresh_token'] as String;
      await saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      // Retry original request
      final opts = err.requestOptions;
      opts.headers['Authorization'] = 'Bearer $newAccessToken';

      final retryResponse = await _tokenDio!.fetch(opts);
      return handler.resolve(retryResponse);
    } on DioException catch (e) {
      debugPrint('Token refresh failed: $e');
      await clearTokens();
      return handler.next(err);
    }
  }
}
