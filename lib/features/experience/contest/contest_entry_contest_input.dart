import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/experience/contest/contest_experience_factory.dart';
import 'package:jasosupporter/features/experience/contest/contest_input_shell.dart';
import 'package:jasosupporter/features/experience/contest/contest_star_fields.dart';
import 'package:jasosupporter/features/experience/experience_form_layout.dart';
import 'package:jasosupporter/features/experience/experience_form_section.dart';
import 'package:jasosupporter/features/experience/experience_segmented_control.dart';
import 'package:jasosupporter/features/experience/experience_subtype.dart';
import 'package:jasosupporter/features/experience/experience_util_fields.dart';
import 'package:jasosupporter/features/experience/period_range_fields.dart';
import 'package:jasosupporter/features/experience/star_field_hints.dart';
import 'package:flutter/material.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';

/// 공모전 전용 입력 화면 (고용 페이지형).
class ContestEntryContestInputPanel extends StatefulWidget {
  const ContestEntryContestInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueExperience,
  });

  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;

  @override
  State<ContestEntryContestInputPanel> createState() =>
      _ContestEntryContestInputPanelState();
}

class _ContestEntryContestInputPanelState
    extends State<ContestEntryContestInputPanel> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _organizer = TextEditingController();
  final TextEditingController _role = TextEditingController();
  final TextEditingController _outcome = TextEditingController();
  final TextEditingController _evidenceLinks = TextEditingController();
  final TextEditingController _situation = TextEditingController();
  final TextEditingController _task = TextEditingController();
  final TextEditingController _action = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _learned = TextEditingController();
  final TextEditingController _competencyTags = TextEditingController();
  String _participation = '팀';
  String _stage = '제출';
  DateTime? _start;
  DateTime? _end;

  @override
  void dispose() {
    _name.dispose();
    _organizer.dispose();
    _role.dispose();
    _outcome.dispose();
    _evidenceLinks.dispose();
    _situation.dispose();
    _task.dispose();
    _action.dispose();
    _result.dispose();
    _learned.dispose();
    _competencyTags.dispose();
    super.dispose();
  }

  String get _composedSituation {
    final String base = _situation.text.trim();
    final String line = '참가: $_participation · 단계: $_stage';
    return base.isEmpty ? line : '$line\n$base';
  }

  @override
  Widget build(BuildContext context) {
    final StarFieldHints hints =
        StarFieldHints.forSubtype(ExperienceSubtype.contestEntry);

    return ContestInputShell(
      subtype: ExperienceSubtype.contestEntry,
      enabled: widget.enabled,
      onQueueExperience: widget.onQueueExperience,
      validate: () {
        if (_name.text.trim().isEmpty) {
          return '공모전 명칭을 입력해 주세요.';
        }
        return null;
      },
      buildExperience: () => ContestExperienceFactory.contestEntry(
        contestName: _name.text,
        organizer: _organizer.text,
        participation: _participation,
        role: _role.text,
        outcome: _outcome.text.trim().isEmpty ? _stage : _outcome.text,
        evidenceRaw: _evidenceLinks.text,
        start: _start,
        end: _end,
        situation: _composedSituation,
        task: _task.text,
        action: _action.text,
        result: _result.text,
        learned: _learned.text,
        competencyTags: ExperienceUtilFields.splitCsv(_competencyTags.text),
      ),
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExperienceFormSection(
            title: '공모전',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _name,
                  decoration: contestFieldDecoration(
                    label: '공모전 명칭',
                    hint: '예: OO 아이디어 공모전',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _organizer,
                  decoration: contestFieldDecoration(
                    label: '주최·주관 (선택)',
                    hint: '예: OO재단',
                  ),
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '참가 형태',
                  options: const ['팀', '개인'],
                  value: _participation,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _participation = v),
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '진행 단계',
                  options: const ['준비', '제출', '본선', '결과'],
                  value: _stage,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _stage = v),
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _role,
                      decoration: contestFieldDecoration(
                        label: '역할 · 담당',
                        hint: '예: 기획, 발표',
                      ),
                    ),
                    TextField(
                      controller: _outcome,
                      decoration: contestFieldDecoration(
                        label: '결과 (선택)',
                        hint: '예: 장려상, 미수상',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '기간',
            child: PeriodRangeFields(
              start: _start,
              end: _end,
              enabled: widget.enabled,
              sectionLabel: '',
              startLabel: '시작',
              endLabel: '종료',
              onStartChanged: (DateTime? d) => setState(() => _start = d),
              onEndChanged: (DateTime? d) => setState(() => _end = d),
              onClear: () => setState(() {
                _start = null;
                _end = null;
              }),
            ),
          ),
          ExperienceFormSection(
            title: '상세 내용 (STAR)',
            child: ContestStarFields(
              situation: _situation,
              task: _task,
              action: _action,
              result: _result,
              learned: _learned,
              hints: hints,
            ),
          ),
          ExperienceFormSection(
            title: '활용 정보',
            bottomSpacing: 0,
            child: ExperienceUtilFields(
              competencyTags: _competencyTags,
              evidenceLinks: _evidenceLinks,
              decoration: contestFieldDecoration,
            ),
          ),
        ],
      ),
    );
  }
}
