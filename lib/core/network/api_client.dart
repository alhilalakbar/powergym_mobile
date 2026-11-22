import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:powergym_mobile/core/exceptions/app_exception.dart';
import 'package:powergym_mobile/core/network/api_error_mapper.dart';
import 'package:powergym_mobile/core/network/api_response.dart';

class ApiClient {
  const ApiClient(this._dio);
  final Dio _dio;

  Future<ApiDiagnosticResponse> getDiagnostic(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final stopwatch = Stopwatch()..start();
    final normalizedPath = _path(path);
    try {
      final response = await _dio.get(
        normalizedPath,
        queryParameters: queryParameters,
      );
      stopwatch.stop();
      return ApiDiagnosticResponse(
        statusCode: response.statusCode,
        path: normalizedPath,
        queryParameters: queryParameters ?? const {},
        body: response.data,
        duration: stopwatch.elapsed,
      );
    } on DioException catch (error) {
      stopwatch.stop();
      return ApiDiagnosticResponse(
        statusCode: error.response?.statusCode,
        path: normalizedPath,
        queryParameters: queryParameters ?? const {},
        body: error.response?.data,
        duration: stopwatch.elapsed,
        error: error.message ?? error.type.name,
      );
    }
  }

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(Object?)? decoder,
  }) => _request(
    () => _dio.get(_path(path), queryParameters: queryParameters),
    decoder: decoder,
  );
  Future<ApiResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(Object?)? decoder,
  }) => _request(
    () => _dio.post(
      _path(path),
      data: data,
      queryParameters: queryParameters,
      options: Options(headers: headers),
    ),
    decoder: decoder,
  );
  Future<ApiResponse<T>> put<T>(
    String path, {
    Object? data,
    T Function(Object?)? decoder,
  }) => _request(() => _dio.put(_path(path), data: data), decoder: decoder);
  Future<ApiResponse<T>> patch<T>(
    String path, {
    Object? data,
    T Function(Object?)? decoder,
  }) => _request(() => _dio.patch(_path(path), data: data), decoder: decoder);
  Future<ApiResponse<T>> delete<T>(
    String path, {
    Object? data,
    T Function(Object?)? decoder,
  }) => _request(() => _dio.delete(_path(path), data: data), decoder: decoder);

  Future<ApiResponse<T>> postMultipart<T>(
    String path, {
    required String field,
    required String filePath,
    Map<String, dynamic>? fields,
    T Function(Object?)? decoder,
  }) {
    final form = FormData.fromMap({
      ...?fields,
      field: MultipartFile.fromFileSync(filePath),
    });
    return post<T>(path, data: form, decoder: decoder);
  }

  Future<Uint8List> getBinary(String path) async {
    try {
      final response = await _dio.get<List<int>>(
        _path(path),
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data ?? const []);
    } on DioException catch (error) {
      throw mapDioError(error);
    }
  }

  Future<ApiResponse<T>> _request<T>(
    Future<Response<dynamic>> Function() request, {
    T Function(Object?)? decoder,
  }) async {
    try {
      return ApiResponse<T>.fromJson((await request()).data, decoder: decoder);
    } on AppException {
      rethrow;
    } on DioException catch (error) {
      throw mapDioError(error);
    } on FormatException catch (error) {
      throw MalformedResponseException(error.message);
    }
  }

  String _path(String path) => path.trim().replaceFirst(RegExp(r'^/+'), '');
}

class ApiDiagnosticResponse {
  const ApiDiagnosticResponse({
    required this.statusCode,
    required this.path,
    required this.queryParameters,
    required this.body,
    required this.duration,
    this.error,
  });

  final int? statusCode;
  final String path;
  final Map<String, dynamic> queryParameters;
  final Object? body;
  final Duration duration;
  final String? error;

  bool get isSuccess =>
      statusCode != null && statusCode! >= 200 && statusCode! < 300;
}
