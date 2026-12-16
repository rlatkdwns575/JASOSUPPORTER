import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/experience/experience_input_chrome.dart';
import 'package:jasosupporter/features/experience/experience_nav.dart';
import 'package:jasosupporter/features/experience/experience_subtype.dart';
import 'package:flutter/material.dart';

export 'package:jasosupporter/features/experience/experience_field_style.dart'
    show externalFieldDecoration;

/// 교외활동 소분류 입력 화면 공통 셸.
class ExternalInputShell extends StatefulWidget {
  const ExternalInputShell({
    super.key,
    required this.subtype,
    required this.enabled,
    required this.onQueueExperience,
    required this.buildExperience,
    required this.form,
    this.validate,
  });

  final ExperienceSubtype subtype;
  final bool enabled;
  final ValueChanged<Experience>? onQueueExperience;
  final Experience? Function() buildExperience;
  final Widget form;
  final String? Function()? validate;

  @override
  State<ExternalInputShell> createState() => _ExternalInputShellState();
}

class _ExternalInputShellState extends State<ExternalInputShell> {
  bool _saving = false;

  Future<void> _save() async {
    if (!widget.enabled || _saving) {
      return;
    }
    final String? error = widget.validate?.call();
    if (error != null && error.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }
    final Experience? item = widget.buildExperience();
    if (item == null) {
      return;
    }

    setState(() => _saving = true);
    try {
      final ValueChanged<Experience>? onQueue = widget.onQueueExperience;
      if (onQueue != null) {
        onQueue(item);
        return;
      }
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('저장 경로가 연결되지 않았습니다.')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ExperienceSubtype subtype = widget.subtype;
    return ExperienceInputChrome(
      title: subtype.title,
      categoryLabel: '교외 활동',
      categoryIcon: Icons.work_outline,
      backLabel: ExperienceNav.backToHubLabel,
      onBack: () => ExperienceNav.goHub(context),
      form: widget.form,
      onSubmit: _save,
      submitLabel:
          widget.onQueueExperience != null ? '확인 화면으로' : '저장하기',
      enabled: widget.enabled,
      saving: _saving,
    );
  }
}
