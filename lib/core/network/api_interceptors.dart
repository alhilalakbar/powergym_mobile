import 'package:dio/dio.dart';

import 'package:powergym_mobile/core/auth/token_storage.dart';

class BearerTokenInterceptor extends Interceptor {
  BearerTokenInterceptor(this._tokenStorage, {this.onUnauthorized});
  final TokenStorage _tokenStorage;
  final Future<void> Function()? onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readToken();
    if (token != null && token.isNotEmpty)
      options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      try {
        await onUnauthorized?.call();
      } catch (_) {
        // A failed local cleanup must not prevent Dio from forwarding the
        // original unauthorized response to the requesting caller.
      }
    }
    handler.next(err);
  }
}
