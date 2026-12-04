import 'package:chatgptmini/app/app_routes.dart';
import 'package:chatgptmini/core/config/app_config.dart';
import 'package:chatgptmini/domain/models/backend_health.dart';
import 'package:chatgptmini/features/home/backend_health_banner.dart';
import 'package:flutter_test/flutter_test.dart';

/// E2E 스모크 중 Flutter 쪽에서 자동화 가능한 UX 계약.
/// (로그인·CRUD·챗 API는 backend/tests/test_e2e_smoke.py)
void main() {
  group('E2E smoke checklist — Pod stop UX', () {
    test('unreachable AI banner tells Start then Stop and points to settings route', () {
      const BackendHealth unreachable = BackendHealth(
        status: 'ok',
        geminiEnabled: false,
        authRequired: false,
        llmProvider: 'ollama',
        ollamaConfigured: true,
        ollamaReachable: false,
      );

      expect(
        backendHealthBannerKind(health: unreachable),
        BackendHealthBannerKind.ollamaUnreachable,
      );
      final String? message = backendHealthBannerMessage(health: unreachable);
      expect(message, allOf(contains('Start'), contains('Stop')));
      expect(backendHealthSettingsRoute, AppRoutes.settings);
      expect(unreachable.runPodGuideStatusLine, contains('Start'));
      expect(unreachable.ollamaReachableLabel, contains('Start'));
    });

    test('reachable AI reminds Stop after use', () {
      const BackendHealth reachable = BackendHealth(
        status: 'ok',
        geminiEnabled: false,
        authRequired: false,
        llmProvider: 'ollama',
        ollamaConfigured: true,
        ollamaReachable: true,
        localModel: 'jaso-coach',
      );
      expect(backendHealthBannerMessage(health: reachable), isNull);
      expect(reachable.runPodGuideStatusLine, contains('Stop'));
      expect(reachable.ollamaReachableLabel, contains('가능'));
    });
  });

  group('E2E smoke checklist — release API contract', () {
    test('production URL constant is set for dart-define builds', () {
      expect(
        AppConfig.productionApiBaseUrl,
        startsWith('https://'),
      );
      expect(AppConfig.productionApiBaseUrl, contains('railway.app'));
    });
  });
}
