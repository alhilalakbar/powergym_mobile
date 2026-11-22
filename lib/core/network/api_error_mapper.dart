import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/network/api_response.dart';

AppException mapDioError(Object error) {
  if (error is AppException) return error;
  if (error is! DioException) return ApiException(error.toString());
  final request = error.requestOptions;
  final method = request.method,
      endpoint = request.uri.toString(),
      dioType = error.type.name;
  const timeouts = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.transformTimeout,
  };
  if (timeouts.contains(error.type))
    return TimeoutException.withContext(
      method: method,
      endpoint: endpoint,
      dioType: dioType,
      rootException: error.error?.toString(),
    );
  if (error.type != DioExceptionType.badResponse || error.response == null)
    return NetworkException.withContext(
      message: error.message ?? 'The request failed.',
      method: method,
      endpoint: endpoint,
      dioType: dioType,
      rootException: error.error?.toString(),
    );
  final response = error.response!, body = response.data;
  final envelope = body is Map<String, dynamic> ? _envelope(body) : null;
  final message = envelope?.message ?? _fallback(response.statusCode);
  final errors = envelope?.errors, responseBody = _bodyText(body);
  switch (response.statusCode) {
    case 401:
      return UnauthorizedException.withContext(
        message,
        errors: errors,
        method: method,
        endpoint: endpoint,
        dioType: dioType,
        responseBody: responseBody,
      );
    case 422:
      return ValidationException.withContext(
        message: message,
        errors: errors,
        method: method,
        endpoint: endpoint,
        dioType: dioType,
        responseBody: responseBody,
      );
    case 500:
      return ServerException.withContext(
        message: message,
        errors: errors,
        method: method,
        endpoint: endpoint,
        dioType: dioType,
        responseBody: responseBody,
      );
    default:
      return ApiException(
        message,
        statusCode: response.statusCode,
        errors: errors,
        method: method,
        endpoint: endpoint,
        dioType: dioType,
        responseBody: responseBody,
      );
  }
}

ApiResponse<Object?>? _envelope(Map<String, dynamic> body) {
  try {
    return ApiResponse<Object?>.fromJson(body);
  } on AppException {
    return null;
  }
}

String _fallback(int? status) => switch (status) {
  400 => 'Permintaan tidak dapat diproses.',
  401 => 'Sesi Anda telah berakhir. Silakan masuk kembali.',
  403 => 'Anda tidak memiliki izin untuk melakukan tindakan ini.',
  404 => 'Data yang diminta tidak ditemukan.',
  409 => 'Tindakan tidak dapat dilakukan pada kondisi data saat ini.',
  422 => 'Data yang dimasukkan belum valid.',
  500 => 'Server gagal memproses permintaan.',
  _ => 'Operasi tidak dapat diselesaikan. Silakan coba lagi.',
};
String? _bodyText(Object? body) {
  if (body == null) return null;
  if (body is String) return body;
  try {
    return jsonEncode(body);
  } catch (_) {
    return body.toString();
  }
}
