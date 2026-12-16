import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/widgets/year_month_picker.dart';
import 'package:jasosupporter/domain/models/career_artifacts.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/experience/experience_star_validator.dart';
import 'package:flutter/material.dart';

/// 지원 기록 추가/수정. Experience·자소서·면접 답변 연결을 포함한다.
class ApplicationRecordEditor extends StatefulWidget {
  const ApplicationRecordEditor({
    super.key,
    required this.availableExperiences,
    this.availableEssayVersions = const [],
    this.availableInterviewAnswers = const [],
    this.initial,
    required this.onSave,
  });

  final List<Experience> availableExperiences;
  final List<EssayVersion> availableEssayVersions;
  final List<InterviewAnswer> availableInterviewAnswers;
  final ApplicationRecord? initial;
  final Future<void> Function(ApplicationRecord record) onSave;

  @override
  State<ApplicationRecordEditor> createState() => _ApplicationRecordEditorState();
}

class _ApplicationRecordEditorState extends State<ApplicationRecordEditor> {
  static const List<String> _statusPresets = [
    '준비 중',
    '서류 제출',
    '서류 합격',
    '면접',
    '최종 합격',
    '불합격',
  ];

  late final TextEditingController _company;
  late final TextEditingController _position;
  late final TextEditingController _status;
  late final TextEditingController _jobUrl;
  late final TextEditingController _notes;
  late Set<String> _linkedExperienceIds;
  late Set<String> _linkedEssayVersionIds;
  late Set<String> _linkedInterviewAnswerIds;
  DateTime? _deadline;
  bool _saving = false;
  bool _experiencesOpen = false;
  bool _essaysOpen = false;
  bool _answersOpen = false;

  @override
  void initState() {
    super.initState();
    final ApplicationRecord? initial = widget.initial;
    _company = TextEditingController(text: initial?.companyName ?? '');
    _position = TextEditingController(text: initial?.position ?? '');
    _status = TextEditingController(text: initial?.status ?? '준비 중');
    _jobUrl = TextEditingController(text: initial?.jobPostingUrl ?? '');
    _notes = TextEditingController(text: initial?.notes ?? '');
    _linkedExperienceIds = {...?initial?.linkedExperienceIds};
    _linkedEssayVersionIds = {...?initial?.submittedEssayVersionIds};
    _linkedInterviewAnswerIds = {...?initial?.linkedInterviewAnswerIds};
    final DateTime? deadline = initial?.deadline;
    _deadline = deadline == null ? null : DateTime(deadline.year, deadline.month);
  }

  @override
  void dispose() {
    _company.dispose();
    _position.dispose();
    _status.dispose();
    _jobUrl.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) {
      return;
    }
    final String company = _company.text.trim();
    final String position = _position.text.trim();
    if (company.isEmpty || position.isEmpty) {
      return;
    }
    setState(() => _saving = true);
    final DateTime now = DateTime.now();
    final ApplicationRecord? initial = widget.initial;
    final ApplicationRecord record = ApplicationRecord(
      id: initial?.id ?? 'application_${now.microsecondsSinceEpoch}',
      companyName: company,
      position: position,
      status: _status.text.trim().isEmpty ? '준비 중' : _status.text.trim(),
      jobPostingUrl: _jobUrl.text.trim(),
      deadline: _deadline,
      linkedExperienceIds: _linkedExperienceIds.toList(growable: false),
      submittedEssayVersionIds: _linkedEssayVersionIds.toList(growable: false),
      linkedInterviewAnswerIds: _linkedInterviewAnswerIds.toList(growable: false),
      notes: _notes.text.trim(),
      createdAt: initial?.createdAt ?? now,
      updatedAt: now,
    );
    try {
      await widget.onSave(record);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
      }
      rethrow;
    }
  }

  String _essayChipLabel(EssayVersion version) {
    final String question = version.masterEssayId.replaceFirst('master_essay_', '');
    final String questionLabel = switch (question) {
      'Q1' || 'Q2' || 'Q3' || 'Q4' || 'Q5' || 'Q6' => question,
      'FULL' => '전체초고',
      _ => question.isEmpty ? '문항' : question,
    };
    final DateTime created = version.createdAt;
    final String date =
        '${created.year}.${created.month.toString().padLeft(2, '0')}.${created.day.toString().padLeft(2, '0')}';
    final String preview = version.body.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (preview.isEmpty) {
      return '$questionLabel · $date';
    }
    final String short = preview.length > 20 ? '${preview.substring(0, 20)}…' : preview;
    return '$questionLabel · $date · $short';
  }

  String _interviewChipLabel(InterviewAnswer answer) {
    final String q = answer.question.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (q.isEmpty) {
      return '면접 답변';
    }
    return q.length > 28 ? '${q.substring(0, 28)}…' : q;
  }

  List<Experience> get _selectedExperiences {
    return widget.availableExperiences
        .where((Experience e) => _linkedExperienceIds.contains(e.id))
        .toList(growable: false);
  }

  List<String> get _orphanExperienceIds {
    final Set<String> available = widget.availableExperiences.map((Experience e) => e.id).toSet();
    return _linkedExperienceIds.where((String id) => !available.contains(id)).toList();
  }

  List<String> get _orphanEssayVersionIds {
    final Set<String> available = widget.availableEssayVersions.map((EssayVersion v) => v.id).toSet();
    return _linkedEssayVersionIds.where((String id) => !available.contains(id)).toList();
  }

  List<String> get _orphanInterviewAnswerIds {
    final Set<String> available = widget.availableInterviewAnswers.map((InterviewAnswer a) => a.id).toSet();
    return _linkedInterviewAnswerIds.where((String id) => !available.contains(id)).toList();
  }

  String _experienceSummary() {
    final List<String> parts = _selectedExperiences
        .map((Experience experience) {
          final String title = experience.title.trim();
          return title.isEmpty ? '(제목 없음)' : title;
        })
        .toList(growable: true);
    if (_orphanExperienceIds.isNotEmpty) {
      parts.add('삭제된 경험 ${_orphanExperienceIds.length}');
    }
    return parts.join(' · ');
  }

  String _essaySummary() {
    final List<String> parts = widget.availableEssayVersions
        .where((EssayVersion version) => _linkedEssayVersionIds.contains(version.id))
        .map(_essayChipLabel)
        .toList(growable: true);
    if (_orphanEssayVersionIds.isNotEmpty) {
      parts.add('삭제된 버전 ${_orphanEssayVersionIds.length}');
    }
    return parts.join(' · ');
  }

  String _interviewSummary() {
    final List<String> parts = widget.availableInterviewAnswers
        .where((InterviewAnswer answer) => _linkedInterviewAnswerIds.contains(answer.id))
        .map(_interviewChipLabel)
        .toList(growable: true);
    if (_orphanInterviewAnswerIds.isNotEmpty) {
      parts.add('삭제된 답변 ${_orphanInterviewAnswerIds.length}');
    }
    return parts.join(' · ');
  }

  InputDecoration _fieldDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
      labelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.onSurfaceVariant,
      ),
    );
  }

  Widget _selectChip({
    required bool selected,
    required String label,
    required ValueChanged<bool> onSelected,
    bool muted = false,
  }) {
    return FilterChip(
      selected: selected,
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      label: Text(label, overflow: TextOverflow.ellipsis),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected && !muted ? AppColors.onPrimaryContainer : AppColors.onSurface,
      ),
      selectedColor: muted ? AppColors.surfaceContainer : AppColors.primaryContainer,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected && !muted ? AppColors.primary : AppColors.outline,
      ),
      onSelected: onSelected,
    );
  }

  Widget _linkSection({
    required String label,
    required bool open,
    required VoidCallback onToggle,
    required int count,
    required String summary,
    required bool hasItems,
    required String emptyText,
    required List<Widget> chips,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: hasItems ? onToggle : null,
          borderRadius: BorderRadius.circular(AppRadii.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Text(
                  count == 0 ? label : '$label $count',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const Spacer(),
                if (hasItems)
                  Icon(
                    open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    size: 20,
                    color: AppColors.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
        if (!hasItems)
          Text(
            emptyText,
            style: const TextStyle(fontSize: 12.5, color: AppColors.onSurfaceVariant),
          )
        else if (!open && summary.isNotEmpty)
          Text(
            summary,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, color: AppColors.onSurfaceVariant),
          )
        else if (open)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(spacing: 6, runSpacing: 6, children: chips),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        side: const BorderSide(color: AppColors.outline),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 720),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.initial == null ? '지원 기록 추가' : '지원 기록 수정',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView(
                  children: [
                    TextField(
                      controller: _company,
                      cursorColor: AppColors.primary,
                      decoration: _fieldDecoration('회사명'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _position,
                      cursorColor: AppColors.primary,
                      decoration: _fieldDecoration('직무'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _status,
                      cursorColor: AppColors.primary,
                      decoration: _fieldDecoration('상태'),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final String preset in _statusPresets)
                          ChoiceChip(
                            label: Text(preset),
                            selected: _status.text.trim() == preset,
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            selectedColor: AppColors.primaryContainer,
                            backgroundColor: AppColors.surface,
                            side: BorderSide(
                              color: _status.text.trim() == preset ? AppColors.primary : AppColors.outline,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _status.text.trim() == preset ? AppColors.onPrimaryContainer : AppColors.onSurface,
                            ),
                            onSelected: (bool selected) {
                              if (!selected) {
                                return;
                              }
                              setState(() => _status.text = preset);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _jobUrl,
                      cursorColor: AppColors.primary,
                      decoration: _fieldDecoration('공고 링크', hint: 'https://'),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 12),
                    YearMonthField(
                      label: '지원 마감',
                      value: _deadline,
                      helpText: '마감',
                      onChanged: (DateTime? value) => setState(() => _deadline = value),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _notes,
                      minLines: 2,
                      maxLines: 4,
                      cursorColor: AppColors.primary,
                      decoration: _fieldDecoration('메모'),
                    ),
                    const SizedBox(height: 16),
                    _linkSection(
                      label: '연결 경험',
                      open: _experiencesOpen,
                      onToggle: () => setState(() => _experiencesOpen = !_experiencesOpen),
                      count: _linkedExperienceIds.length,
                      summary: _experienceSummary(),
                      hasItems: widget.availableExperiences.isNotEmpty || _orphanExperienceIds.isNotEmpty,
                      emptyText: '저장된 경험이 없습니다.',
                      chips: [
                        for (final Experience experience in widget.availableExperiences)
                          _selectChip(
                            selected: _linkedExperienceIds.contains(experience.id),
                            label: [
                              experience.title.isEmpty ? '(제목 없음)' : experience.title,
                              if (ExperienceStarValidator.missingMessages(experience).isNotEmpty) '· STAR 보완',
                            ].join(' '),
                            onSelected: (bool selected) {
                              setState(() {
                                if (selected) {
                                  _linkedExperienceIds.add(experience.id);
                                } else {
                                  _linkedExperienceIds.remove(experience.id);
                                }
                              });
                            },
                          ),
                        for (final String orphanId in _orphanExperienceIds)
                          _selectChip(
                            selected: true,
                            muted: true,
                            label: '삭제된 경험 · ${orphanId.length > 12 ? '${orphanId.substring(0, 12)}…' : orphanId}',
                            onSelected: (bool selected) {
                              if (!selected) {
                                setState(() => _linkedExperienceIds.remove(orphanId));
                              }
                            },
                          ),
                      ],
                    ),
                    if (_selectedExperiences.isNotEmpty &&
                        ExperienceStarValidator.issuesFor(_selectedExperiences).isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'STAR 보완 필요 ${ExperienceStarValidator.issuesFor(_selectedExperiences).length}건',
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _linkSection(
                      label: '연결 자소서',
                      open: _essaysOpen,
                      onToggle: () => setState(() => _essaysOpen = !_essaysOpen),
                      count: _linkedEssayVersionIds.length,
                      summary: _essaySummary(),
                      hasItems: widget.availableEssayVersions.isNotEmpty || _orphanEssayVersionIds.isNotEmpty,
                      emptyText: '저장된 자소서 버전이 없습니다.',
                      chips: [
                        for (final EssayVersion version in widget.availableEssayVersions)
                          _selectChip(
                            selected: _linkedEssayVersionIds.contains(version.id),
                            label: _essayChipLabel(version),
                            onSelected: (bool selected) {
                              setState(() {
                                if (selected) {
                                  _linkedEssayVersionIds.add(version.id);
                                } else {
                                  _linkedEssayVersionIds.remove(version.id);
                                }
                              });
                            },
                          ),
                        for (final String orphanId in _orphanEssayVersionIds)
                          _selectChip(
                            selected: true,
                            muted: true,
                            label: '삭제된 버전 · ${orphanId.length > 12 ? '${orphanId.substring(0, 12)}…' : orphanId}',
                            onSelected: (bool selected) {
                              if (!selected) {
                                setState(() => _linkedEssayVersionIds.remove(orphanId));
                              }
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _linkSection(
                      label: '연결 면접',
                      open: _answersOpen,
                      onToggle: () => setState(() => _answersOpen = !_answersOpen),
                      count: _linkedInterviewAnswerIds.length,
                      summary: _interviewSummary(),
                      hasItems: widget.availableInterviewAnswers.isNotEmpty || _orphanInterviewAnswerIds.isNotEmpty,
                      emptyText: '저장된 면접 답변이 없습니다.',
                      chips: [
                        for (final InterviewAnswer answer in widget.availableInterviewAnswers)
                          _selectChip(
                            selected: _linkedInterviewAnswerIds.contains(answer.id),
                            label: _interviewChipLabel(answer),
                            onSelected: (bool selected) {
                              setState(() {
                                if (selected) {
                                  _linkedInterviewAnswerIds.add(answer.id);
                                } else {
                                  _linkedInterviewAnswerIds.remove(answer.id);
                                }
                              });
                            },
                          ),
                        for (final String orphanId in _orphanInterviewAnswerIds)
                          _selectChip(
                            selected: true,
                            muted: true,
                            label: '삭제된 답변 · ${orphanId.length > 12 ? '${orphanId.substring(0, 12)}…' : orphanId}',
                            onSelected: (bool selected) {
                              if (!selected) {
                                setState(() => _linkedInterviewAnswerIds.remove(orphanId));
                              }
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                    child: const Text('취소'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                    onPressed: _saving ? null : _submit,
                    child: Text(_saving ? '저장 중…' : '저장'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
