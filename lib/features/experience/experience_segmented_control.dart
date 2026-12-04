import 'package:chatgptmini/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// 고용 페이지형 segmented 선택. 필수면 라벨 옆 빨간 *.
class ExperienceSegmentedControl extends StatelessWidget {
  const ExperienceSegmentedControl({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.requiredMark = false,
  });

  final String label;
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  final bool enabled;
  final bool requiredMark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            if (requiredMark)
              const Text(
                ' *',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final String option in options)
                _SegmentChip(
                  label: option,
                  selected: option == value,
                  enabled: enabled,
                  onTap: () => onChanged(option),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SegmentChip extends StatelessWidget {
  const _SegmentChip({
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
      color: selected ? AppColors.surface : Colors.transparent,
      elevation: selected ? 1 : 0,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? AppColors.onSurface
                  : AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// 기간 빠른 설정 칩 (+1년 등). 시작일이 있으면 종료일을 채운다.
class PeriodShortcutChips extends StatelessWidget {
  const PeriodShortcutChips({
    super.key,
    required this.start,
    required this.onApplyEnd,
    required this.shortcuts,
    this.enabled = true,
  });

  final DateTime? start;
  final ValueChanged<DateTime> onApplyEnd;
  final List<PeriodShortcut> shortcuts;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final PeriodShortcut shortcut in shortcuts)
          OutlinedButton(
            onPressed: !enabled || start == null
                ? null
                : () {
                    final DateTime end = DateTime(
                      start!.year + shortcut.years,
                      start!.month + shortcut.months,
                    );
                    onApplyEnd(DateTime(end.year, end.month));
                  },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.onSurface,
              side: const BorderSide(color: AppColors.outlineVariant),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              shortcut.label,
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}

class PeriodShortcut {
  const PeriodShortcut({
    required this.label,
    this.years = 0,
    this.months = 0,
  });

  final String label;
  final int years;
  final int months;

  static const PeriodShortcut oneSemester =
      PeriodShortcut(label: '+ 1학기', months: 6);
  static const PeriodShortcut oneYear = PeriodShortcut(label: '+ 1년', years: 1);
  static const PeriodShortcut twoYears = PeriodShortcut(label: '+ 2년', years: 2);
  static const PeriodShortcut threeYears =
      PeriodShortcut(label: '+ 3년', years: 3);
}
