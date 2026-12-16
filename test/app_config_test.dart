import 'package:jasosupporter/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('productionApiBaseUrl is the Railway API', () {
    expect(
      AppConfig.productionApiBaseUrl,
      'https://jasosupporter-api-production.up.railway.app',
    );
  });

  test('apiBaseUrl falls back to localhost without dart-define', () {
    // 테스트 프로세스에는 API_BASE_URL dart-define이 보통 없다.
    expect(AppConfig.hasDartDefineApiBaseUrl, isFalse);
    expect(AppConfig.apiBaseUrl, 'http://localhost:8000');
    expect(AppConfig.isLocalApiBaseUrl, isTrue);
    expect(AppConfig.apiBaseUrlSourceLabel, '기본(localhost)');
  });
}
