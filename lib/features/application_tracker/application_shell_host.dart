import 'package:jasosupporter/app/career_shell_actions.dart';
import 'package:jasosupporter/app/shell_action_result.dart';
import 'package:jasosupporter/data/providers/career_providers.dart';
import 'package:jasosupporter/domain/models/career_artifacts.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/application_tracker/application_panel.dart';
import 'package:jasosupporter/features/application_tracker/application_record_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 지원 관리 워크스페이스 + provider/액션 배선.
class ApplicationShellHost extends ConsumerWidget {
  const ApplicationShellHost({
    super.key,
    required this.enabled,
    required this.onApplyResult,
  });

  final bool enabled;
  final void Function(ShellActionResult result) onApplyResult;

  Future<void> _createApplication(
    BuildContext context,
    CareerShellActions actions,
    List<Experience> experiences,
    List<InterviewAnswer> interviewAnswers,
  ) async {
    final List<EssayVersion> essayVersions = await actions.listAllEssayVersions();
    if (!context.mounted) {
      return;
    }
    await ApplicationRecordDialogs.showCreate(
      context: context,
      experiences: experiences,
      essayVersions: essayVersions,
      interviewAnswers: interviewAnswers,
      onSave: (ApplicationRecord record) async {
        final ShellActionResult result =
            await actions.saveApplicationRecord(record, isEdit: false);
        onApplyResult(result);
        if (result.isError) {
          throw StateError(result.snack ?? '지원 기록 저장 실패');
        }
      },
    );
  }

  Future<void> _editApplication(
    BuildContext context,
    CareerShellActions actions,
    ApplicationRecord record,
    List<Experience> experiences,
    List<InterviewAnswer> interviewAnswers,
  ) async {
    final List<EssayVersion> essayVersions = await actions.listAllEssayVersions();
    if (!context.mounted) {
      return;
    }
    await ApplicationRecordDialogs.showEdit(
      context: context,
      record: record,
      experiences: experiences,
      essayVersions: essayVersions,
      interviewAnswers: interviewAnswers,
      onSave: (ApplicationRecord next) async {
        final ShellActionResult result =
            await actions.saveApplicationRecord(next, isEdit: true);
        onApplyResult(result);
        if (result.isError) {
          throw StateError(result.snack ?? '지원 기록 수정 실패');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final CareerShellActions actions = ref.read(careerShellActionsProvider);
    final List<Experience> experiences =
        ref.watch(experiencesProvider).value ?? const <Experience>[];
    final List<ApplicationRecord> records =
        ref.watch(applicationRecordsProvider).value ??
            const <ApplicationRecord>[];
    final List<InterviewAnswer> interviewAnswers =
        ref.watch(interviewAnswersProvider).value ?? const <InterviewAnswer>[];

    return ApplicationPanel(
      experiences: experiences,
      applicationRecords: records,
      enabled: enabled,
      onCreateApplicationRecord: () =>
          _createApplication(context, actions, experiences, interviewAnswers),
      onDeleteApplicationRecord: (ApplicationRecord record) async {
        onApplyResult(await actions.deleteApplicationRecord(record.id));
      },
      onEditApplicationRecord: (ApplicationRecord record) =>
          _editApplication(context, actions, record, experiences, interviewAnswers),
    );
  }
}
