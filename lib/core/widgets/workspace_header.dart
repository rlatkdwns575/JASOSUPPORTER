import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/utils/string_extensions.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:flutter/material.dart';

/// 워크스페이스 공통 상단 헤더.
class WorkspaceHeader extends StatelessWidget {
  const WorkspaceHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.savedExperienceCount,
    required this.isGenerating,
  });

  final String title;
  final String subtitle;
  final int savedExperienceCount;
  final bool isGenerating;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: AppColors.onSurface,
                  ),
                ),
                if (subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle.softWrapWords(),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.onSurfaceVariant,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            '경험 $savedExperienceCount',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          if (isGenerating) ...[
            const SizedBox(width: AppSpacing.md),
            const StatusPill(
              label: 'AI 작성 중',
              icon: Icons.auto_awesome,
              color: AppColors.aiAccent,
            ),
          ],
        ],
      ),
    );
  }
}
