import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// 경험·스펙 입력 폼의 구역 구분 (카드형).
class ExperienceFormSection extends StatelessWidget {
  const ExperienceFormSection({
    super.key,
    required this.title,
    required this.child,
    this.bottomSpacing = 14,
    this.hint,
  });

  final String title;
  final Widget child;
  final double bottomSpacing;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            if (hint != null && hint!.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                hint!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
