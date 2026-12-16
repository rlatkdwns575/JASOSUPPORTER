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

/// 학내외활동(동아리) 전용 입력 화면 (고용 페이지형).
class ClubCampusInputPanel extends StatefulWidget {
  const ClubCampusInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueExperience,
  });

  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;

  @override
  State<ClubCampusInputPanel> createState() => _ClubCampusInputPanelState();
}

class _ClubCampusInputPanelState extends State<ClubCampusInputPanel> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _affiliation = TextEditingController();
  final TextEditingController _role = TextEditingController();
  final TextEditingController _scale = TextEditingController();
  final TextEditingController _situation = TextEditingController();
  final TextEditingController _task = TextEditingController();
  final TextEditingController _action = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _learned = TextEditingController();
  final TextEditingController _competencyTags = TextEditingController();
  final TextEditingController _evidenceLinks = TextEditingController();
  String _activityScope = '교내';
  String _status = '활동중';
  DateTime? _start;
  DateTime? _end;

  @override
  void dispose() {
    _name.dispose();
    _affiliation.dispose();
    _role.dispose();
    _scale.dispose();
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
    final String line = '범위: $_activityScope · 상태: $_status';
    return base.isEmpty ? line : '$line\n$base';
  }

  @override
  Widget build(BuildContext context) {
    final StarFieldHints hints =
        StarFieldHints.forSubtype(ExperienceSubtype.club);

    return CampusInputShell(
      subtype: ExperienceSubtype.club,
      enabled: widget.enabled,
      onQueueExperience: widget.onQueueExperience,
      validate: () {
        if (_name.text.trim().isEmpty) {
          return '활동명을 입력해 주세요.';
        }
        return null;
      },
      buildExperience: () => CampusExperienceFactory.club(
        clubName: _name.text,
        affiliation: _affiliation.text,
        role: _role.text,
        scale: _scale.text,
        start: _start,
        end: _status == '활동중' ? null : _end,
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
            title: '학내외활동',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceSegmentedControl(
                  label: '범위',
                  options: const ['교내', '교외'],
                  value: _activityScope,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _activityScope = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _name,
                  decoration: campusFieldDecoration(
                    label: '활동·동아리명',
                    hint: '활동명을 입력해 주세요',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _affiliation,
                      decoration: campusFieldDecoration(
                        label: '소속',
                        hint: '예: OO대학교',
                      ),
                    ),
                    TextField(
                      controller: _role,
                      decoration: campusFieldDecoration(
                        label: '역할',
                        hint: '예: 회장, 멤버',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _scale,
                  decoration: campusFieldDecoration(
                    label: '규모 (선택)',
                    hint: '예: 20명, 교내 연합',
                  ),
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '활동상태',
                  options: const ['활동중', '종료'],
                  value: _status,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() {
                    _status = v;
                    if (v == '활동중') {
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
              decoration: campusFieldDecoration,
            ),
          ),
        ],
      ),
    );
  }
}
