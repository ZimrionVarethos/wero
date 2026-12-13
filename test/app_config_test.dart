import 'package:flutter_test/flutter_test.dart';
import 'package:wero/core/config/app_config.dart';

void main() {
  test(
    'web demo uses its current deployment backend, including local ports',
    () {
      for (final origin in [
        'https://preview.example.com',
        'http://localhost:3100',
      ]) {
        expect(
          AppConfig.resolveBackendUrl(
            isWeb: true,
            pageUri: Uri.parse('$origin/app/index.html#/volcano-tour'),
            nativeUrl: 'https://native.example.com',
          ),
          origin,
        );
      }
    },
  );
  test('native mobile keeps the configured backend', () {
    expect(
      AppConfig.resolveBackendUrl(
        isWeb: false,
        pageUri: Uri.parse('file:///app/'),
        nativeUrl: 'https://native.example.com/',
      ),
      'https://native.example.com',
    );
  });
  test('standalone Flutter web development keeps the configured backend', () {
    expect(
      AppConfig.resolveBackendUrl(
        isWeb: true,
        pageUri: Uri.parse('http://localhost:5000/#/volcano-tour'),
        nativeUrl: 'https://native.example.com',
      ),
      'https://native.example.com',
    );
  });
}
