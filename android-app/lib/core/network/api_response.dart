/// Matches tail-server's ErrorResponse; error data remains outside the error map.
final class ServerApiError {
  const ServerApiError({
    required this.code,
    required this.message,
    this.details,
  });

  final String code;
  final String message;

  /// Preserves top-level data, e.g. DUPLICATE_CLIENT_ID's existing record ID.
  final Object? details;

  @override
  String toString() => 'ServerApiError';
}

/// No endpoint fields or Preview values are inferred by the transport layer.
final class ApiResponse<T> {
  const ApiResponse({required this.success, this.data, this.error});

  factory ApiResponse.fromJson(
    Object? value,
    T Function(Object? data) decodeData,
  ) {
    if (value is! Map<String, dynamic> ||
        value['success'] is! bool ||
        !value.containsKey('data') ||
        !value.containsKey('error')) {
      throw const FormatException('Invalid API envelope.');
    }
    if (value['success'] == true) {
      if (value['error'] != null) {
        throw const FormatException(
          'A successful envelope cannot have an error.',
        );
      }
      return ApiResponse(success: true, data: decodeData(value['data']));
    }
    final error = value['error'];
    if (error is! Map<String, dynamic> ||
        error['code'] is! String ||
        (error['code'] as String).isEmpty ||
        error['message'] is! String) {
      throw const FormatException('Invalid API error envelope.');
    }
    return ApiResponse(
      success: false,
      error: ServerApiError(
        code: error['code'] as String,
        message: error['message'] as String,
        details: value['data'],
      ),
    );
  }

  final bool success;
  final T? data;
  final ServerApiError? error;
}
