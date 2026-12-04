import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// 백엔드(FastAPI) 연결 설정.
///
/// 우선순위:
/// 1. `--dart-define=API_BASE_URL=...` (배포·커스텀 URL 권장)
/// 2. `assets/.env`의 `API_BASE_URL` (선택, gitignore)
/// 3. `assets/.env.example`의 `API_BASE_URL` (에셋 기본값)
/// 4. `http://localhost:8000`
///
/// API 키는 클라이언트에 두지 않는다(서버 `backend/.env`에서만 관리).
class AppConfig {
  const AppConfig._();

  /// launch.json · DEPLOY · check_release_config 와 동일해야 한다.
  static const String productionApiBaseUrl =
      'https://jasosupporter-api-production.up.railway.app';

  static const String _defineBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// `--dart-define=API_BASE_URL` 이 빌드에 주입됐는지.
  static bool get hasDartDefineApiBaseUrl => _defineBaseUrl.trim().isNotEmpty;

  static String get apiBaseUrl {
    if (hasDartDefineApiBaseUrl) {
      return _normalize(_defineBaseUrl);
    }
    try {
      final String? fromEnv = dotenv.maybeGet('API_BASE_URL');
      if (fromEnv != null && fromEnv.trim().isNotEmpty) {
        return _normalize(fromEnv);
      }
    } catch (_) {
      // dotenv가 로드되지 않았어도 기본값으로 진행.
    }
    return 'http://localhost:8000';
  }

  static bool get isLocalApiBaseUrl {
    final String host = Uri.tryParse(apiBaseUrl)?.host.toLowerCase() ?? '';
    return host == 'localhost' || host == '127.0.0.1' || host == '::1';
  }

  /// 설정 화면에 표시할 API URL 출처.
  static String get apiBaseUrlSourceLabel {
    if (hasDartDefineApiBaseUrl) {
      return 'dart-define';
    }
    try {
      final String? fromEnv = dotenv.maybeGet('API_BASE_URL');
      if (fromEnv != null && fromEnv.trim().isNotEmpty) {
        return 'assets/.env';
      }
    } catch (_) {}
    return '기본(localhost)';
  }

  /// 릴리즈에서 localhost를 가리키면 경고 문구.
  static String? get releaseApiConfigHint {
    if (!kReleaseMode) {
      return null;
    }
    if (isLocalApiBaseUrl) {
      return '릴리즈 빌드가 localhost API를 가리킵니다. '
          '--dart-define=API_BASE_URL=$productionApiBaseUrl 로 다시 빌드하세요.';
    }
    if (!hasDartDefineApiBaseUrl) {
      return '릴리즈인데 API URL이 dart-define이 아닙니다. '
          '배포 빌드에는 --dart-define=API_BASE_URL=... 를 넣는 것을 권장합니다.';
    }
    return null;
  }

  static String _normalize(String url) {
    final String trimmed = url.trim();
    return trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
  }
}
