import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_config.dart';

/// Thrown when the refresh token itself is invalid/expired — callers should
/// treat this as "the user must log in again".
class SessionExpiredException implements Exception {}

/// Dio-based HTTP client that attaches the access token to every request and
/// transparently refreshes it on a 401, retrying the original request once.
class ApiClient {
  ApiClient({required TokenStorage tokenStorage, required this.onSessionExpired})
      : _tokenStorage = tokenStorage,
        dio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl)) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.readAccessToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final isAuthEndpoint = error.requestOptions.path.contains('/auth/');
          if (error.response?.statusCode == 401 && !isAuthEndpoint) {
            try {
              final retried = await _retryWithRefreshedToken(error.requestOptions);
              return handler.resolve(retried);
            } catch (_) {
              await _tokenStorage.clear();
              onSessionExpired();
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio dio;
  final TokenStorage _tokenStorage;
  final void Function() onSessionExpired;

  Completer<void>? _refreshInFlight;

  Future<Response<dynamic>> _retryWithRefreshedToken(RequestOptions options) async {
    await _refreshAccessToken();
    final newToken = await _tokenStorage.readAccessToken();
    final newOptions = options.copyWith(
      headers: {...options.headers, 'Authorization': 'Bearer $newToken'},
    );
    return dio.fetch(newOptions);
  }

  Future<void> _refreshAccessToken() async {
    if (_refreshInFlight != null) {
      return _refreshInFlight!.future;
    }
    final completer = Completer<void>();
    _refreshInFlight = completer;
    try {
      final refreshToken = await _tokenStorage.readRefreshToken();
      if (refreshToken == null) throw SessionExpiredException();

      final response = await Dio(BaseOptions(baseUrl: ApiConfig.baseUrl)).post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );
      await _tokenStorage.saveTokens(
        accessToken: response.data['access_token'] as String,
        refreshToken: response.data['refresh_token'] as String,
      );
      completer.complete();
    } catch (e) {
      completer.completeError(SessionExpiredException());
      rethrow;
    } finally {
      _refreshInFlight = null;
    }
  }
}
