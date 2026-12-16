import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/experience/campus/campus_experience_factory.dart';
import 'package:jasosupporter/features/experience/campus/campus_input_shell.dart';
import 'package:jasosupporter/features/experience/campus/campus_star_fields.dart';
import 'package:jasosupporter/features/experience/experience_form_layout.dart';
import 'package:jasosupporter/features/experience/experience_form_section.dart';
import 'package:jasosupporter/features/experience/experience_segmented_control.dart';
import 'package:jasosupporter/features/experience/experience_subtype.dart';
import 'package:jasosupporter/features/experience/experience_util_fields.dart';
import 'package:jasosupporter/features/experience/period_range_fields.dart';
import 'package:jasosupporter/features/experience/star_field_hints.dart';
import 'package:flutter/material.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';

/// 수업 프로젝트 전용 입력 화면 (고용 페이지형).
class ClassProjectCampusInputPanel extends StatefulWidget {
  const ClassProjectCampusInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueExperience,
  });

  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;

  @override
  State<ClassProjectCampusInputPanel> createState() =>
      _ClassProjectCampusInputPanelState();
}

class _ClassProjectCampusInputPanelState
    extends State<ClassProjectCampusInputPanel> {
  final TextEditingController _project = TextEditingController();
  final TextEditingController _course = TextEditingController();
  final TextEditingController _role = TextEditingController();
  final TextEditingController _tech = TextEditingController();
  final TextEditingController _situation = TextEditingController();
  final TextEditingController _task = TextEditingController();
  final TextEditingController _action = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _learned = TextEditingController();
  final TextEditingController _competencyTags = TextEditingController();
  final TextEditingController _evidenceLinks = TextEditingController();
  String _form = '팀';
  String _status = '진행중';
  DateTime? _start;
  DateTime? _end;

  String get _composedRole {
    final String detail = _role.text.trim();
    return detail.isEmpty ? _form : '$_form · $detail';
  }

  String get _composedSituation {
    final String base = _situation.text.trim();
    final String line = '형태: $_form · 상태: $_status';
    return base.isEmpty ? line : '$line\n$base';
  }

  @override
  void dispose() {
    _project.dispose();
    _course.dispose();
    _role.dispose();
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

  @override
  Widget build(BuildContext context) {
    final StarFieldHints hints =
        StarFieldHints.forSubtype(ExperienceSubtype.classProject);

    return CampusInputShell(
      subtype: ExperienceSubtype.classProject,
      enabled: widget.enabled,
      onQueueExperience: widget.onQueueExperience,
      validate: () {
        if (_project.text.trim().isEmpty) {
          return '프로젝트 이름을 입력해 주세요.';
        }
        return null;
      },
      buildExperience: () => CampusExperienceFactory.classProject(
        projectName: _project.text,
        courseName: _course.text,
        role: _composedRole,
        techStackRaw: _tech.text,
        start: _start,
        end: _status == '진행중' ? null : _end,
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
            title: '수업 프로젝트',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceSegmentedControl(
                  label: '형태',
                  options: const ['팀', '개인'],
                  value: _form,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _form = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _project,
                  decoration: campusFieldDecoration(
                    label: '프로젝트 이름',
                    hint: '예: 캡스톤 웹 서비스, 팀 과제',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _course,
                      decoration: campusFieldDecoration(
                        label: '수업 이름',
                        hint: '예: 소프트웨어공학, 데이터베이스',
                      ),
                    ),
                    TextField(
                      controller: _role,
                      decoration: campusFieldDecoration(
                        label: '역할 · 담당',
                        hint: '예: 프론트엔드, 발표',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '진행상태',
                  options: const ['진행중', '종료'],
                  value: _status,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() {
                    _status = v;
                    if (v == '진행중') {
                      _end = null;
                    }
                  }),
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
              endLabel: _status == '종료' ? '종료' : '종료(선택)',
              onStartChanged: (DateTime? d) => setState(() => _start = d),
              onEndChanged: _status == '종료'
                  ? (DateTime? d) => setState(() => _end = d)
                  : (_) {},
              onClear: () => setState(() {
                _start = null;
                _end = null;
              }),
            ),
          ),
          ExperienceFormSection(
            title: '상세 내용 (STAR)',
            child: CampusStarFields(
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
              decoration: campusFieldDecoration,
            ),
          ),
        ],
      ),
    );
  }
}
