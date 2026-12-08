import 'package:flutter_test/flutter_test.dart';
import 'package:tail_friends/core/network/api_configuration.dart';

void main() {
  test('selects only the requested environment and normalizes its origin', () {
    final configuration = ApiConfiguration.fromEnvironment(
      environment: 'development',
      developmentBaseUrl: 'http://localhost:8080',
      productionBaseUrl: 'https://production.example.test',
    );
    expect(configuration.environment, ApiEnvironment.development);
    expect(configuration.baseUrl.toString(), 'http://localhost:8080/');
    expect(
      ApiConfiguration.fromEnvironment(
        environment: 'production',
        developmentBaseUrl: 'http://localhost:8080',
        productionBaseUrl: 'https://production.example.test',
      ).baseUrl.host,
      'production.example.test',
    );
  });

  test('does not invent defaults for a missing environment or URL', () {
    expect(
      () => ApiConfiguration.fromEnvironment(environment: ''),
      throwsArgumentError,
    );
    expect(
      () => ApiConfiguration.fromEnvironment(environment: 'production'),
      throwsArgumentError,
    );
  });

  test('production requires HTTPS', () {
    expect(
      () => ApiConfiguration(
        environment: ApiEnvironment.production,
        baseUrl: Uri.parse('http://production.example.test'),
      ),
      throwsArgumentError,
    );
  });

  for (final address in [
    'ftp://example.test',
    'https://',
    'https://user:fixture-only@example.test',
    'https://example.test/?token=fixture-only',
    'https://example.test/#fragment',
    'https://example.test/api/v1',
    'https://example.test:99999',
  ]) {
    test('invalid origin is rejected without echoing configuration', () {
      try {
        ApiConfiguration(
          environment: ApiEnvironment.development,
          baseUrl: Uri.parse(address),
        );
        fail('Expected invalid origin to fail.');
      } on ArgumentError catch (error) {
        expect(error.toString(), isNot(contains('fixture-only')));
      }
    });
  }

  test('all timeouts must be positive', () {
    expect(
      () => ApiConfiguration(
        environment: ApiEnvironment.development,
        baseUrl: Uri.parse('https://example.test'),
        receiveTimeout: Duration.zero,
      ),
      throwsArgumentError,
    );
  });
}
