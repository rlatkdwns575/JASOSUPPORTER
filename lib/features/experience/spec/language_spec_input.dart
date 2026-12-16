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

/// 어학 성적 스펙 전용 입력 화면 (고용 페이지형).
class LanguageSpecInputPanel extends StatefulWidget {
  const LanguageSpecInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueSpecs,
  });

  final bool enabled;
  final ValueChanged<List<SpecItem>>? onQueueSpecs;

  @override
  State<LanguageSpecInputPanel> createState() => _LanguageSpecInputPanelState();
}

class _LanguageSpecInputPanelState extends State<LanguageSpecInputPanel> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _score = TextEditingController();
  final TextEditingController _issuer = TextEditingController();
  String _kind = '공인시험';
  DateTime? _taken;
  DateTime? _expiry;

  static const List<String> _quickExams = [
    'TOEIC',
    'TOEFL',
    'OPIc',
    'IELTS',
    'JLPT',
    'HSK',
  ];

  @override
  void dispose() {
    _name.dispose();
    _score.dispose();
    _issuer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SpecInputShell(
      kind: SpecAddKind.language,
      enabled: widget.enabled,
      onQueueSpecs: widget.onQueueSpecs,
      validate: () {
        if (_name.text.trim().isEmpty) {
          return '시험을 입력해 주세요.';
        }
        if (_score.text.trim().isEmpty) {
          return '점수·등급을 입력해 주세요.';
        }
        return null;
      },
      buildItems: () => <SpecItem>[
        SpecItemFactory.language(
          name: _name.text,
          score: _score.text,
          issuer: [
            _kind,
            if (_issuer.text.trim().isNotEmpty) _issuer.text.trim(),
          ].join(' · '),
          taken: _taken,
          expiry: _expiry,
        ),
      ],
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExperienceFormSection(
            title: '어학',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceSegmentedControl(
                  label: '유형',
                  options: const ['공인시험', '활용능력'],
                  value: _kind,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _kind = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _name,
                  decoration: specFieldDecoration(
                    label: '시험',
                    hint: '시험을 검색·입력해 주세요',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final String exam in _quickExams)
                      ActionChip(
                        label: Text(exam, style: const TextStyle(fontSize: 12.5)),
                        onPressed: widget.enabled
                            ? () => setState(() => _name.text = exam)
                            : null,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _score,
                      decoration: specFieldDecoration(
                        label: '점수·등급',
                        hint: '예: 850, IH, N2',
                      ),
                    ),
                    TextField(
                      controller: _issuer,
                      decoration: specFieldDecoration(
                        label: '주관 기관 (선택)',
                        hint: '예: ETS',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '응시·유효',
            bottomSpacing: 0,
            child: PeriodRangeFields(
              start: _taken,
              end: _expiry,
              enabled: widget.enabled,
              sectionLabel: '',
              startLabel: '응시일',
              endLabel: '유효기간',
              onStartChanged: (DateTime? v) => setState(() => _taken = v),
              onEndChanged: (DateTime? v) => setState(() => _expiry = v),
              onClear: () => setState(() {
                _taken = null;
                _expiry = null;
              }),
            ),
          ),
        ],
      ),
    );
  }
}
