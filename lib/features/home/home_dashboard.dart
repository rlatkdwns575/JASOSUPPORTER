import 'package:jasosupporter/app/app_routes.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/utils/string_extensions.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/domain/enums/experience_type.dart';
import 'package:jasosupporter/domain/models/career_artifacts.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/experience/experience_star_validator.dart';
import 'package:jasosupporter/features/home/backend_health_banner.dart';
import 'package:flutter/material.dart';

/// 홈 대시보드. 경험 → 자소서 → 면접 → 지원 흐름만 노출.
class HomeDashboard extends StatelessWidget {
  const HomeDashboard({
    super.key,
    required this.experiences,
    required this.applicationRecords,
    required this.savedEssayVersionCount,
    required this.interviewAnswerCount,
    required this.onNavigate,
    required this.onAddExperience,
  });

  final List<Experience> experiences;
  final List<ApplicationRecord> applicationRecords;
  final int savedEssayVersionCount;
  final int interviewAnswerCount;
  final ValueChanged<String> onNavigate;
  final VoidCallback onAddExperience;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints cons) {
        final bool narrow = cons.maxWidth < 900;
        return SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(narrow),
              BackendHealthBanner(
                onOpenSettings: () => onNavigate(AppRoutes.login),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              _buildStatCards(narrow),
              const SizedBox(height: AppSpacing.sectionGap),
              _buildContinueRow(narrow),
              const SizedBox(height: AppSpacing.sectionGap),
              _buildRecentExperiences(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool narrow) {
    final Widget action = FilledButton.icon(
      onPressed: onAddExperience,
      icon: const Icon(Icons.add, size: 18),
      label: const Text('새 경험 추가'),
    );
    const Widget lead = Text(
      '오늘 할 일',
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: AppColors.onSurface,
      ),
    );

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          lead,
          const SizedBox(height: AppSpacing.md),
          Align(alignment: Alignment.centerLeft, child: action),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(child: lead),
        action,
      ],
    );
  }

  Widget _buildStatCards(bool narrow) {
    final List<Widget> cards = [
      _StatCard(
        label: '경험',
        value: experiences.length,
        unit: '개',
        icon: Icons.inventory_2_outlined,
        color: AppColors.primary,
        tint: AppColors.primaryContainer,
        onTap: () => onNavigate(AppRoutes.experience),
      ),
      _StatCard(
        label: '자소서',
        value: savedEssayVersionCount,
        unit: '버전',
        icon: Icons.article_outlined,
        color: AppColors.primary,
        tint: AppColors.primaryContainer,
        onTap: () => onNavigate(AppRoutes.masterResume),
      ),
      _StatCard(
        label: '면접',
        value: interviewAnswerCount,
        unit: '답변',
        icon: Icons.record_voice_over_outlined,
        color: AppColors.primary,
        tint: AppColors.primaryContainer,
        onTap: () => onNavigate(AppRoutes.interview),
      ),
      _StatCard(
        label: '지원',
        value: applicationRecords.length,
        unit: '곳',
        icon: Icons.work_outline,
        color: AppColors.primary,
        tint: AppColors.primaryContainer,
        onTap: () => onNavigate(AppRoutes.applications),
      ),
    ];

    if (narrow) {
      return Column(
        children: [
          for (int i = 0; i < cards.length; i += 2)
            Padding(
              padding: EdgeInsets.only(bottom: i + 2 < cards.length ? 16 : 0),
              child: Row(
                children: [
                  Expanded(child: cards[i]),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: cards[i + 1]),
                ],
              ),
            ),
        ],
      );
    }
    return Row(
      children: [
        for (int i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(width: 16),
          Expanded(child: cards[i]),
        ],
      ],
    );
  }

  Widget _buildContinueRow(bool narrow) {
    final int incompleteStarCount = ExperienceStarValidator.issuesFor(experiences).length;
    final Widget continueCard = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '이어서 작업',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _QuickAction(
            icon: Icons.add_box_outlined,
            color: AppColors.primary,
            tint: AppColors.primaryContainer,
            title: '경험 정리',
            onTap: () => onNavigate(AppRoutes.experience),
          ),
          if (incompleteStarCount > 0) ...[
            const SizedBox(height: AppSpacing.md),
            _QuickAction(
              icon: Icons.warning_amber_outlined,
              color: AppColors.primary,
              tint: AppColors.primaryContainer,
              title: 'STAR 보완 ($incompleteStarCount)',
              onTap: () => onNavigate(AppRoutes.experience),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          _QuickAction(
            icon: Icons.edit_note_outlined,
            color: AppColors.primary,
            tint: AppColors.primaryContainer,
            title: '마스터 자소서',
            onTap: () => onNavigate(AppRoutes.masterResume),
          ),
          const SizedBox(height: AppSpacing.md),
          _QuickAction(
            icon: Icons.record_voice_over_outlined,
            color: AppColors.primary,
            tint: AppColors.primaryContainer,
            title: '면접 대비',
            onTap: () => onNavigate(AppRoutes.interview),
          ),
        ],
      ),
    );

    final Widget tipCard = AppCard(
      backgroundColor: AppColors.surfaceContainerLow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '안내',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '경험을 먼저 짧게 쌓으면 자소서·면접에 바로 재사용할 수 있습니다.'.softWrapWords(),
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: () => onNavigate(AppRoutes.experience),
            child: const Text('경험 허브 열기'),
          ),
        ],
      ),
    );

    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [continueCard, const SizedBox(height: 16), tipCard],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: continueCard),
          const SizedBox(width: AppSpacing.blockGap),
          Expanded(flex: 2, child: tipCard),
        ],
      ),
    );
  }

  Widget _buildRecentExperiences() {
    final List<Experience> recent = [...experiences]
      ..sort((Experience a, Experience b) => b.updatedAt.compareTo(a.updatedAt));
    final List<Experience> top = recent.take(5).toList();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  '최근 경험',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onNavigate(AppRoutes.experience),
                child: const Text('전체 보기'),
              ),
            ],
          ),
          const Divider(height: 1, color: AppColors.outlineVariant),
          if (top.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                '아직 저장된 경험이 없습니다. 위에서 새 경험을 추가해 보세요.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            )
          else
            for (int i = 0; i < top.length; i++) ...[
              _RecentExperienceRow(
                experience: top[i],
                onTap: () => onNavigate(
                  AppRoutes.experienceDetail(top[i].id),
                ),
              ),
              if (i < top.length - 1) const Divider(height: 1, color: AppColors.outlineVariant),
            ],
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    required this.tint,
    required this.onTap,
  });

  final String label;
  final int value;
  final String unit;
  final IconData icon;
  final Color color;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                AccentIconChip(icon: icon, color: color, tint: tint, size: 36),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$value',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.1,
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            unit,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.color,
    required this.tint,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              AccentIconChip(icon: icon, color: color, tint: tint, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: AppColors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentExperienceRow extends StatelessWidget {
  const _RecentExperienceRow({
    required this.experience,
    required this.onTap,
  });

  final Experience experience;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String meta = [
      experience.type.label,
      if (experience.organization.trim().isNotEmpty) experience.organization.trim(),
      if (experience.period.displayText.isNotEmpty) experience.period.displayText,
    ].join(' · ');
    final bool needsStar = ExperienceStarValidator.missingMessages(experience).isNotEmpty;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    experience.title.trim().isEmpty ? '(제목 없음)' : experience.title.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (needsStar) ...[
              const SizedBox(width: 8),
              const StatusPill(
                label: 'STAR',
                icon: Icons.warning_amber_outlined,
                color: AppColors.onPrimaryContainer,
              ),
            ],
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
