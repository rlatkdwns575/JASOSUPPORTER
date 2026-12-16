import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/experience/experience_form_layout.dart';
import 'package:jasosupporter/features/experience/experience_form_section.dart';
import 'package:jasosupporter/features/experience/experience_segmented_control.dart';
import 'package:jasosupporter/features/experience/experience_subtype.dart';
import 'package:jasosupporter/features/experience/experience_util_fields.dart';
import 'package:jasosupporter/features/experience/external/external_experience_factory.dart';
import 'package:jasosupporter/features/experience/external/external_input_shell.dart';
import 'package:jasosupporter/features/experience/external/external_star_fields.dart';
import 'package:jasosupporter/features/experience/period_range_fields.dart';
import 'package:jasosupporter/features/experience/star_field_hints.dart';
import 'package:flutter/material.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';

/// 교육이수(부트캠프) 전용 입력 화면 (고용 페이지형).
class BootcampExternalInputPanel extends StatefulWidget {
  const BootcampExternalInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueExperience,
  });

  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;

  @override
  State<BootcampExternalInputPanel> createState() =>
      _BootcampExternalInputPanelState();
}

class _BootcampExternalInputPanelState
    extends State<BootcampExternalInputPanel> {
  final TextEditingController _program = TextEditingController();
  final TextEditingController _operator = TextEditingController();
  final TextEditingController _track = TextEditingController();
  final TextEditingController _tech = TextEditingController();
  final TextEditingController _situation = TextEditingController();
  final TextEditingController _task = TextEditingController();
  final TextEditingController _action = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _learned = TextEditingController();
  final TextEditingController _competencyTags = TextEditingController();
  final TextEditingController _evidenceLinks = TextEditingController();
  String _completion = '수료';
  DateTime? _start;
  DateTime? _end;

  @override
  void dispose() {
    _program.dispose();
    _operator.dispose();
    _track.dispose();
    _tech.dispose();
    _situation.dispose();
    _task.dispose();
    _action.dispose();
    _result.dispose();
    _learned.dispose();
    _competencyTags.dispose();
    _evidenceLinks.dispose();
    super.dispose();
  }

  String get _composedSituation {
    final String base = _situation.text.trim();
    final String line = '이수상태: $_completion';
    return base.isEmpty ? line : '$line\n$base';
  }

  @override
  Widget build(BuildContext context) {
    final StarFieldHints hints =
        StarFieldHints.forSubtype(ExperienceSubtype.bootcamp);

    return ExternalInputShell(
      subtype: ExperienceSubtype.bootcamp,
      enabled: widget.enabled,
      onQueueExperience: widget.onQueueExperience,
      validate: () {
        if (_program.text.trim().isEmpty) {
          return '과정명을 입력해 주세요.';
        }
        return null;
      },
      buildExperience: () => ExternalExperienceFactory.bootcamp(
        programName: _program.text,
        operator: _operator.text,
        track: _track.text,
        techStackRaw: _tech.text,
        start: _start,
        end: _end,
        situation: _composedSituation,
        task: _task.text,
        action: _action.text,
        result: _result.text,
        learned: _learned.text,
        competencyTags: ExperienceUtilFields.splitCsv(_competencyTags.text),
        evidenceLinks: ExperienceUtilFields.splitCsv(_evidenceLinks.text),
      ),
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExperienceFormSection(
            title: '교육이수',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _program,
                  decoration: externalFieldDecoration(
                    label: '과정명',
                    hint: '과정명을 입력해 주세요',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _operator,
                      decoration: externalFieldDecoration(
                        label: '운영 기관',
                        hint: '예: OO코딩스쿨',
                      ),
                    ),
                    TextField(
                      controller: _track,
                      decoration: externalFieldDecoration(
                        label: '트랙·역할',
                        hint: '예: 풀스택',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '이수상태',
                  options: const ['수료', '수료예정', '중퇴', '수강중'],
                  value: _completion,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _completion = v),
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '기간',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PeriodRangeFields(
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
                const SizedBox(height: 8),
                PeriodShortcutChips(
                  start: _start,
                  enabled: widget.enabled,
                  shortcuts: const [
                    PeriodShortcut.oneSemester,
                    PeriodShortcut.oneYear,
                  ],
                  onApplyEnd: (DateTime end) => setState(() => _end = end),
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '상세 내용 (STAR)',
            child: ExternalStarFields(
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
              techStacks: _tech,
              decoration: externalFieldDecoration,
            ),
          ),
        ],
      ),
    );
  }
}
