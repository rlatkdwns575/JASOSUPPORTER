import 'package:jasosupporter/domain/models/spec_item.dart';
import 'package:jasosupporter/features/experience/experience_form_section.dart';
import 'package:jasosupporter/features/experience/experience_segmented_control.dart';
import 'package:jasosupporter/features/experience/period_range_fields.dart';
import 'package:jasosupporter/features/experience/spec/item_factory.dart';
import 'package:jasosupporter/features/experience/spec/spec_gpa_fields.dart';
import 'package:jasosupporter/features/experience/spec/spec_input_shell.dart';
import 'package:jasosupporter/features/experience/spec_kind.dart';
import 'package:flutter/material.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';

/// 대학원 스펙 전용 입력 화면 (고용 페이지형).
class GradSchoolSpecInputPanel extends StatefulWidget {
  const GradSchoolSpecInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueSpecs,
  });

  final bool enabled;
  final ValueChanged<List<SpecItem>>? onQueueSpecs;

  @override
  State<GradSchoolSpecInputPanel> createState() =>
      _GradSchoolSpecInputPanelState();
}

class _GradSchoolSpecInputPanelState extends State<GradSchoolSpecInputPanel> {
  final TextEditingController _school = TextEditingController();
  final TextEditingController _major = TextEditingController();
  final TextEditingController _region = TextEditingController();
  final TextEditingController _research = TextEditingController();
  final TextEditingController _gpaScore = TextEditingController();
  final TextEditingController _gpaOther = TextEditingController();
  String _degree = '석사';
  String _status = '졸업';
  String _admission = '입학';
  String _campus = '본교';
  String _gpaFullMark = '4.5';
  DateTime? _start;
  DateTime? _end;

  static const List<String> _statusOptions = [
    '졸업',
    '졸업예정',
    '수료',
    '중퇴',
    '휴학',
    '재학',
  ];

  @override
  void dispose() {
    _school.dispose();
    _major.dispose();
    _region.dispose();
    _research.dispose();
    _gpaScore.dispose();
    _gpaOther.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SpecGpaFields gpaFields = SpecGpaFields(
      score: _gpaScore,
      fullMarkChoice: _gpaFullMark,
      fullMarkOther: _gpaOther,
      enabled: widget.enabled,
      onFullMarkChanged: (String v) => setState(() => _gpaFullMark = v),
    );

    return SpecInputShell(
      kind: SpecAddKind.gradSchool,
      enabled: widget.enabled,
      onQueueSpecs: widget.onQueueSpecs,
      validate: () {
        if (_school.text.trim().isEmpty) {
          return '학교명을 입력해 주세요.';
        }
        if (_major.text.trim().isEmpty) {
          return '전공을 입력해 주세요.';
        }
        if (_gpaFullMark == '기타' &&
            _gpaScore.text.trim().isNotEmpty &&
            _gpaOther.text.trim().isEmpty) {
          return '만점 기준을 입력해 주세요.';
        }
        return null;
      },
      buildItems: () {
        final List<SpecItem> items = <SpecItem>[
          SpecItemFactory.school(
            kind: SpecAddKind.gradSchool,
            schoolName: _school.text,
            detail: [
              _degree,
              _campus,
              if (_region.text.trim().isNotEmpty) _region.text.trim(),
              _major.text.trim(),
              _admission,
              if (_research.text.trim().isNotEmpty)
                '연구 ${_research.text.trim()}',
            ].join(' · '),
            status: _status,
            start: _start,
            end: _end,
          ),
        ];
        final SpecItem? gpa = gpaFields.buildItem();
        if (gpa != null) {
          items.add(gpa);
        }
        return items;
      },
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExperienceFormSection(
            title: '학위구분',
            child: ExperienceSegmentedControl(
              label: '학위구분',
              requiredMark: true,
              options: const ['석사', '박사'],
              value: _degree,
              enabled: widget.enabled,
              onChanged: (String v) => setState(() => _degree = v),
            ),
          ),
          ExperienceFormSection(
            title: '학교정보',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _school,
                  decoration: specFieldDecoration(
                    label: '학교명',
                    hint: '학교명을 입력해 주세요',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _region,
                  decoration: specFieldDecoration(
                    label: '학교소재지',
                    hint: '예: 서울',
                  ),
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '캠퍼스',
                  options: const ['본교', '분교'],
                  value: _campus,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _campus = v),
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '재학기간',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PeriodRangeFields(
                  start: _start,
                  end: _end,
                  enabled: widget.enabled,
                  sectionLabel: '',
                  startLabel: '입학일',
                  endLabel: '졸업일',
                  onStartChanged: (DateTime? v) => setState(() => _start = v),
                  onEndChanged: (DateTime? v) => setState(() => _end = v),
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
                    PeriodShortcut.twoYears,
                  ],
                  onApplyEnd: (DateTime end) => setState(() => _end = end),
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '졸업·입학',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceSegmentedControl(
                  label: '졸업구분',
                  requiredMark: true,
                  options: _statusOptions,
                  value: _status,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _status = v),
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '입학구분',
                  requiredMark: true,
                  options: const ['입학', '편입'],
                  value: _admission,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _admission = v),
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '전공 · 학점',
            bottomSpacing: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _major,
                  decoration: specFieldDecoration(
                    label: '전공',
                    hint: '예: 인공지능학과',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _research,
                  decoration: specFieldDecoration(
                    label: '연구 주제 (선택)',
                    hint: '예: 추천 시스템',
                  ),
                ),
                const SizedBox(height: 12),
                gpaFields,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
