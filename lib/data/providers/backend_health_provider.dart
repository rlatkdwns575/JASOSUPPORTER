import 'dart:async';

import 'package:jasosupporter/data/providers/gemini_models_provider.dart';
import 'package:jasosupporter/data/services/api_client.dart';
import 'package:jasosupporter/domain/models/backend_health.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 백엔드 `/health` 상태. 설정 화면·연결 진단용.
///
/// 무료 호스트가 슬립에서 깨는 약 1분을 기다리도록 70초 안에서 다시 시도한다.
final backendHealthProvider = FutureProvider<BackendHealth>((Ref ref) async {
  ref.watch(apiClientProvider);
  final Object? raw = await _getHealth(ref.read(apiClientProvider), ref);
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

Future<dynamic> _getHealth(ApiClient client, Ref ref) async {
  final DateTime deadline = DateTime.now().add(const Duration(seconds: 70));
  while (ref.mounted) {
    try {
      return await client.getJson(
        '/health',
        timeout: const Duration(seconds: 25),
      );
    } catch (error) {
      if (!ref.mounted || !DateTime.now().isBefore(deadline)) {
        rethrow;
      }
      await _pauseWhileMounted(ref);
    }
  }
  throw StateError('서버 상태 확인이 중단되었습니다.');
}

Future<void> _pauseWhileMounted(Ref ref) async {
  final Completer<void> done = Completer<void>();
  final Timer timer = Timer(const Duration(seconds: 3), () {
    if (!done.isCompleted) {
      done.complete();
    }
  });
  ref.onDispose(() {
    timer.cancel();
    if (!done.isCompleted) {
      done.complete();
    }
  });
  await done.future;
}
