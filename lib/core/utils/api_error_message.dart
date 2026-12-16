import 'dart:async';
import 'dart:convert';

import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/data/services/api_client.dart';

/// API 오류를 사용자에게 보여줄 한국어 메시지로 변환한다.
String apiErrorMessage(Object error) {
  if (error is CoachingRequiresWindowsApp) {
    return 'JasoSupporter는 Windows 전용 앱입니다. Android에서는 사용할 수 없습니다.';
  }
  if (error is LocalOllamaUnavailable) {
    final String? detail = error.detail?.trim();
    if (detail != null && detail.isNotEmpty) {
      return detail;
    }
    return '이 PC의 Ollama에 연결할 수 없습니다. '
        '설정에서 실행 환경과 모델을 받아 주세요.';
  }
  if (error is StateError && error.message.trim().isNotEmpty) {
    return error.message.trim();
  }
  if (error is TimeoutException) {
    return '서버 응답이 지연되고 있습니다. 잠시 후 다시 시도해 주세요.';
  }
  if (error is ApiException) {
    if (error.statusCode == 401) {
      return _unauthorizedMessage(error);
    }
    try {
      final Object? decoded = jsonDecode(error.body);
      if (decoded is Map) {
        final Object? detail = decoded['detail'];
        if (detail is String && detail.trim().isNotEmpty) {
          return detail.trim();
        }
        if (detail is List && detail.isNotEmpty) {
          final Object first = detail.first;
          if (first is Map && first['msg'] != null) {
            return '${first['msg']}';
          }
        }
      }
    } catch (_) {
      // JSON 파싱 실패 시 아래 기본 메시지 사용
    }
  }
  if (_isLikelyNetworkError(error)) {
    return '서버에 연결할 수 없습니다. 백엔드가 실행 중인지 확인해 주세요.';
  }
  return '요청에 실패했습니다. 잠시 후 다시 시도해 주세요.';
}

bool _isLikelyNetworkError(Object error) {
  final String text = error.toString().toLowerCase();
  return text.contains('socketexception') ||
      text.contains('clientexception') ||
      text.contains('failed host lookup') ||
      text.contains('connection refused') ||
      text.contains('connection reset') ||
      text.contains('network is unreachable');
}

/// 데이터 조회 401처럼, 로그인 화면으로 보내야 하는 오류인지 판별한다.
///
/// 이메일·비밀번호가 틀린 로그인 실패는 여기서 제외한다.
bool isLoginRequiredError(Object error) {
  if (error is! ApiException || error.statusCode != 401) {
    return false;
  }
  final String? detail = _detailString(error);
  if (detail != null && (detail.contains('이메일') || detail.contains('비밀번호'))) {
    return false;
  }
  return true;
}

String? _detailString(ApiException error) {
  try {
    final Object? decoded = jsonDecode(error.body);
    if (decoded is Map) {
      final Object? detail = decoded['detail'];
      if (detail is String && detail.trim().isNotEmpty) {
        return detail.trim();
      }
    }
  } catch (_) {
    // JSON 파싱 실패 시 호출부가 기본 메시지를 쓴다.
  }
  return null;
}

String _unauthorizedMessage(ApiException error) {
  final String? detail = _detailString(error);
  if (detail != null && (detail.contains('이메일') || detail.contains('비밀번호'))) {
    return detail;
  }
  return '로그인이 필요합니다. 다시 로그인해 주세요.';
}

/// 저장·삭제 등 작업 실패 스낵바에 쓰는 `접두사: 원인` 형식.
String actionErrorMessage(String prefix, Object error) {
  return '$prefix: ${apiErrorMessage(error)}';
}
