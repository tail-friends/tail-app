enum ApiEnvironment { development, production }

/// Addresses must come from an approved environment, never Preview defaults.
final class ApiConfiguration {
  ApiConfiguration({
    required this.environment,
    required Uri baseUrl,
    this.connectTimeout = const Duration(seconds: 10),
    this.sendTimeout = const Duration(seconds: 20),
    this.receiveTimeout = const Duration(seconds: 20),
  }) : baseUrl = _validateOrigin(environment, baseUrl) {
    if ([
      connectTimeout,
      sendTimeout,
      receiveTimeout,
    ].any((value) => value <= Duration.zero)) {
      throw ArgumentError('Network timeouts must be positive.');
    }
  }

  factory ApiConfiguration.fromEnvironment({
    String environment = const String.fromEnvironment('TAIL_API_ENV'),
    String developmentBaseUrl = const String.fromEnvironment(
      'TAIL_API_DEV_URL',
    ),
    String productionBaseUrl = const String.fromEnvironment(
      'TAIL_API_PROD_URL',
    ),
  }) {
    final selected = switch (environment) {
      'development' => ApiEnvironment.development,
      'production' => ApiEnvironment.production,
      _ => throw ArgumentError(
        'Set TAIL_API_ENV to development or production.',
      ),
    };
    final address = selected == ApiEnvironment.development
        ? developmentBaseUrl
        : productionBaseUrl;
    if (address.trim().isEmpty) {
      throw ArgumentError(
        'The selected API environment needs an approved URL.',
      );
    }
    final uri = Uri.tryParse(address);
    if (uri == null) throw ArgumentError('Invalid API origin.');
    return ApiConfiguration(environment: selected, baseUrl: uri);
  }

  final ApiEnvironment environment;
  final Uri baseUrl;
  final Duration connectTimeout;
  final Duration sendTimeout;
  final Duration receiveTimeout;

  static Uri _validateOrigin(ApiEnvironment environment, Uri uri) {
    if (!['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        !['', '/'].contains(uri.path) ||
        uri.port <= 0 ||
        uri.port > 65535) {
      throw ArgumentError(
        'An API origin needs a host and no credentials or path.',
      );
    }
    if (environment == ApiEnvironment.production && uri.scheme != 'https') {
      throw ArgumentError('Production requires HTTPS.');
    }
    return uri.replace(path: '/');
  }
}
