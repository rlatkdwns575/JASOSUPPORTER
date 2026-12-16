import 'package:jasosupporter/app/career_shell_actions.dart';
import 'package:jasosupporter/app/shell_action_result.dart';
import 'package:jasosupporter/core/utils/api_error_message.dart';
import 'package:jasosupporter/core/utils/prompt_send.dart';
import 'package:jasosupporter/data/providers/career_providers.dart';
import 'package:jasosupporter/data/providers/chat_providers.dart';
import 'package:jasosupporter/data/providers/master_essay_selection_provider.dart';
import 'package:jasosupporter/domain/models/career_artifacts.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/data/services/prompt_builder.dart';
import 'package:jasosupporter/features/master_resume/essay_version_picker_dialog.dart';
import 'package:jasosupporter/features/master_resume/master_essay_prompt_planner.dart';
import 'package:jasosupporter/features/master_resume/master_resume_workspace.dart';
import 'package:jasosupporter/features/master_resume/master_resume_workspace_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 마스터 자소서 워크스페이스 + 저장/프롬프트 배선.
class MasterResumeShellHost extends ConsumerStatefulWidget {
  const MasterResumeShellHost({
    super.key,
    required this.workspace,
    required this.enabled,
    required this.onSendPrompt,
    required this.onApplyResult,
    required this.onSnack,
  });

  final MasterResumeWorkspaceController workspace;
  final bool enabled;
  final void Function(String prompt, {List<String> selectedExperienceIds})
      onSendPrompt;
  final void Function(ShellActionResult result) onApplyResult;
  final ValueChanged<String> onSnack;

  @override
  ConsumerState<MasterResumeShellHost> createState() =>
      _MasterResumeShellHostState();
}

class _MasterResumeShellHostState extends ConsumerState<MasterResumeShellHost> {
  bool _hydratedTargetJob = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _hydrateTargetJob());
  }

  Future<void> _hydrateTargetJob() async {
    if (_hydratedTargetJob || !mounted) {
      return;
    }
    if (widget.workspace.targetJobText.isNotEmpty) {
      _hydratedTargetJob = true;
      return;
    }
    try {
      final String? stored =
          await ref.read(careerShellActionsProvider).loadStoredTargetJob();
      if (!mounted || stored == null || stored.isEmpty) {
        _hydratedTargetJob = true;
        return;
      }
      if (widget.workspace.targetJobText.isEmpty) {
        widget.workspace.targetJob.text = stored;
      }
    } catch (_) {
      // hydrate 실패는 무시 — 사용자가 다시 설정할 수 있다.
    } finally {
      _hydratedTargetJob = true;
      if (mounted) {
        setState(() {});
      }
    }
  }

  void _runPlan(
    MasterEssayPromptPlan plan, {
    List<String> selectedExperienceIds = const [],
  }) {
    final String? prompt = resolvePromptToSend(
      canSend: plan.canSend,
      prompt: plan.prompt,
      errorMessage: plan.errorMessage,
      onError: widget.onSnack,
    );
    if (prompt == null) {
      return;
    }
    widget.onSendPrompt(prompt, selectedExperienceIds: selectedExperienceIds);
  }

  @override
  Widget build(BuildContext context) {
    final MasterEssayPromptPlanner planner =
        ref.read(masterEssayPromptPlannerProvider);
    final CareerShellActions actions = ref.read(careerShellActionsProvider);
    final List<Experience> experiences =
        ref.watch(experiencesProvider).value ?? const <Experience>[];
    final Map<int, int> versionCounts =
        ref.watch(essayVersionCountsProvider).value ?? const <int, int>{};

    return MasterResumeWorkspace(
      tabController: widget.workspace.tabController,
      qControllers: widget.workspace.qControllers,
      fullDraftController: widget.workspace.fullDraft,
      targetJobController: widget.workspace.targetJob,
      availableExperiences: experiences,
      savedVersionCounts: versionCounts,
      enabled: widget.enabled,
      onAiForQuestion: (int index0Based, List<String> selectedExperienceIds) {
        _runPlan(
          widget.workspace.questionDraftPlan(
            planner: planner,
            index0Based: index0Based,
            selectedExperienceIds: selectedExperienceIds,
          ),
          selectedExperienceIds: selectedExperienceIds,
        );
      },
      onAiExperienceMatch: (int index0Based) {
        _runPlan(
          planner.experienceMatch(
            index0Based: index0Based,
            targetJob: widget.workspace.targetJobText,
            experiences: [
              for (final Experience e in experiences)
                ExperienceSummaryLine(
                  id: e.id,
                  title: e.title,
                  organization: e.organization,
                  role: e.role,
                ),
            ],
          ),
          selectedExperienceIds: [for (final Experience e in experiences) e.id],
        );
      },
      onAiFullReview: () {
        _runPlan(
          widget.workspace.fullReviewPlan(planner: planner),
          selectedExperienceIds:
              ref.read(masterEssaySelectionProvider.notifier).allSelectedIds,
        );
      },
      onSaveEssayVersion: (
        int tabIndex,
        String body,
        List<String> selectedExperienceIds,
      ) async {
        widget.onApplyResult(
          await actions.saveMasterEssayVersion(
            tabIndex: tabIndex,
            body: body,
            selectedExperienceIds: selectedExperienceIds,
            targetJob: widget.workspace.targetJobText,
          ),
        );
      },
      onLoadEssayVersion: (int tabIndex) async {
        try {
          final List<EssayVersion> versions =
              await actions.listEssayVersions(tabIndex);
          if (!context.mounted) {
            return null;
          }
          if (versions.isEmpty) {
            widget.onSnack('불러올 저장 버전이 없습니다.');
            return null;
          }
          final EssayVersionPickerResult? result =
              await EssayVersionPickerDialog.show(
            context: context,
            versions: versions,
          );
          if (result == null || !context.mounted) {
            return null;
          }
          if (result.isDelete) {
            widget.onApplyResult(
              await actions.deleteEssayVersion(result.deleteId!),
            );
            return null;
          }
          final EssayVersion selected = result.version!;
          widget.workspace.applyDraft(tabIndex: tabIndex, text: selected.body);
          widget.onSnack('저장된 버전을 불러왔습니다.');
          return selected.sourceExperienceIds;
        } catch (e) {
          widget.onSnack(actionErrorMessage('자소서 버전 불러오기 실패', e));
          return null;
        }
      },
      onDeleteEssayVersions: (int tabIndex) async {
        final bool? confirmed = await showDialog<bool>(
          context: context,
          builder: (BuildContext ctx) {
            return AlertDialog(
              surfaceTintColor: Colors.transparent,
              title: const Text('저장본 삭제'),
              content: const Text('이 문항의 저장된 자소서와 모든 버전을 삭제할까요?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('취소'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('삭제'),
                ),
              ],
            );
          },
        );
        if (confirmed != true || !context.mounted) {
          return;
        }
        widget.onApplyResult(await actions.deleteMasterEssayForTab(tabIndex));
      },
    );
  }
}
