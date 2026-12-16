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

/// 자격증 스펙 전용 입력 화면 (고용 페이지형).
class CertificateSpecInputPanel extends StatefulWidget {
  const CertificateSpecInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueSpecs,
  });

  final bool enabled;
  final ValueChanged<List<SpecItem>>? onQueueSpecs;

  @override
  State<CertificateSpecInputPanel> createState() =>
      _CertificateSpecInputPanelState();
}

class _CertificateSpecInputPanelState extends State<CertificateSpecInputPanel> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _issuer = TextEditingController();
  final TextEditingController _score = TextEditingController();
  final TextEditingController _number = TextEditingController();
  final TextEditingController _evidence = TextEditingController();
  String _category = '자격증';
  DateTime? _acquired;
  DateTime? _expiry;

  static const List<String> _quickCerts = [
    '정보처리기사',
    'SQLD',
    'ADsP',
    '컴퓨터활용능력',
    '한국사능력검정',
  ];

  @override
  void dispose() {
    _name.dispose();
    _issuer.dispose();
    _score.dispose();
    _number.dispose();
    _evidence.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SpecInputShell(
      kind: SpecAddKind.certificate,
      enabled: widget.enabled,
      onQueueSpecs: widget.onQueueSpecs,
      validate: () {
        if (_name.text.trim().isEmpty) {
          return '자격증 이름을 입력해 주세요.';
        }
        return null;
      },
      buildItems: () => <SpecItem>[
        SpecItemFactory.certificate(
          name: _name.text,
          issuer: [
            _category,
            if (_issuer.text.trim().isNotEmpty) _issuer.text.trim(),
          ].join(' · '),
          score: _score.text,
          licenseNumber: _number.text,
          evidence: _evidence.text,
          acquired: _acquired,
          expiry: _expiry,
        ),
      ],
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExperienceFormSection(
            title: '자격·지식·기술',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExperienceSegmentedControl(
                  label: '구분',
                  options: const ['자격증', '컴퓨터활용'],
                  value: _category,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _category = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _name,
                  decoration: specFieldDecoration(
                    label: '자격증명',
                    hint: '자격증을 검색·입력해 주세요',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final String cert in _quickCerts)
                      ActionChip(
                        label: Text(cert, style: const TextStyle(fontSize: 12.5)),
                        onPressed: widget.enabled
                            ? () => setState(() => _name.text = cert)
                            : null,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _issuer,
                      decoration: specFieldDecoration(
                        label: '발급 기관',
                        hint: '예: 한국산업인력공단',
                      ),
                    ),
                    TextField(
                      controller: _score,
                      decoration: specFieldDecoration(
                        label: '급수·점수',
                        hint: '예: 1급, 합격',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _number,
                  decoration: specFieldDecoration(
                    label: '자격번호 (선택)',
                    hint: '공개해도 되는 번호만',
                  ),
                ),
              ],
            ),
          ),
          ExperienceFormSection(
            title: '취득·만료',
            child: PeriodRangeFields(
              start: _acquired,
              end: _expiry,
              enabled: widget.enabled,
              sectionLabel: '',
              startLabel: '취득일',
              endLabel: '만료일',
              onStartChanged: (DateTime? v) => setState(() => _acquired = v),
              onEndChanged: (DateTime? v) => setState(() => _expiry = v),
              onClear: () => setState(() {
                _acquired = null;
                _expiry = null;
              }),
            ),
          ),
          ExperienceFormSection(
            title: '증빙',
            bottomSpacing: 0,
            child: TextField(
              controller: _evidence,
              decoration: specFieldDecoration(
                label: '첨부·URL (선택)',
                hint: '첨부파일을 추가하거나 URL을 입력해 주세요',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
