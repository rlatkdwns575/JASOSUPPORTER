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
import 'package:flutter/services.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';

/// 외부 프로젝트 전용 입력 화면 (고용 페이지형).
class ExternalProjectExternalInputPanel extends StatefulWidget {
  const ExternalProjectExternalInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueExperience,
  });

  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;

  @override
  State<ExternalProjectExternalInputPanel> createState() =>
      _ExternalProjectExternalInputPanelState();
}

class _ExternalProjectExternalInputPanelState
    extends State<ExternalProjectExternalInputPanel> {
  final TextEditingController _project = TextEditingController();
  final TextEditingController _workplace = TextEditingController();
  final TextEditingController _role = TextEditingController();
  final TextEditingController _contribution = TextEditingController();
  final TextEditingController _tech = TextEditingController();
  final TextEditingController _evidenceLinks = TextEditingController();
  final TextEditingController _situation = TextEditingController();
  final TextEditingController _task = TextEditingController();
  final TextEditingController _action = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _learned = TextEditingController();
  final TextEditingController _competencyTags = TextEditingController();
  String _contribMode = '팀';
  DateTime? _start;
  DateTime? _end;

  @override
  void dispose() {
    _project.dispose();
    _workplace.dispose();
    _role.dispose();
    _contribution.dispose();
    _tech.dispose();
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
    final String pct = _contribution.text.trim();
    final String modeLine = pct.isEmpty
        ? '기여: $_contribMode'
        : '기여: $_contribMode $pct%';
    return base.isEmpty ? modeLine : '$modeLine\n$base';
  }

  @override
  Widget build(BuildContext context) {
    final StarFieldHints hints =
        StarFieldHints.forSubtype(ExperienceSubtype.externalProject);

    return ExternalInputShell(
      subtype: ExperienceSubtype.externalProject,
      enabled: widget.enabled,
      onQueueExperience: widget.onQueueExperience,
      validate: () {
        if (_project.text.trim().isEmpty) {
          return '프로젝트명을 입력해 주세요.';
        }
        return null;
      },
      buildExperience: () => ExternalExperienceFactory.externalProject(
        projectName: _project.text,
        teamOrClient: _workplace.text,
        role: _role.text,
        techStackRaw: _tech.text,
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
            title: '프로젝트',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _project,
                      decoration: externalFieldDecoration(
                        label: '프로젝트명',
                        hint: '프로젝트명을 입력해 주세요',
                      ),
                    ),
                    TextField(
                      controller: _workplace,
                      decoration: externalFieldDecoration(
                        label: '근무처',
                        hint: '근무처를 입력해 주세요',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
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
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _role,
                  decoration: externalFieldDecoration(
                    label: '참여역할',
                    hint: '참여역할을 입력해 주세요',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ExperienceSegmentedControl(
                        label: '기여도',
                        options: const ['팀', '개인'],
                        value: _contribMode,
                        enabled: widget.enabled,
                        onChanged: (String v) =>
                            setState(() => _contribMode = v),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: TextField(
                        controller: _contribution,
                        enabled: widget.enabled,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        decoration: externalFieldDecoration(
                          label: '비율',
                          hint: '%',
                        ),
                      ),
                    ),
                  ],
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
