import 'package:chatgptmini/app/app_routes.dart';
import 'package:chatgptmini/core/theme/app_colors.dart';
import 'package:chatgptmini/core/utils/string_extensions.dart';
import 'package:chatgptmini/data/providers/auth_provider.dart';
import 'package:chatgptmini/data/providers/backend_health_provider.dart';
import 'package:chatgptmini/domain/models/backend_health.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `/health` 기반 홈·설정 상단 경고 배너.
class BackendHealthBanner extends ConsumerWidget {
  const BackendHealthBanner({
    super.key,
    this.onOpenSettings,
  });

  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<BackendHealth> health = ref.watch(backendHealthProvider);
    final AuthState auth = ref.watch(authProvider);
    final BackendHealthBannerKind kind = health.when(
      loading: () => BackendHealthBannerKind.none,
      error: (_, __) => BackendHealthBannerKind.backendDown,
      data: (BackendHealth data) => backendHealthBannerKind(
        health: data,
        isLoggedIn: auth.isLoggedIn,
      ),
    );
    final String? message = backendHealthBannerMessageForKind(kind);
    if (message == null) {
      return const SizedBox.shrink();
    }

    final bool isError = kind == BackendHealthBannerKind.backendDown;
    final Color color = isError ? AppColors.error : AppColors.warning;
    final Color tint = isError ? const Color(0xFFFEF2F2) : AppColors.warningTint;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: tint,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isError ? Icons.cloud_off_outlined : Icons.warning_amber_outlined,
                size: 20,
                color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message.softWrapWords(),
                  style: TextStyle(fontSize: 13, height: 1.45, color: color),
                ),
              ),
              const SizedBox(width: 4),
              ..._bannerActions(
                kind: kind,
                onRetry: () => ref.invalidate(backendHealthProvider),
                onOpenSettings: onOpenSettings,
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _bannerActions({
    required BackendHealthBannerKind kind,
    required VoidCallback onRetry,
    required VoidCallback? onOpenSettings,
  }) {
    switch (kind) {
      case BackendHealthBannerKind.none:
        return const [];
      case BackendHealthBannerKind.backendDown:
        return [
          TextButton(
            onPressed: onRetry,
            child: const Text('다시 시도'),
          ),
        ];
      case BackendHealthBannerKind.authRequired:
      case BackendHealthBannerKind.jwtSecret:
      case BackendHealthBannerKind.ollamaMisconfigured:
        return [
          TextButton(
            onPressed: onOpenSettings ?? () {},
            child: const Text('설정'),
          ),
        ];
      case BackendHealthBannerKind.ollamaUnreachable:
        return [
          TextButton(
            onPressed: onRetry,
            child: const Text('다시 시도'),
          ),
          if (onOpenSettings != null)
            TextButton(
              onPressed: onOpenSettings,
              child: const Text('가이드'),
            ),
        ];
    }
  }
}

enum BackendHealthBannerKind {
  none,
  backendDown,
  authRequired,
  jwtSecret,
  ollamaMisconfigured,
  ollamaUnreachable,
}

BackendHealthBannerKind backendHealthBannerKind({
  BackendHealth? health,
  bool hasError = false,
  bool isLoggedIn = true,
}) {
  if (hasError) {
    return BackendHealthBannerKind.backendDown;
  }
  if (health == null) {
    return BackendHealthBannerKind.none;
  }
  if (health.authRequired && !isLoggedIn) {
    return BackendHealthBannerKind.authRequired;
  }
  if (!health.jwtSecretConfigured) {
    return BackendHealthBannerKind.jwtSecret;
  }
  if (!health.isLocalLlm || !health.ollamaConfigured) {
    return BackendHealthBannerKind.ollamaMisconfigured;
  }
  if (health.ollamaReachable == false) {
    return BackendHealthBannerKind.ollamaUnreachable;
  }
  return BackendHealthBannerKind.none;
}

String? backendHealthBannerMessageForKind(BackendHealthBannerKind kind) {
  return switch (kind) {
    BackendHealthBannerKind.none => null,
    BackendHealthBannerKind.backendDown =>
      '백엔드에 연결할 수 없습니다. 서버가 실행 중인지 확인해 주세요.',
    BackendHealthBannerKind.authRequired =>
      '서버가 JWT 인증을 요구합니다. 설정에서 로그인해 주세요.',
    BackendHealthBannerKind.jwtSecret =>
      'JWT_SECRET이 기본값·플레이스홀더이거나 32자 미만입니다. '
          'AUTH_REQUIRED=true 배포 전 Railway Variables / backend/.env 에서 '
          '긴 랜덤 비밀키로 교체하세요.',
    BackendHealthBannerKind.ollamaMisconfigured =>
      'Ollama(jaso-coach)가 설정되지 않았습니다. 서버 OLLAMA_* 환경 변수를 확인하세요.',
    BackendHealthBannerKind.ollamaUnreachable =>
      'AI(Ollama)에 연결되지 않습니다. RunPod 콘솔에서 Pod를 Start한 뒤 '
          '1~3분 기다렸다가 «다시 시도»하세요. 사용이 끝나면 Stop하세요.',
  };
}

/// 호환용 래퍼. 기존 테스트·호출부 유지.
String? backendHealthBannerMessage({
  BackendHealth? health,
  bool hasError = false,
  bool isLoggedIn = true,
}) {
  return backendHealthBannerMessageForKind(
    backendHealthBannerKind(
      health: health,
      hasError: hasError,
      isLoggedIn: isLoggedIn,
    ),
  );
}

/// 설정 화면으로 이동할 때 사용하는 기본 경로.
String get backendHealthSettingsRoute => AppRoutes.settings;
