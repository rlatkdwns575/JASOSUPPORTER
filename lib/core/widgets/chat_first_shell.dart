import 'dart:math' as math;

import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/core/widgets/chat_widgets.dart';
import 'package:jasosupporter/core/widgets/composer_widgets.dart';
import 'package:jasosupporter/data/providers/interview_questions_provider.dart';
import 'package:jasosupporter/data/services/assistant_prompts.dart';
import 'package:jasosupporter/data/services/attachment_service.dart';
import 'package:jasosupporter/domain/models/chat_models.dart';
import 'package:jasosupporter/domain/models/coach_question_kind.dart';
import 'package:jasosupporter/domain/models/gemini_model_option.dart';
import 'package:flutter/material.dart';

/// Chat-first 작업 화면의 우측 AI 코칭 패널 메타.
class ChatCoachMeta {
  const ChatCoachMeta({
    required this.modeLabel,
    required this.accent,
    required this.tint,
    required this.chips,
    this.muted = false,
    this.mutedHint,
  });

  final String modeLabel;
  final Color accent;
  final Color tint;
  final List<ChatCoachChip> chips;
  final bool muted;
  final String? mutedHint;
}

class ChatCoachChip {
  const ChatCoachChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;
}

ChatCoachMeta coachMetaForMode(
  AssistantMode mode, {
  required ValueChanged<String> onChipPrompt,
  bool muted = false,
}) {
  switch (mode) {
    case AssistantMode.experienceSpec:
      return ChatCoachMeta(
        modeLabel: '경험 정리',
        accent: AppColors.experience,
        tint: AppColors.experienceTint,
        chips: [
          ChatCoachChip(
            label: 'STAR로 정리',
            onTap: () => onChipPrompt(
              '이 내용을 경험 카드로 저장할 수 있게 아래 라벨 형식으로만 구조화해 주세요. '
              '없는 사실은 만들지 마세요.\n'
              '제목:\n기관:\n역할:\n기간: (yy.mm-yy.mm)\n상황:\n과제:\n행동:\n성과:\n배운 점:',
            ),
          ),
          ChatCoachChip(
            label: '보완 질문',
            onTap: () => onChipPrompt('지금 입력만으로 부족한 정보를 보완 질문으로 짧게 물어봐 주세요.'),
          ),
        ],
      );
    case AssistantMode.masterResume:
      return ChatCoachMeta(
        modeLabel: '마스터 자소서',
        accent: AppColors.master,
        tint: AppColors.masterTint,
        chips: [
          ChatCoachChip(
            label: '경험 매칭',
            onTap: () => onChipPrompt(
              '현재 문항에 적합한 저장된 경험만 골라 id·title·reason 형식으로 추천해 주세요. '
              '없는 경험은 만들지 마세요. 추천이 없으면 "추천 없음"만 쓰세요.',
            ),
          ),
          ChatCoachChip(
            label: '초안 생성',
            onTap: () => onChipPrompt('선택한 경험만 근거로 현재 문항 초안을 작성해 주세요. 없는 사실은 만들지 마세요.'),
          ),
          ChatCoachChip(
            label: '첨삭',
            onTap: () => onChipPrompt('현재 초안을 과장·키워드 나열 없이 첨삭해 주세요.'),
          ),
        ],
      );
    case AssistantMode.interview:
      return ChatCoachMeta(
        modeLabel: '면접 대비',
        accent: AppColors.coaching,
        tint: AppColors.coachingTint,
        chips: [
          ChatCoachChip(
            label: '예상 질문',
            onTap: () => onChipPrompt(
              '선택한 경험 STAR만 근거로 면접 예상 질문을 번호 목록으로 작성해 주세요. '
              '없는 사실은 만들지 마세요.',
            ),
          ),
          ChatCoachChip(
            label: '답변 초안',
            onTap: () => onChipPrompt('선택한 경험 STAR만 근거로 방어 가능한 면접 답변 초안을 작성해 주세요.'),
          ),
          ChatCoachChip(
            label: '방어 가능성 점검',
            onTap: () => onChipPrompt('이 답변에서 과장·허위 위험이 있는 문장을 짚고 방어 가능한 표현으로 고쳐 주세요.'),
          ),
        ],
      );
    case AssistantMode.jobApplication:
      return ChatCoachMeta(
        modeLabel: '채용·지원',
        accent: AppColors.application,
        tint: AppColors.applicationTint,
        chips: [
          ChatCoachChip(
            label: '공고 정리',
            onTap: () => onChipPrompt(
              '저장된 지원 기록과 내가 붙인 공고 문장만 정리해 주세요. '
              '없는 회사·마감·자격요건은 만들지 말고 질문해 주세요.',
            ),
          ),
          ChatCoachChip(
            label: '연결 경험 맞추기',
            onTap: () => onChipPrompt(
              '저장된 지원 기록과 경험 카드만 보고 연결할 경험을 골라 주세요. '
              '없는 경험은 만들지 마세요.',
            ),
          ),
          ChatCoachChip(
            label: '빠진 지원 정보',
            onTap: () => onChipPrompt('저장된 지원 기록에서 비어 있는 항목만 질문해 주세요. 없는 값은 만들지 마세요.'),
          ),
        ],
      );
  }
}

/// 설정 화면용 음소거 코칭 메타.
ChatCoachMeta settingsMutedCoachMeta() {
  return const ChatCoachMeta(
    modeLabel: '설정',
    accent: AppColors.onSurfaceVariant,
    tint: AppColors.surfaceContainer,
    chips: [],
    muted: true,
    mutedHint: '설정에서는 코칭이 제한됩니다. 작업 화면으로 이동해 AI를 사용하세요.',
  );
}

/// 모드별 적용/복사/저장 버튼 라벨.
({String apply, String copy, String save}) coachActionLabelsFor(
  AssistantMode mode, {
  String? latestAssistantText,
}) {
  final String text = latestAssistantText?.trim() ?? '';
  return switch (mode) {
    AssistantMode.experienceSpec => (
      apply: '경험 확인에 적용',
      copy: '클립보드에 복사',
      save: '경험 카드로 저장',
    ),
    AssistantMode.masterResume => (
      apply: text.isNotEmpty && (text.contains('id:') || (text.contains('추천') && text.contains('경험')))
          ? '문항 경험에 적용'
          : '초안에 적용',
      copy: '클립보드에 복사',
      save: '새 버전으로 저장',
    ),
    AssistantMode.interview => (
      apply: InterviewQuestionParser.looksLikeQuestionList(text) ? '질문 목록에 적용' : '답변에 반영',
      copy: '클립보드에 복사',
      save: InterviewQuestionParser.looksLikeQuestionList(text) ? '질문 목록 저장' : '면접 답변 저장',
    ),
    AssistantMode.jobApplication => (
      apply: '클립보드에 복사',
      copy: '클립보드에 복사',
      save: '클립보드에 복사',
    ),
  };
}

/// 모드별 입력창 힌트.
String coachHintForMode(AssistantMode mode) {
  return switch (mode) {
    AssistantMode.masterResume => '추가로 AI에게 말할 내용이 있으면 입력하세요.',
    AssistantMode.experienceSpec => '경험을 말하거나 STAR 정리를 요청하세요.',
    AssistantMode.interview => '예상 질문이나 답변 초안을 요청하세요.',
    AssistantMode.jobApplication => '공고 문장을 붙이거나 지원 기록 정리를 요청하세요.',
  };
}

/// Sidebar 바깥에서 쓰는 작업 영역: 본문 | AI 챗봇(고정 폭).
///
/// 본문이 480px 이상 남으면 코치를 옆에 둔다.
/// 그보다 좁을 때만 오른쪽 버튼으로 연다.
class ChatFirstShell extends StatefulWidget {
  const ChatFirstShell({
    super.key,
    required this.workBody,
    required this.coachPanel,
    this.chatWidth = 360,
    this.showCoach = true,
  });

  final Widget workBody;
  final Widget coachPanel;
  final double chatWidth;

  /// 설정처럼 코치가 필요 없는 화면은 본문만 둔다.
  final bool showCoach;

  static const double minWorkWidth = 480;

  @override
  State<ChatFirstShell> createState() => _ChatFirstShellState();
}

class _ChatFirstShellState extends State<ChatFirstShell> {
  bool _coachOpen = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.showCoach) {
      return ClipRect(child: widget.workBody);
    }
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints cons) {
        final bool sideBySide = cons.maxWidth >= widget.chatWidth + ChatFirstShell.minWorkWidth;
        if (sideBySide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ClipRect(child: widget.workBody)),
              SizedBox(
                width: widget.chatWidth,
                child: ClipRect(child: widget.coachPanel),
              ),
            ],
          );
        }
        if (!_coachOpen) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ClipRect(child: widget.workBody)),
              _CoachEdgeButton(
                tooltip: 'AI 코칭 열기',
                icon: Icons.auto_awesome,
                onPressed: () => setState(() => _coachOpen = true),
              ),
            ],
          );
        }
        final double openedCoachW = math.min(
          widget.chatWidth,
          math.max(280, cons.maxWidth - 280),
        );
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ClipRect(child: widget.workBody)),
            SizedBox(
              width: openedCoachW,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    left: BorderSide(color: AppColors.outlineVariant),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: 'AI 코칭 닫기',
                        onPressed: () => setState(() => _coachOpen = false),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ),
                    Expanded(child: ClipRect(child: widget.coachPanel)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CoachEdgeButton extends StatelessWidget {
  const _CoachEdgeButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(left: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: SizedBox(
        width: 44,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 12),
            child: IconButton(
              tooltip: tooltip,
              onPressed: onPressed,
              icon: Icon(icon, size: 18, color: AppColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma 시안과 동일한 우측 AI 코칭 패널.
class ChatCoachPanel extends StatelessWidget {
  const ChatCoachPanel({
    super.key,
    required this.meta,
    required this.messages,
    required this.scrollController,
    required this.inputController,
    required this.inputFocusNode,
    required this.attachments,
    required this.isGenerating,
    required this.canSend,
    required this.hintText,
    required this.onPickFiles,
    required this.onClearAttachments,
    required this.onRemoveAttachment,
    required this.onSend,
    this.selectedModelId = GeminiModelOption.defaultId,
    this.modelOptions = GeminiModelOption.defaults,
    this.questionKinds = const [CoachQuestionKind.freeform],
    this.selectedQuestionKindId = 'freeform',
    this.onModelChanged,
    this.onQuestionKindChanged,
    this.onApplyAssistantText,
    this.onCopyAssistantText,
    this.onSaveAssistantText,
    this.applyLabel = '초안에 적용',
    this.copyLabel = '클립보드에 복사',
    this.saveLabel = '버전으로 저장',
    this.selectionStatusLabel,
  });

  final ChatCoachMeta meta;
  final List<ChatMessage> messages;
  final ScrollController scrollController;
  final TextEditingController inputController;
  final FocusNode inputFocusNode;
  final List<PickedAttachment> attachments;
  final bool isGenerating;
  final bool canSend;
  final String hintText;
  final String? selectionStatusLabel;
  final String selectedModelId;
  final List<GeminiModelOption> modelOptions;
  final List<CoachQuestionKind> questionKinds;
  final String selectedQuestionKindId;
  final ValueChanged<String>? onModelChanged;
  final ValueChanged<String>? onQuestionKindChanged;
  final VoidCallback onPickFiles;
  final VoidCallback onClearAttachments;
  final ValueChanged<int> onRemoveAttachment;
  final VoidCallback onSend;
  final ValueChanged<String>? onApplyAssistantText;
  final ValueChanged<String>? onCopyAssistantText;
  final ValueChanged<String>? onSaveAssistantText;
  final String applyLabel;
  final String copyLabel;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.scaffold,
        border: Border(left: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints cons) {
          final bool tight = cons.maxHeight < 420;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              if (meta.mutedHint != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppChatStyle.panelInset,
                    0,
                    AppChatStyle.panelInset,
                    8,
                  ),
                  child: Text(meta.mutedHint!, style: AppChatStyle.meta),
                ),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ChatMessageList(
                      messages: messages,
                      controller: scrollController,
                      bubbleMaxWidth: math.min(
                        300,
                        cons.maxWidth - (AppChatStyle.panelInset * 2),
                      ),
                      applyLabel: applyLabel,
                      copyLabel: copyLabel,
                      saveLabel: saveLabel,
                      onApplyAssistantText: meta.muted ? null : onApplyAssistantText,
                      onCopyAssistantText: meta.muted ? null : onCopyAssistantText,
                      onSaveAssistantText: meta.muted ? null : onSaveAssistantText,
                    ),
                    EmptyChatPlaceholder(
                      modeLabel: meta.modeLabel,
                      accent: meta.accent,
                      hasMessages: messages.isNotEmpty,
                      compact: true,
                    ),
                  ],
                ),
              ),
              if (!meta.muted && meta.chips.isNotEmpty && !tight) _buildChips(),
              if (!meta.muted)
                ChatComposer(
                  controller: inputController,
                  focusNode: inputFocusNode,
                  hintText: hintText,
                  canSend: canSend,
                  isGenerating: isGenerating,
                  onSend: onSend,
                  attachments: attachments,
                  onClearAttachments: onClearAttachments,
                  onRemoveAttachment: onRemoveAttachment,
                  onPickFiles: onPickFiles,
                  selectedModelId: selectedModelId,
                  modelOptions: modelOptions,
                  questionKinds: questionKinds,
                  selectedQuestionKindId: selectedQuestionKindId,
                  onModelChanged: onModelChanged,
                  onQuestionKindChanged: onQuestionKindChanged,
                  compact: true,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppChatStyle.panelInset,
        AppSpacing.md,
        AppChatStyle.panelInset,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppChatStyle.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('코칭', style: AppChatStyle.title),
                const SizedBox(height: 2),
                Text(
                  meta.modeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppChatStyle.caption,
                ),
              ],
            ),
          ),
          if (selectionStatusLabel != null && selectionStatusLabel!.trim().isNotEmpty)
            StatusPill(
              label: selectionStatusLabel!.trim(),
              icon: Icons.fact_check_outlined,
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }

  Widget _buildChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppChatStyle.panelInset),
        itemCount: meta.chips.length,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final ChatCoachChip chip = meta.chips[index];
          return ActionChip(
            label: Text(chip.label, style: AppChatStyle.chip),
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.outline),
            onPressed: isGenerating ? null : chip.onTap,
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.lg),
            ),
          );
        },
      ),
    );
  }
}
