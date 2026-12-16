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

/// 봉사 스펙 전용 입력 화면 (고용 페이지형).
class VolunteerSpecInputPanel extends StatefulWidget {
  const VolunteerSpecInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueSpecs,
  });

  final bool enabled;
  final ValueChanged<List<SpecItem>>? onQueueSpecs;

  @override
  State<VolunteerSpecInputPanel> createState() =>
      _VolunteerSpecInputPanelState();
}

class _VolunteerSpecInputPanelState extends State<VolunteerSpecInputPanel> {
  final TextEditingController _organization = TextEditingController();
  final TextEditingController _activity = TextEditingController();
  final TextEditingController _hours = TextEditingController();
  final TextEditingController _note = TextEditingController();
  String _status = '종료';
  DateTime? _start;
  DateTime? _end;

  @override
  void dispose() {
    _organization.dispose();
    _activity.dispose();
    _hours.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SpecInputShell(
      kind: SpecAddKind.volunteer,
      enabled: widget.enabled,
      onQueueSpecs: widget.onQueueSpecs,
      validate: () {
        if (_organization.text.trim().isEmpty) {
          return '기관·활동명을 입력해 주세요.';
        }
        return null;
      },
      buildItems: () => <SpecItem>[
        SpecItemFactory.volunteer(
          organizationOrTitle: _organization.text,
          activity: _activity.text,
          hours: _hours.text,
          note: [
            '상태: $_status',
            if (_note.text.trim().isNotEmpty) _note.text.trim(),
          ].join(' · '),
          start: _start,
          end: _status == '활동중' ? null : _end,
        ),
      ],
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExperienceFormSection(
            title: '봉사활동',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _organization,
                  decoration: specFieldDecoration(
                    label: '기관·활동명',
                    hint: '기관·활동명을 입력해 주세요',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _activity,
                      decoration: specFieldDecoration(
                        label: '활동 내용',
                        hint: '예: 학습 멘토링',
                      ),
                    ),
                    TextField(
                      controller: _hours,
                      decoration: specFieldDecoration(
                        label: '누적 시간',
                        hint: '예: 120시간',
                      ),
                    ),
                  ],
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
              onStartChanged: (DateTime? v) => setState(() => _start = v),
              onEndChanged: _status == '종료'
                  ? (DateTime? v) => setState(() => _end = v)
                  : (_) {},
              onClear: () => setState(() {
                _start = null;
                _end = null;
              }),
            ),
          ),
          ExperienceFormSection(
            title: '메모',
            bottomSpacing: 0,
            child: TextField(
              controller: _note,
              decoration: specFieldDecoration(
                label: '메모 (선택)',
                hint: '역할, 증빙 위치 등',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
