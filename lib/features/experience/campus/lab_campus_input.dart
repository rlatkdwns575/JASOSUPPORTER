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

/// 연구실 전용 입력 화면 (고용 페이지형).
class LabCampusInputPanel extends StatefulWidget {
  const LabCampusInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueExperience,
  });

  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;

  @override
  State<LabCampusInputPanel> createState() => _LabCampusInputPanelState();
}

class _LabCampusInputPanelState extends State<LabCampusInputPanel> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _professor = TextEditingController();
  final TextEditingController _roleDetail = TextEditingController();
  final TextEditingController _topic = TextEditingController();
  final TextEditingController _situation = TextEditingController();
  final TextEditingController _task = TextEditingController();
  final TextEditingController _action = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _learned = TextEditingController();
  final TextEditingController _competencyTags = TextEditingController();
  final TextEditingController _evidenceLinks = TextEditingController();
  String _roleType = '학부연구생';
  String _status = '참여중';
  DateTime? _start;
  DateTime? _end;

  String get _composedRole {
    final String detail = _roleDetail.text.trim();
    return detail.isEmpty ? _roleType : '$_roleType · $detail';
  }

  String get _composedSituation {
    final String base = _situation.text.trim();
    final String line = '참여형태: $_roleType · 상태: $_status';
    return base.isEmpty ? line : '$line\n$base';
  }

  @override
  void dispose() {
    _name.dispose();
    _professor.dispose();
    _roleDetail.dispose();
    _topic.dispose();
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
        StarFieldHints.forSubtype(ExperienceSubtype.lab);

    return CampusInputShell(
      subtype: ExperienceSubtype.lab,
      enabled: widget.enabled,
      onQueueExperience: widget.onQueueExperience,
      validate: () {
        if (_name.text.trim().isEmpty) {
          return '연구실 이름을 입력해 주세요.';
        }
        return null;
      },
      buildExperience: () => CampusExperienceFactory.lab(
        labName: _name.text,
        professor: _professor.text,
        role: _composedRole,
        researchTopic: _topic.text,
        start: _start,
        end: _status == '참여중' ? null : _end,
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
            title: '연구실',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceSegmentedControl(
                  label: '참여 형태',
                  options: const ['학부연구생', '대학원생', '인턴', '기타'],
                  value: _roleType,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _roleType = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _name,
                  decoration: campusFieldDecoration(
                    label: '연구실 이름',
                    hint: '예: HCI Lab, 데이터마이닝 연구실',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _professor,
                      decoration: campusFieldDecoration(
                        label: '지도교수 (선택)',
                        hint: '예: OO 교수님',
                      ),
                    ),
                    TextField(
                      controller: _roleDetail,
                      decoration: campusFieldDecoration(
                        label: '담당 (선택)',
                        hint: '예: 실험·데이터 정리',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _topic,
                  decoration: campusFieldDecoration(
                    label: '연구 주제 (선택)',
                    hint: '예: 추천 시스템, 센서 데이터 분석',
                  ),
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '참여상태',
                  options: const ['참여중', '종료'],
                  value: _status,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() {
                    _status = v;
                    if (v == '참여중') {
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
