import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/domain/enums/experience_type.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:flutter/material.dart';

/// Notion/Figma E01·E02 경험 카테고리(레거시 라우트·폼 포커스용).
enum ExperienceCategory {
  spec,
  campus,
  external,
  contest,
  global,
  other,
}

extension ExperienceCategoryCopy on ExperienceCategory {
  String get title => switch (this) {
    ExperienceCategory.spec => '스펙',
    ExperienceCategory.campus => '교내 활동',
    ExperienceCategory.external => '교외 활동',
    ExperienceCategory.contest => '수상·공모전',
    ExperienceCategory.global => '글로벌 경험',
    ExperienceCategory.other => '기타 경험',
  };

  String get subtitle => switch (this) {
    ExperienceCategory.spec => '학적·자격·어학·장학·봉사',
    ExperienceCategory.campus => '동아리·연구실·수업 프로젝트',
    ExperienceCategory.external => '인턴·부트캠프·외부 프로젝트',
    ExperienceCategory.contest => '수상·공모전',
    ExperienceCategory.global => '워홀·어학연수·교환학생',
    ExperienceCategory.other => '아르바이트·군·개인 경험',
  };

  IconData get icon => switch (this) {
    ExperienceCategory.spec => Icons.school_outlined,
    ExperienceCategory.campus => Icons.groups_outlined,
    ExperienceCategory.external => Icons.work_outline,
    ExperienceCategory.contest => Icons.emoji_events_outlined,
    ExperienceCategory.global => Icons.public_outlined,
    ExperienceCategory.other => Icons.more_horiz,
  };

  bool get opensSpecFlow => this == ExperienceCategory.spec;

  /// URL 쿼리 `?category=` 값.
  String get queryValue => name;

  static ExperienceCategory? fromQuery(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return null;
    }
    final String key = raw.trim().toLowerCase();
    for (final ExperienceCategory category in ExperienceCategory.values) {
      if (category.name.toLowerCase() == key) {
        return category;
      }
    }
    return null;
  }

  Set<ExperienceType> get experienceTypes => switch (this) {
    ExperienceCategory.spec => const {},
    ExperienceCategory.campus => {ExperienceType.club, ExperienceType.campusActivity},
    ExperienceCategory.external => {
      ExperienceType.internship,
      ExperienceType.bootcamp,
      ExperienceType.project,
    },
    ExperienceCategory.contest => {ExperienceType.contest},
    ExperienceCategory.global => {ExperienceType.trainingAbroad},
    ExperienceCategory.other => {
      ExperienceType.partTime,
      ExperienceType.other,
    },
  };

  int countIn(List<Experience> experiences) {
    final Set<ExperienceType> types = experienceTypes;
    if (types.isEmpty) {
      return 0;
    }
    return experiences.where((Experience e) => types.contains(e.type)).length;
  }
}

/// 고용 페이지형 허브 섹션.
class ExperienceHubSection {
  const ExperienceHubSection({
    required this.title,
    required this.items,
  });

  final String title;
  final List<ExperienceHubItem> items;
}

/// `+ 항목` 한 줄. [routeKey]는 subtype.queryValue 또는 category.queryValue.
class ExperienceHubItem {
  const ExperienceHubItem({
    required this.label,
    required this.routeKey,
    this.requiredMark = false,
  });

  final String label;
  final String routeKey;
  final bool requiredMark;
}

/// E01 경험 허브: 학력/경력/어학·자격/경험 섹션 + 최근 경험.
class ExperienceHubPanel extends StatelessWidget {
  const ExperienceHubPanel({
    super.key,
    required this.experiences,
    required this.specCount,
    required this.onOpenHubItem,
    required this.onOpenExperience,
  });

  final List<Experience> experiences;
  final int specCount;
  final ValueChanged<String> onOpenHubItem;
  final ValueChanged<Experience> onOpenExperience;

  static const List<ExperienceHubSection> sections = [
    ExperienceHubSection(
      title: '학력사항',
      items: [
        ExperienceHubItem(label: '고등학교', routeKey: 'highSchool'),
        ExperienceHubItem(label: '대학교', routeKey: 'university', requiredMark: true),
        ExperienceHubItem(label: '대학원', routeKey: 'gradSchool'),
      ],
    ),
    ExperienceHubSection(
      title: '경력사항',
      items: [
        ExperienceHubItem(label: '직장경력', routeKey: 'internship'),
        ExperienceHubItem(label: '프로젝트', routeKey: 'externalProject'),
      ],
    ),
    ExperienceHubSection(
      title: '어학 / 자격·지식',
      items: [
        ExperienceHubItem(label: '어학', routeKey: 'language'),
        ExperienceHubItem(label: '자격증', routeKey: 'certificate'),
      ],
    ),
    ExperienceHubSection(
      title: '경험',
      items: [
        ExperienceHubItem(label: '수상경력', routeKey: 'award'),
        ExperienceHubItem(label: '교육이수', routeKey: 'bootcamp'),
        ExperienceHubItem(label: '학내외활동', routeKey: 'club'),
        ExperienceHubItem(label: '해외경험', routeKey: 'exchange'),
        ExperienceHubItem(label: '봉사활동', routeKey: 'volunteer'),
      ],
    ),
  ];

  List<Experience> _recent() {
    final List<Experience> recent = [...experiences]
      ..sort((Experience a, Experience b) => b.updatedAt.compareTo(a.updatedAt));
    return recent.take(8).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final List<Experience> recent = _recent();

    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Text(
          '스펙 $specCount · 경험 ${experiences.length}',
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        for (final ExperienceHubSection section in sections) ...[
          _HubSection(
            section: section,
            onOpenHubItem: onOpenHubItem,
          ),
          const SizedBox(height: AppSpacing.blockGap),
        ],
        if (recent.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '최근 경험',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                for (final Experience experience in recent)
                  InkWell(
                    onTap: () => onOpenExperience(experience),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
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
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    experience.type.label,
                                    if (experience.organization.trim().isNotEmpty) experience.organization.trim(),
                                    if (experience.period.displayText.isNotEmpty) experience.period.displayText,
                                  ].join(' · '),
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
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: AppColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _HubSection extends StatelessWidget {
  const _HubSection({
    required this.section,
    required this.onOpenHubItem,
  });

  final ExperienceHubSection section;
  final ValueChanged<String> onOpenHubItem;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            section.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          for (final ExperienceHubItem item in section.items)
            InkWell(
              onTap: () => onOpenHubItem(item.routeKey),
              borderRadius: BorderRadius.circular(AppRadii.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 16,
                        color: AppColors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      item.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.onSurface,
                      ),
                    ),
                    if (item.requiredMark)
                      const Text(
                        ' *',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
