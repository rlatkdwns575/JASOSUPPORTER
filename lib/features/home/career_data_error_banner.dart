import 'package:jasosupporter/app/app_routes.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/utils/api_error_message.dart';
import 'package:jasosupporter/core/utils/string_extensions.dart';
import 'package:jasosupporter/data/providers/career_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// 경력 데이터 로드 실패 시 작업 영역 상단에 보여주는 배너.
class CareerDataErrorBanner extends ConsumerWidget {
  const CareerDataErrorBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Object? experiencesError = _errorOf(ref.watch(experiencesProvider));
    final Object? specsError = _errorOf(ref.watch(specItemsProvider));
    final Object? applicationsError =
        _errorOf(ref.watch(applicationRecordsProvider));
    final Object? interviewError = _errorOf(ref.watch(interviewAnswersProvider));
    if (careerDataBannerNeedsLogin(
      experiencesError: experiencesError,
      specsError: specsError,
      applicationsError: applicationsError,
      interviewError: interviewError,
    )) {
      return const _LoginPromptBanner();
    }

    final String? message = careerDataErrorBannerMessage(
      experiencesError: experiencesError,
      specsError: specsError,
      applicationsError: applicationsError,
      interviewError: interviewError,
    );
    if (message == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        0,
      ),
      child: Material(
        color: AppColors.errorTint,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, size: 20, color: AppColors.error),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  message.softWrapWords(),
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.error,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  ref.invalidate(experiencesProvider);
                  ref.invalidate(specItemsProvider);
                  ref.invalidate(applicationRecordsProvider);
                  ref.invalidate(interviewAnswersProvider);
                  ref.invalidate(essayVersionCountsProvider);
                },
                child: const Text('다시 시도'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginPromptBanner extends StatelessWidget {
  const _LoginPromptBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        0,
      ),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: const BorderSide(color: AppColors.outline),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              const Icon(Icons.login, size: 20, color: AppColors.primary),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: Text(
                  '로그인하면 저장한 경험과 지원 기록을 불러옵니다.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FilledButton(
                onPressed: () => context.go(AppRoutes.login),
                child: const Text('로그인'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Object? _errorOf(AsyncValue<Object?> value) {
  return value.hasError ? value.error : null;
}

Object? _firstCareerDataError({
  Object? experiencesError,
  Object? specsError,
  Object? applicationsError,
  Object? interviewError,
}) {
  return experiencesError ?? specsError ?? applicationsError ?? interviewError;
}

/// 로그인 전 401은 실패가 아니라 로그인 안내로 보여 준다.
bool careerDataBannerNeedsLogin({
  Object? experiencesError,
  Object? specsError,
  Object? applicationsError,
  Object? interviewError,
}) {
  final Object? first = _firstCareerDataError(
    experiencesError: experiencesError,
    specsError: specsError,
    applicationsError: applicationsError,
    interviewError: interviewError,
  );
  return first != null && isLoginRequiredError(first);
}

String? careerDataErrorBannerMessage({
  Object? experiencesError,
  Object? specsError,
  Object? applicationsError,
  Object? interviewError,
}) {
  final Object? first = _firstCareerDataError(
    experiencesError: experiencesError,
    specsError: specsError,
    applicationsError: applicationsError,
    interviewError: interviewError,
  );
  if (first == null) {
    return null;
  }
  return actionErrorMessage('데이터를 불러오지 못했습니다', first);
}
