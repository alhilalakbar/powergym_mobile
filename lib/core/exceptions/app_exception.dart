import 'dart:convert';

sealed class AppException implements Exception {
  const AppException(
    this.message, {
    this.statusCode,
    this.errors,
    this.method,
    this.endpoint,
    this.dioType,
    this.errorCode,
    this.responseBody,
    this.rootException,
  });

  final String message;
  final int? statusCode;
  final Object? errors;
  final String? method,
      endpoint,
      dioType,
      errorCode,
      responseBody,
      rootException;

  String get userMessage {
    if (statusCode == 401)
      return _safe('Sesi Anda telah berakhir. Silakan masuk kembali.');
    if (statusCode == 403)
      return _safe('Anda tidak memiliki izin untuk melakukan tindakan ini.');
    if (statusCode == 404) return _safe('Data yang diminta tidak ditemukan.');
    if (statusCode == 409)
      return _safe(
        'Tindakan tidak dapat dilakukan pada kondisi data saat ini.',
      );
    if (statusCode == 422) return _safe('Data yang dimasukkan belum valid.');
    if (statusCode == 500) return 'Server gagal memproses permintaan.';
    if (dioType != null)
      return 'Koneksi ke server bermasalah. Periksa jaringan lalu coba lagi.';
    return _safe('Operasi tidak dapat diselesaikan. Silakan coba lagi.');
  }

  String get debugDetails => [
    ...?statusCode == null ? null : ['HTTP $statusCode'],
    ...?method == null ? null : [method!],
    ...?endpoint == null ? null : [endpoint!],
    message,
    ...?errors == null ? null : ['errors=${_safeValue(errors)}'],
    ...?rootException == null ? null : ['root=$rootException'],
  ].join(' — ');

  String _safe(String fallback) {
    final value = message.trim();
    return value.isEmpty || value.contains('Exception') ? fallback : value;
  }

  @override
  String toString() => message;
}

class ApiException extends AppException {
  const ApiException(
    super.message, {
    super.statusCode,
    super.errors,
    super.method,
    super.endpoint,
    super.dioType,
    super.errorCode,
    super.responseBody,
    super.rootException,
  });
}

class TimeoutException extends AppException {
  const TimeoutException.withContext({
    String message = 'The request timed out.',
    super.method,
    super.endpoint,
    super.dioType,
    super.errorCode,
    super.rootException,
  }) : super(message);
}

class NetworkException extends AppException {
  const NetworkException.withContext({
    String message = 'The server could not be reached.',
    super.method,
    super.endpoint,
    super.dioType,
    super.errorCode,
    super.rootException,
  }) : super(message);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException.withContext(
    super.message, {
    super.errors,
    super.method,
    super.endpoint,
    super.dioType,
    super.errorCode,
    super.responseBody,
    super.rootException,
  }) : super(statusCode: 401);
}

class ValidationException extends AppException {
  const ValidationException.withContext({
    String message = 'The submitted data is invalid.',
    super.errors,
    super.method,
    super.endpoint,
    super.dioType,
    super.errorCode,
    super.responseBody,
    super.rootException,
  }) : super(message, statusCode: 422);
}

class ServerException extends AppException {
  const ServerException.withContext({
    String message = 'The server could not process the request.',
    super.errors,
    super.method,
    super.endpoint,
    super.dioType,
    super.errorCode,
    super.responseBody,
    super.rootException,
  }) : super(message, statusCode: 500);
}

class MalformedResponseException extends AppException {
  const MalformedResponseException([
    super.message = 'The server returned an invalid response.',
  ]);
}

String describeException(Object error) => error is AppException
    ? error.userMessage
    : 'Operasi tidak dapat diselesaikan. Silakan coba lagi.';

String formatValidationErrors(Object? errors) {
  if (errors is! Map) return '';
  return errors.values
      .expand<String>((value) {
        if (value is Iterable) return value.whereType<String>();
        return value is String ? [value] : const <String>[];
      })
      .join('\n');
}

String _safeValue(Object? value) {
  try {
    return jsonEncode(value);
  } catch (_) {
    return value.toString();
  }
}
