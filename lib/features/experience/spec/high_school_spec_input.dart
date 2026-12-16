import 'package:jasosupporter/domain/models/spec_item.dart';
import 'package:jasosupporter/features/experience/experience_form_layout.dart';
import 'package:jasosupporter/features/experience/experience_form_section.dart';
import 'package:jasosupporter/features/experience/experience_segmented_control.dart';
import 'package:jasosupporter/features/experience/period_range_fields.dart';
import 'package:jasosupporter/features/experience/spec/item_factory.dart';
import 'package:jasosupporter/features/experience/spec/spec_input_shell.dart';
import 'package:jasosupporter/features/experience/spec_kind.dart';
import 'package:flutter/material.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';

/// 고등학교 스펙 전용 입력 화면 (고용 페이지형).
class HighSchoolSpecInputPanel extends StatefulWidget {
  const HighSchoolSpecInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueSpecs,
  });

  final bool enabled;
  final ValueChanged<List<SpecItem>>? onQueueSpecs;

  @override
  State<HighSchoolSpecInputPanel> createState() =>
      _HighSchoolSpecInputPanelState();
}

class _HighSchoolSpecInputPanelState extends State<HighSchoolSpecInputPanel> {
  final TextEditingController _school = TextEditingController();
  final TextEditingController _track = TextEditingController();
  final TextEditingController _region = TextEditingController();
  String _status = '졸업';
  String _dayNight = '주간';
  DateTime? _start;
  DateTime? _end;

  static const List<String> _statusOptions = [
    '졸업',
    '졸업예정',
    '중퇴',
    '휴학',
    '재학',
  ];

  @override
  void dispose() {
    _school.dispose();
    _track.dispose();
    _region.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SpecInputShell(
      kind: SpecAddKind.highSchool,
      enabled: widget.enabled,
      onQueueSpecs: widget.onQueueSpecs,
      validate: () {
        if (_school.text.trim().isEmpty) {
          return '학교명을 입력해 주세요.';
        }
        return null;
      },
      buildItems: () {
        final String detail = [
          if (_track.text.trim().isNotEmpty) _track.text.trim(),
          if (_region.text.trim().isNotEmpty) _region.text.trim(),
          _dayNight,
        ].join(' · ');
        return <SpecItem>[
          SpecItemFactory.school(
            kind: SpecAddKind.highSchool,
            schoolName: _school.text,
            detail: detail,
            status: _status,
            start: _start,
            end: _end,
          ),
        ];
      },
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExperienceFormSection(
            title: '졸업구분',
            child: ExperienceSegmentedControl(
              label: '졸업구분',
              requiredMark: true,
              options: _statusOptions,
              value: _status,
              enabled: widget.enabled,
              onChanged: (String v) => setState(() => _status = v),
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
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _region,
                      decoration: specFieldDecoration(
                        label: '학교소재지',
                        hint: '예: 서울',
                      ),
                    ),
                    TextField(
                      controller: _track,
                      decoration: specFieldDecoration(
                        label: '계열',
                        hint: '계열을 선택·입력',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '주야',
                  options: const ['주간', '야간'],
                  value: _dayNight,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _dayNight = v),
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '재학기간',
            bottomSpacing: 0,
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
                    PeriodShortcut.twoYears,
                    PeriodShortcut.threeYears,
                  ],
                  onApplyEnd: (DateTime end) => setState(() => _end = end),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
