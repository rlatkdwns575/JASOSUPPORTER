import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/domain/models/career_artifacts.dart';
import 'package:flutter/material.dart';

/// 저장된 지원 기록을 공고 카드로 보여 준다.
///
/// 마감이 있는 기록만 D-day를 계산한다. 없는 기업·날짜는 만들지 않는다.
class JobPostingsPanel extends StatefulWidget {
  const JobPostingsPanel({
    super.key,
    required this.records,
    required this.onOpenApplications,
  });

  final List<ApplicationRecord> records;
  final VoidCallback onOpenApplications;

  @override
  State<JobPostingsPanel> createState() => _JobPostingsPanelState();
}

class _JobPostingsPanelState extends State<JobPostingsPanel> {
  String _status = '전체';

  @override
  Widget build(BuildContext context) {
    final List<String> statuses =
        widget.records
            .map((ApplicationRecord record) => record.status.trim())
            .where((String status) => status.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final String selected = _status == '전체' || statuses.contains(_status) ? _status : '전체';
    final List<ApplicationRecord> visible = selected == '전체'
        ? widget.records
        : widget.records.where((ApplicationRecord record) => record.status.trim() == selected).toList();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints cons) {
        final int columns = cons.maxWidth >= 1100
            ? 3
            : cons.maxWidth >= 720
            ? 2
            : 1;
        return ListView(
          padding: AppSpacing.pagePadding,
          children: [
            const Text(
              '채용 공고',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _FilterChip(
                  label: '전체',
                  selected: selected == '전체',
                  onTap: () => setState(() => _status = '전체'),
                ),
                for (final String status in statuses)
                  _FilterChip(
                    label: status,
                    selected: selected == status,
                    onTap: () => setState(() => _status = status),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            if (visible.isEmpty)
              AppCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Column(
                    children: [
                      const Text(
                        '아직 저장된 공고가 없습니다.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        '로그인 후 지원 관리에 저장한 공고가 여기에 모입니다.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton(
                        onPressed: widget.onOpenApplications,
                        child: const Text('지원 관리 열기'),
                      ),
                    ],
                  ),
                ),
              )
            else
              for (int i = 0; i < visible.length; i += columns) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int c = 0; c < columns; c++) ...[
                      if (c > 0) const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: i + c < visible.length
                            ? _JobCard(
                                record: visible[i + c],
                                onOpen: widget.onOpenApplications,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
          ],
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryContainer : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.outline,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.onPrimaryContainer : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({
    required this.record,
    required this.onOpen,
  });

  final ApplicationRecord record;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final String company = record.companyName.trim();
    final String position = record.position.trim();
    final String title = position.isEmpty ? (company.isEmpty ? '(회사 없음)' : company) : position;
    final String? deadlineLabel = _deadlineLabel(record.deadline);
    final String url = record.jobPostingUrl.trim();
    final String status = record.status.trim();

    return AppCard(
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    letterSpacing: -0.2,
                    color: AppColors.onSurface,
                  ),
                ),
                if (position.isNotEmpty && company.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    company,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (status.isNotEmpty) _MetaChip(label: status),
                    if (deadlineLabel != null)
                      Text(
                        deadlineLabel,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                if (url.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurfaceVariant,
        ),
      ),
    );
  }
}

String? _deadlineLabel(DateTime? deadline) {
  if (deadline == null) {
    return null;
  }
  final DateTime day = DateTime(deadline.year, deadline.month, deadline.day);
  final DateTime today = DateTime.now();
  final DateTime todayDay = DateTime(today.year, today.month, today.day);
  final int diff = day.difference(todayDay).inDays;
  final String date = '${deadline.month}/${deadline.day}';
  if (diff > 0) {
    return 'D-$diff · $date';
  }
  if (diff == 0) {
    return 'D-Day · $date';
  }
  return '마감 · $date';
}
