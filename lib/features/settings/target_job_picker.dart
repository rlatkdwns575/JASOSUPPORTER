import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/domain/models/target_job_catalog.dart';
import 'package:flutter/material.dart';

/// 대분류 탭 아래 세부 직무를 고른다. 결과는 [controller]에 저장 문자열로 넣는다.
class TargetJobPicker extends StatefulWidget {
  const TargetJobPicker({
    super.key,
    required this.controller,
    this.enabled = true,
    this.savedRevision = 0,
  });

  final TextEditingController controller;
  final bool enabled;

  /// 저장이 끝나면 올려 준다. 그때 선택값을 저장된 기준으로 본다.
  final int savedRevision;

  @override
  State<TargetJobPicker> createState() => _TargetJobPickerState();
}

class _TargetJobPickerState extends State<TargetJobPicker> {
  String? _category;
  String _baseline = '';
  bool _userEdited = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onText);
    _baseline = widget.controller.text.trim();
    _category = TargetJobCatalog.match(_baseline)?.category;
  }

  @override
  void didUpdateWidget(TargetJobPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onText);
      widget.controller.addListener(_onText);
    }
    if (widget.savedRevision != oldWidget.savedRevision) {
      _baseline = widget.controller.text.trim();
      _userEdited = false;
    }
    if (!_userEdited) {
      _category = TargetJobCatalog.match(widget.controller.text)?.category ?? _category;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onText);
    super.dispose();
  }

  void _onText() {
    if (!mounted) {
      return;
    }
    final String text = widget.controller.text.trim();
    final TargetJobSelection? match = TargetJobCatalog.match(text);
    setState(() {
      if (!_userEdited) {
        _baseline = text;
      }
      if (match != null) {
        _category = match.category;
      }
    });
  }

  void _chooseRole(String category, String role) {
    if (!widget.enabled) {
      return;
    }
    final String next = TargetJobCatalog.storedValue(category, role);
    _userEdited = true;
    if (widget.controller.text == next) {
      setState(() {});
      return;
    }
    widget.controller.text = next;
  }

  @override
  Widget build(BuildContext context) {
    final String current = widget.controller.text.trim();
    final TargetJobSelection? match = TargetJobCatalog.match(current);
    final TargetJobCategory? open = _openCategory();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          match == null ? (current.isEmpty ? '아직 선택하지 않았습니다.' : current) : match.stored,
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w700,
            color: current.isEmpty ? AppColors.onSurfaceVariant : AppColors.onSurface,
          ),
        ),
        if (match == null && current.isNotEmpty) ...[
          const SizedBox(height: 4),
          const Text(
            '목록에 없는 직무입니다. 아래에서 고르면 바뀝니다.',
            style: TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 14),
        const Text(
          '분류',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final TargetJobCategory category in TargetJobCatalog.categories)
              _RoleChip(
                label: category.name,
                selected: category.name == _category,
                enabled: widget.enabled,
                onTap: () => setState(() => _category = category.name),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          '세부 직무',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        if (open == null)
          const Text(
            '분류를 고르면 세부 직무가 나옵니다.',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final String role in open.roles)
                _RoleChip(
                  label: role,
                  selected: match?.category == open.name && match?.role == role,
                  enabled: widget.enabled,
                  onTap: () => _chooseRole(open.name, role),
                ),
            ],
          ),
      ],
    );
  }

  TargetJobCategory? _openCategory() {
    final String? name = _category;
    if (name == null) {
      return null;
    }
    for (final TargetJobCategory category in TargetJobCatalog.categories) {
      if (category.name == name) {
        return category;
      }
    }
    return null;
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryContainer : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        side: BorderSide(color: selected ? AppColors.primary : AppColors.outline),
      ),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              height: 1.2,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: !enabled
                  ? AppColors.onSurfaceVariant
                  : selected
                  ? AppColors.onPrimaryContainer
                  : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
