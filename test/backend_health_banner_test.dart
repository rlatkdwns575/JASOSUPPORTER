import 'package:chatgptmini/domain/models/backend_health.dart';
import 'package:chatgptmini/features/home/backend_health_banner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('backendHealthBannerMessage warns on connection error', () {
    expect(
      backendHealthBannerMessage(hasError: true),
      contains('백엔드에 연결할 수 없습니다'),
    );
    expect(
      backendHealthBannerKind(hasError: true),
      BackendHealthBannerKind.backendDown,
    );
  });

  test('backendHealthBannerMessage warns when ollama not ready', () {
    final String? message = backendHealthBannerMessage(
      health: const BackendHealth(
        status: 'ok',
        geminiEnabled: false,
        authRequired: false,
        llmProvider: 'none',
        ollamaConfigured: false,
      ),
    );
    expect(message, contains('Ollama'));
  });

  test('backendHealthBannerMessage warns when auth required but logged out', () {
    expect(
      backendHealthBannerMessage(
        health: const BackendHealth(
          status: 'ok',
          geminiEnabled: false,
          authRequired: true,
          llmProvider: 'ollama',
          ollamaConfigured: true,
        ),
        isLoggedIn: false,
      ),
      contains('JWT 인증'),
    );
  });

  test('backendHealthBannerMessage warns when jwt secret not configured', () {
    expect(
      backendHealthBannerMessage(
        health: const BackendHealth(
          status: 'ok',
          geminiEnabled: false,
          authRequired: false,
          jwtSecretConfigured: false,
          llmProvider: 'ollama',
          ollamaConfigured: true,
        ),
      ),
      allOf(contains('JWT_SECRET'), contains('32자')),
    );
  });

  test('backendHealthBannerMessage guides Start/Stop when ollama unreachable', () {
    expect(
      backendHealthBannerKind(
        health: const BackendHealth(
          status: 'ok',
          geminiEnabled: false,
          authRequired: false,
          llmProvider: 'ollama',
          ollamaConfigured: true,
          ollamaReachable: false,
        ),
      ),
      BackendHealthBannerKind.ollamaUnreachable,
    );
    expect(
      backendHealthBannerMessage(
        health: const BackendHealth(
          status: 'ok',
          geminiEnabled: false,
          authRequired: false,
          llmProvider: 'ollama',
          ollamaConfigured: true,
          ollamaReachable: false,
        ),
      ),
      allOf(contains('Start'), contains('Stop')),
    );
  });

  test('backendHealthBannerMessage is null when healthy', () {
    expect(
      backendHealthBannerMessage(
        health: const BackendHealth(
          status: 'ok',
          geminiEnabled: false,
          authRequired: false,
          jwtSecretConfigured: true,
          llmProvider: 'ollama',
          ollamaConfigured: true,
          localModel: 'jaso-coach',
        ),
      ),
      isNull,
    );
  });
}
