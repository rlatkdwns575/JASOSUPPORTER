import 'package:jasosupporter/app/app_routes.dart';
import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/utils/string_extensions.dart';
import 'package:jasosupporter/data/providers/auth_provider.dart';
import 'package:jasosupporter/data/providers/backend_health_provider.dart';
import 'package:jasosupporter/domain/models/backend_health.dart';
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
    // 로그인 안내는 셸의 로그인 카드가 맡는다. 여기 배너와 겹치지 않게 숨긴다.
    // Windows에서는 서버 Ollama 상태를 보지 않고, 채팅 시점에 이 PC를 확인한다.
    final bool serverOllamaHint =
        kind == BackendHealthBannerKind.ollamaUnreachable || kind == BackendHealthBannerKind.ollamaMisconfigured;
    if (message == null ||
        kind == BackendHealthBannerKind.authRequired ||
        (serverOllamaHint && LocalOllamaConfig.useOnThisDevice)) {
      return const SizedBox.shrink();
    }

    final bool isError = kind == BackendHealthBannerKind.backendDown;
    final Color color = isError ? AppColors.error : AppColors.warning;
    final Color tint = isError ? AppColors.errorTint : AppColors.warningTint;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.blockGap),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: color.withValues(alpha: 0.22)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isError ? Icons.cloud_off_outlined : Icons.warning_amber_outlined,
                size: 18,
                color: color,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  message.softWrapWords(),
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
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
        return [
          TextButton(
            onPressed: onOpenSettings ?? () {},
            child: const Text('로그인'),
          ),
        ];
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
    BackendHealthBannerKind.backendDown => '백엔드에 연결할 수 없습니다. 서버가 실행 중인지 확인해 주세요.',
    BackendHealthBannerKind.authRequired => '로그인하면 저장한 경험과 지원 기록을 불러옵니다.',
    BackendHealthBannerKind.jwtSecret =>
      'JWT_SECRET이 기본값·플레이스홀더이거나 32자 미만입니다. '
          'AUTH_REQUIRED=true 배포 전 Railway Variables / backend/.env 에서 '
          '긴 랜덤 비밀키로 교체하세요.',
    BackendHealthBannerKind.ollamaMisconfigured => 'AI 코칭은 Windows 앱에서 이 PC의 Ollama로 동작합니다.',
    BackendHealthBannerKind.ollamaUnreachable =>
      'AI 코칭은 Windows 앱에서 이 PC의 Ollama로 동작합니다. '
          '설정에서 실행 환경과 모델을 받아 주세요.',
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
