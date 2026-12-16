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

/// 직장경력(인턴십) 전용 입력 화면 (고용 페이지형).
class InternshipExternalInputPanel extends StatefulWidget {
  const InternshipExternalInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueExperience,
  });

  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;

  @override
  State<InternshipExternalInputPanel> createState() =>
      _InternshipExternalInputPanelState();
}

class _InternshipExternalInputPanelState
    extends State<InternshipExternalInputPanel> {
  final TextEditingController _company = TextEditingController();
  final TextEditingController _department = TextEditingController();
  final TextEditingController _role = TextEditingController();
  final TextEditingController _duty = TextEditingController();
  final TextEditingController _leaveReason = TextEditingController();
  final TextEditingController _tech = TextEditingController();
  final TextEditingController _situation = TextEditingController();
  final TextEditingController _task = TextEditingController();
  final TextEditingController _action = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _learned = TextEditingController();
  final TextEditingController _competencyTags = TextEditingController();
  final TextEditingController _evidenceLinks = TextEditingController();
  String _employType = '인턴';
  String _workStatus = '재직중';
  DateTime? _start;
  DateTime? _end;

  static const List<String> _employTypes = [
    '인턴',
    '정규직',
    '계약직',
    '프리랜서',
    '기타',
  ];

  @override
  void dispose() {
    _company.dispose();
    _department.dispose();
    _role.dispose();
    _duty.dispose();
    _leaveReason.dispose();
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

  String get _composedTask {
    final String duty = _duty.text.trim();
    final String task = _task.text.trim();
    if (duty.isEmpty) {
      return task;
    }
    if (task.isEmpty) {
      return '담당업무: $duty';
    }
    return '담당업무: $duty\n$task';
  }

  String get _composedSituation {
    final String base = _situation.text.trim();
    final String leave = _leaveReason.text.trim();
    final String typeLine = '고용형태: $_employType · $_workStatus';
    if (_workStatus == '퇴사' && leave.isNotEmpty) {
      final String withLeave = '$typeLine · 퇴직사유: $leave';
      return base.isEmpty ? withLeave : '$withLeave\n$base';
    }
    return base.isEmpty ? typeLine : '$typeLine\n$base';
  }

  @override
  Widget build(BuildContext context) {
    final StarFieldHints hints =
        StarFieldHints.forSubtype(ExperienceSubtype.internship);
    final bool leftJob = _workStatus == '퇴사';

    return ExternalInputShell(
      subtype: ExperienceSubtype.internship,
      enabled: widget.enabled,
      onQueueExperience: widget.onQueueExperience,
      validate: () {
        if (_company.text.trim().isEmpty) {
          return '회사명을 입력해 주세요.';
        }
        return null;
      },
      buildExperience: () => ExternalExperienceFactory.internship(
        companyName: _company.text,
        department: _department.text,
        role: _role.text,
        techStackRaw: _tech.text,
        start: _start,
        end: leftJob ? _end : null,
        situation: _composedSituation,
        task: _composedTask,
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
            title: '고용형태',
            child: DropdownButtonFormField<String>(
              initialValue: _employType,
              decoration: externalFieldDecoration(label: '고용형태'),
              items: [
                for (final String opt in _employTypes)
                  DropdownMenuItem<String>(value: opt, child: Text(opt)),
              ],
              onChanged: widget.enabled
                  ? (String? v) {
                      if (v != null) {
                        setState(() => _employType = v);
                      }
                    }
                  : null,
            ),
          ),
          ExperienceFormSection(
            title: '근무기간',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceSegmentedControl(
                  label: '근무상태',
                  requiredMark: true,
                  options: const ['재직중', '퇴사'],
                  value: _workStatus,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() {
                    _workStatus = v;
                    if (v == '재직중') {
                      _end = null;
                    }
                  }),
                ),
                const SizedBox(height: 12),
                PeriodRangeFields(
                  start: _start,
                  end: _end,
                  enabled: widget.enabled,
                  sectionLabel: '',
                  startLabel: '입사일',
                  endLabel: leftJob ? '퇴사일' : '종료(선택)',
                  onStartChanged: (DateTime? d) => setState(() => _start = d),
                  onEndChanged: leftJob
                      ? (DateTime? d) => setState(() => _end = d)
                      : (_) {},
                  onClear: () => setState(() {
                    _start = null;
                    _end = null;
                  }),
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '회사 · 역할',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _company,
                      decoration: externalFieldDecoration(
                        label: '회사명',
                        hint: '회사명을 입력해 주세요',
                      ),
                    ),
                    TextField(
                      controller: _department,
                      decoration: externalFieldDecoration(
                        label: '부서',
                        hint: '부서명을 입력해 주세요',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _role,
                      decoration: externalFieldDecoration(
                        label: '직급',
                        hint: '직급을 입력해 주세요',
                      ),
                    ),
                    TextField(
                      controller: _duty,
                      decoration: externalFieldDecoration(
                        label: '담당업무',
                        hint: '담당업무를 입력해 주세요',
                      ),
                    ),
                  ],
                ),
                if (leftJob) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _leaveReason,
                    decoration: externalFieldDecoration(
                      label: '퇴직사유',
                      hint: '퇴직사유를 입력해 주세요',
                    ),
                  ),
                ],
              ],
            ),
          ),
          ExperienceFormSection(
            title: '업무요약 및 성과 (STAR)',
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
