import 'dart:convert';

import 'package:dio/dio.dart';

import 'api_configuration.dart';
import 'api_exception.dart';
import 'api_response.dart';

/// Explicitly constructed by future composition code; never starts in Preview.
final class ApiClient {
  ApiClient({
    required ApiConfiguration configuration,
    HttpClientAdapter? adapter,
    List<Interceptor> interceptors = const [],
    List<Interceptor> Function(Dio transport)? interceptorFactory,
  }) : _configuration = configuration,
       _dio = Dio(
         BaseOptions(
           baseUrl: configuration.baseUrl.toString(),
           connectTimeout: configuration.connectTimeout,
           sendTimeout: configuration.sendTimeout,
           receiveTimeout: configuration.receiveTimeout,
           followRedirects: false,
           headers: {'Accept': 'application/json'},
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    _dio.interceptors.addAll(interceptors);
    _dio.interceptors.addAll(interceptorFactory?.call(_dio) ?? const []);
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final expected = _configuration.baseUrl;
          final actual = options.uri;
          if (actual.scheme != expected.scheme ||
              actual.host != expected.host ||
              actual.port != expected.port ||
              actual.userInfo.isNotEmpty ||
              options.followRedirects) {
            handler.reject(
              DioException(
                requestOptions: options,
                error: const ApiException(ApiFailureKind.unknown),
              ),
            );
            return;
          }
          handler.next(options);
        },
      ),
    );
  }

  final ApiConfiguration _configuration;
  final Dio _dio;

  Future<ApiResponse<T>> request<T>(
    String path, {
    required T Function(Object? data) decodeData,
    String method = 'GET',
    Object? data,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    int? expectedStatusCode,
    Map<String, dynamic>? extra,
  }) async {
    _validatePath(path);
    try {
      final response = await _dio.request<Object?>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          responseType: ResponseType.json,
          extra: extra,
        ),
      );
      if (expectedStatusCode != null &&
          response.statusCode != expectedStatusCode) {
        throw const ApiException(ApiFailureKind.invalidResponse);
      }
      if (response.statusCode == 204) {
        return ApiResponse<T>(success: true);
      }
      final envelope = ApiResponse<T>.fromJson(response.data, decodeData);
      if (!envelope.success) {
        throw ApiException(
          ApiFailureKind.server,
          statusCode: response.statusCode,
          serverError: envelope.error,
        );
      }
      return envelope;
    } on DioException catch (error) {
      throw _mapException(error);
    } on FormatException {
      throw const ApiException(ApiFailureKind.invalidResponse);
    } on TypeError {
      throw const ApiException(ApiFailureKind.invalidResponse);
    }
  }

  /// Future CSV/PDF repositories must choose the expected response MIME type.
  /// Returns bytes only; does not create, save or share a file.
  Future<List<int>> requestBytes(
    String path, {
    required String contentType,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    _validatePath(path);
    try {
      final response = await _dio.get<List<int>>(
        path,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': contentType},
        ),
      );
      final actualType = response.headers
          .value(Headers.contentTypeHeader)
          ?.split(';')
          .first
          .trim()
          .toLowerCase();
      if (actualType != contentType.toLowerCase() || response.data == null) {
        final error = _readServerError(response.data);
        throw ApiException(
          error == null
              ? ApiFailureKind.invalidResponse
              : ApiFailureKind.server,
          statusCode: response.statusCode,
          serverError: error,
        );
      }
      return List<int>.unmodifiable(response.data!);
    } on DioException catch (error) {
      throw _mapException(error);
    }
  }

  static void _validatePath(String path) {
    final uri = Uri.tryParse(path);
    if (uri == null ||
        !path.startsWith('/') ||
        path.startsWith('//') ||
        path.contains('\\') ||
        uri.hasScheme ||
        uri.hasAuthority ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError('Use an API path; pass query values separately.');
    }
  }

  static ApiException _mapException(DioException error) {
    if (error.error is ApiException) return error.error as ApiException;
    final serverError = _readServerError(error.response?.data);
    final kind = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => ApiFailureKind.timeout,
      DioExceptionType.cancel => ApiFailureKind.cancelled,
      DioExceptionType.connectionError => ApiFailureKind.connection,
      DioExceptionType.badCertificate => ApiFailureKind.certificate,
      DioExceptionType.badResponse =>
        serverError == null ? ApiFailureKind.http : ApiFailureKind.server,
      DioExceptionType.unknown =>
        error.error is FormatException || error.error is TypeError
            ? ApiFailureKind.invalidResponse
            : ApiFailureKind.unknown,
    };
    return ApiException(
      kind,
      statusCode: error.response?.statusCode,
      serverError: serverError,
    );
  }

  static ServerApiError? _readServerError(Object? value) {
    try {
      if (value is List<int>) value = jsonDecode(utf8.decode(value));
      if (value is String) value = jsonDecode(value);
      return ApiResponse<Object?>.fromJson(value, (data) => data).error;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  void close({bool force = false}) => _dio.close(force: force);
}
