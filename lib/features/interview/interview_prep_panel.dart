import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/domain/models/career_artifacts.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/interview/interview_flow_panels.dart';
import 'package:flutter/material.dart';

/// I01 면접 대비 작업 본문.
class InterviewPrepPanel extends StatelessWidget {
  const InterviewPrepPanel({
    super.key,
    required this.experiences,
    required this.savedAnswers,
    required this.selectedExperienceIds,
    required this.enabled,
    required this.onToggleExperience,
    required this.onGenerateQuestions,
    required this.onOpenQuestion,
    required this.onOpenSavedAnswer,
    required this.onDeleteAnswer,
    this.generatedQuestions = const <String>[],
  });

  final List<Experience> experiences;
  final List<InterviewAnswer> savedAnswers;
  final Set<String> selectedExperienceIds;
  final List<String> generatedQuestions;
  final bool enabled;
  final ValueChanged<String> onToggleExperience;
  final VoidCallback onGenerateQuestions;
  final ValueChanged<String> onOpenQuestion;
  final ValueChanged<InterviewAnswer> onOpenSavedAnswer;
  final ValueChanged<InterviewAnswer> onDeleteAnswer;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '질문 생성',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '선택한 경험만 근거로 예상 질문을 만듭니다.',
                style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              InterviewExperienceFold(
                experiences: experiences,
                selectedIds: selectedExperienceIds,
                enabled: enabled,
                onToggle: onToggleExperience,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  onPressed: enabled && selectedExperienceIds.isNotEmpty ? onGenerateQuestions : null,
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('예상 질문 생성'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          '생성된 예상 질문',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.onSurface),
        ),
        const SizedBox(height: AppSpacing.md),
        if (generatedQuestions.isEmpty)
          const AppCard(
            child: Text(
              '경험을 고른 뒤 예상 질문을 생성하면 여기에 표시됩니다. 저장된 경험만 근거로 만듭니다.',
              style: TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.onSurfaceVariant),
            ),
          )
        else
          for (final String q in generatedQuestions) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                onTap: enabled ? () => onOpenQuestion(q) : null,
                child: AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          q,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, height: 1.35),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        const SizedBox(height: AppSpacing.sectionGap),
        const Text(
          '저장된 면접 답변',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.onSurface),
        ),
        if (savedAnswers.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            '${savedAnswers.length}개',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.onPrimaryContainer,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        if (savedAnswers.isEmpty)
          const AppCard(
            child: Text(
              '저장한 면접 답변이 없습니다. 예상 질문을 열어 초안을 작성한 뒤 저장하면 여기에 모입니다.',
              style: TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.onSurfaceVariant),
            ),
          )
        else
          for (final InterviewAnswer answer in savedAnswers) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadii.lg),
                onTap: enabled ? () => onOpenSavedAnswer(answer) : null,
                child: AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(answer.question, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                            const SizedBox(height: 8),
                            Text(
                              answer.answer,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: '삭제',
                        visualDensity: VisualDensity.compact,
                        onPressed: enabled ? () => onDeleteAnswer(answer) : null,
                        icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
      ],
    );
  }
}
