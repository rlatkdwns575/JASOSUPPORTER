import 'package:jasosupporter/data/providers/gemini_models_provider.dart';
import 'package:jasosupporter/data/services/api_client.dart';
import 'package:jasosupporter/domain/models/backend_health.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 백엔드 `/health` 상태. 설정 화면·연결 진단용.
///
/// 무료 호스트가 슬립에서 깨는 약 1분을 기다리도록 70초 안에서 다시 시도한다.
final backendHealthProvider = FutureProvider<BackendHealth>((Ref ref) async {
  ref.watch(apiClientProvider);
  final Object? raw = await _getHealth(ref.read(apiClientProvider));
  if (raw is Map<String, dynamic>) {
    return BackendHealth.fromJson(raw);
  }
  if (raw is Map) {
    return BackendHealth.fromJson(
      raw.map((Object? key, Object? value) => MapEntry('$key', value)),
    );
  }
  throw StateError('헬스 응답 형식이 올바르지 않습니다.');
});

Future<dynamic> _getHealth(ApiClient client) async {
  final DateTime deadline = DateTime.now().add(const Duration(seconds: 70));
  while (true) {
    try {
      return await client.getJson(
        '/health',
        timeout: const Duration(seconds: 25),
      );
    } catch (error) {
      if (!DateTime.now().isBefore(deadline)) {
        rethrow;
      }
      await Future<void>.delayed(const Duration(seconds: 3));
    }
  }
}
