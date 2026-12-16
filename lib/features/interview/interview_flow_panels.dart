import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/utils/string_extensions.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/domain/models/career_artifacts.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:flutter/material.dart';

Widget _interviewBackButton({required VoidCallback onBack, String tooltip = '면접 대비로'}) {
  return IconButton(
    tooltip: tooltip,
    onPressed: onBack,
    style: IconButton.styleFrom(
      backgroundColor: AppColors.primaryContainer,
      foregroundColor: AppColors.onPrimaryContainer,
    ),
    icon: const Icon(Icons.arrow_back, size: 20),
  );
}

/// I02 예상 질문 상세.
class InterviewQuestionDetailPanel extends StatelessWidget {
  const InterviewQuestionDetailPanel({
    super.key,
    required this.questionController,
    required this.experiences,
    required this.selectedExperienceIds,
    required this.enabled,
    required this.onToggleExperience,
    required this.onDraftAnswer,
    required this.onOpenDefend,
    required this.onBack,
  });

  final TextEditingController questionController;
  final List<Experience> experiences;
  final Set<String> selectedExperienceIds;
  final bool enabled;
  final ValueChanged<String> onToggleExperience;
  final VoidCallback onDraftAnswer;
  final VoidCallback onOpenDefend;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _interviewBackButton(onBack: onBack),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '질문',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: questionController,
                enabled: enabled,
                minLines: 2,
                maxLines: 5,
                cursorColor: AppColors.primary,
                style: const TextStyle(color: AppColors.onSurface, height: 1.45),
                decoration: _interviewFieldDecoration('면접 질문'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '답변에 쓸 경험',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '고른 경험만 답변 근거로 씁니다.',
                style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              InterviewExperienceFold(
                experiences: experiences,
                selectedIds: selectedExperienceIds,
                enabled: enabled,
                onToggle: onToggleExperience,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: enabled
                  ? () {
                      if (questionController.text.trim().isEmpty) {
                        return;
                      }
                      onOpenDefend();
                    }
                  : null,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('직접 작성'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: enabled
                  ? () {
                      if (questionController.text.trim().isEmpty) {
                        return;
                      }
                      onDraftAnswer();
                    }
                  : null,
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('답변 초안'),
            ),
          ],
        ),
      ],
    );
  }
}

/// I03 방어 가능 답변 에디터.
class InterviewAnswerDefendPanel extends StatelessWidget {
  const InterviewAnswerDefendPanel({
    super.key,
    required this.question,
    required this.answerController,
    required this.enabled,
    required this.onSave,
    required this.onRequestPolish,
    required this.onBack,
  });

  final String question;
  final TextEditingController answerController;
  final bool enabled;
  final VoidCallback onSave;
  final VoidCallback onRequestPolish;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: _interviewBackButton(onBack: onBack, tooltip: '질문으로'),
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                question.isEmpty ? '(질문 없음)' : question,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.35,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: answerController,
                enabled: enabled,
                minLines: 8,
                maxLines: 16,
                cursorColor: AppColors.primary,
                style: const TextStyle(color: AppColors.onSurface, height: 1.5),
                decoration: _interviewFieldDecoration('답변 초안'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: enabled ? onRequestPolish : null,
              icon: const Icon(Icons.verified_user_outlined, size: 18),
              label: const Text('방어 점검'),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: enabled && answerController.text.trim().isNotEmpty ? onSave : null,
              icon: const Icon(Icons.bookmark_outline, size: 18),
              label: const Text('답변 저장'),
            ),
          ],
        ),
      ],
    );
  }
}

/// 저장된 면접 답변 상세(읽기).
class InterviewSavedAnswerPanel extends StatelessWidget {
  const InterviewSavedAnswerPanel({
    super.key,
    required this.answer,
    required this.onBack,
    required this.onDelete,
    required this.enabled,
    this.onEdit,
  });

  final InterviewAnswer answer;
  final VoidCallback onBack;
  final VoidCallback onDelete;
  final bool enabled;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Row(
          children: [
            _interviewBackButton(onBack: onBack),
            const Spacer(),
            if (onEdit != null)
              OutlinedButton(
                onPressed: enabled ? onEdit : null,
                child: const Text('수정'),
              ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: '삭제',
              onPressed: enabled ? onDelete : null,
              icon: const Icon(Icons.delete_outline, color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '질문',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                answer.question.softWrapWords(),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  height: 1.4,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: AppColors.outlineVariant),
              const SizedBox(height: 16),
              const Text(
                '답변',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                answer.answer.softWrapWords(),
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

InputDecoration _interviewFieldDecoration(String label) {
  return InputDecoration(
    labelText: label,
    alignLabelWithHint: true,
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      borderSide: const BorderSide(color: AppColors.outline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      borderSide: const BorderSide(color: AppColors.outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.sm),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
    ),
    labelStyle: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.onSurfaceVariant,
    ),
  );
}

/// 면접 화면의 연결 경험. 기본은 접혀 있고, 고른 제목만 한 줄로 보인다.
class InterviewExperienceFold extends StatefulWidget {
  const InterviewExperienceFold({
    super.key,
    required this.experiences,
    required this.selectedIds,
    required this.enabled,
    required this.onToggle,
  });

  final List<Experience> experiences;
  final Set<String> selectedIds;
  final bool enabled;
  final ValueChanged<String> onToggle;

  @override
  State<InterviewExperienceFold> createState() => _InterviewExperienceFoldState();
}

class _InterviewExperienceFoldState extends State<InterviewExperienceFold> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    if (widget.experiences.isEmpty) {
      return const Text(
        '저장된 경험이 없습니다.',
        style: TextStyle(fontSize: 12.5, color: AppColors.onSurfaceVariant),
      );
    }
    final List<Experience> selected = widget.experiences
        .where((Experience experience) => widget.selectedIds.contains(experience.id))
        .toList(growable: false);
    final String summary = selected
        .map((Experience experience) {
          final String title = experience.title.trim();
          return title.isEmpty ? '(제목 없음)' : title;
        })
        .join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: widget.enabled ? () => setState(() => _open = !_open) : null,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Text(
                  selected.isEmpty ? '연결 경험' : '연결 경험 ${selected.length}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const Spacer(),
                Icon(
                  _open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                  size: 20,
                  color: AppColors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        if (!_open && summary.isNotEmpty)
          Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, color: AppColors.onSurfaceVariant),
          ),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final Experience experience in widget.experiences)
                  FilterChip(
                    selected: widget.selectedIds.contains(experience.id),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    label: Text(
                      experience.title.trim().isEmpty ? '(제목 없음)' : experience.title.trim(),
                      overflow: TextOverflow.ellipsis,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: widget.selectedIds.contains(experience.id)
                          ? AppColors.onPrimaryContainer
                          : AppColors.onSurface,
                    ),
                    selectedColor: AppColors.primaryContainer,
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: widget.selectedIds.contains(experience.id) ? AppColors.primary : AppColors.outline,
                    ),
                    onSelected: widget.enabled ? (_) => widget.onToggle(experience.id) : null,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
