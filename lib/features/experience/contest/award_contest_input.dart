import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/experience/contest/contest_experience_factory.dart';
import 'package:jasosupporter/features/experience/contest/contest_input_shell.dart';
import 'package:jasosupporter/features/experience/contest/contest_star_fields.dart';
import 'package:jasosupporter/features/experience/experience_form_layout.dart';
import 'package:jasosupporter/features/experience/experience_form_section.dart';
import 'package:jasosupporter/features/experience/experience_segmented_control.dart';
import 'package:jasosupporter/features/experience/experience_subtype.dart';
import 'package:jasosupporter/features/experience/experience_util_fields.dart';
import 'package:jasosupporter/features/experience/period_range_fields.dart';
import 'package:jasosupporter/features/experience/star_field_hints.dart';
import 'package:flutter/material.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';

/// 수상 전용 입력 화면 (고용 페이지형).
class AwardContestInputPanel extends StatefulWidget {
  const AwardContestInputPanel({
    super.key,
    this.enabled = true,
    this.onQueueExperience,
  });

  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;

  @override
  State<AwardContestInputPanel> createState() => _AwardContestInputPanelState();
}

class _AwardContestInputPanelState extends State<AwardContestInputPanel> {
  final TextEditingController _event = TextEditingController();
  final TextEditingController _organizer = TextEditingController();
  final TextEditingController _award = TextEditingController();
  final TextEditingController _role = TextEditingController();
  final TextEditingController _situation = TextEditingController();
  final TextEditingController _task = TextEditingController();
  final TextEditingController _action = TextEditingController();
  final TextEditingController _result = TextEditingController();
  final TextEditingController _learned = TextEditingController();
  final TextEditingController _competencyTags = TextEditingController();
  final TextEditingController _evidenceLinks = TextEditingController();
  String _participation = '팀';
  DateTime? _start;
  DateTime? _end;

  @override
  void dispose() {
    _event.dispose();
    _organizer.dispose();
    _award.dispose();
    _role.dispose();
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
        StarFieldHints.forSubtype(ExperienceSubtype.award);

    return ContestInputShell(
      subtype: ExperienceSubtype.award,
      enabled: widget.enabled,
      onQueueExperience: widget.onQueueExperience,
      validate: () {
        if (_event.text.trim().isEmpty) {
          return '대회·행사명을 입력해 주세요.';
        }
        return null;
      },
      buildExperience: () => ContestExperienceFactory.award(
        eventName: _event.text,
        organizer: _organizer.text,
        awardResult: _award.text,
        role: '$_participation · ${_role.text.trim()}'.trim(),
        start: _start,
        end: _end,
        situation: _situation.text,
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
            title: '수상경력',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _event,
                  decoration: contestFieldDecoration(
                    label: '대회·행사',
                    hint: '대회·행사명을 입력해 주세요',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ExperienceFormRow(
                  children: [
                    TextField(
                      controller: _organizer,
                      decoration: contestFieldDecoration(
                        label: '주최·주관',
                        hint: '예: OO기관',
                      ),
                    ),
                    TextField(
                      controller: _award,
                      decoration: contestFieldDecoration(
                        label: '수상 결과',
                        hint: '예: 대상, 우수상',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ExperienceSegmentedControl(
                  label: '참가 형태',
                  options: const ['팀', '개인'],
                  value: _participation,
                  enabled: widget.enabled,
                  onChanged: (String v) => setState(() => _participation = v),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _role,
                  decoration: contestFieldDecoration(
                    label: '역할',
                    hint: '예: 팀장, 발표',
                  ),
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
              endLabel: '종료',
              onStartChanged: (DateTime? d) => setState(() => _start = d),
              onEndChanged: (DateTime? d) => setState(() => _end = d),
              onClear: () => setState(() {
                _start = null;
                _end = null;
              }),
            ),
          ),
          ExperienceFormSection(
            title: '상세 내용 (STAR)',
            child: ContestStarFields(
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
              decoration: contestFieldDecoration,
            ),
          ),
        ],
      ),
    );
  }
}
