import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/utils/string_extensions.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/domain/models/career_artifacts.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:flutter/material.dart';

/// 지원 기록 목록·추가 UI.
class ApplicationPanel extends StatelessWidget {
  const ApplicationPanel({
    super.key,
    required this.experiences,
    required this.applicationRecords,
    required this.enabled,
    required this.onCreateApplicationRecord,
    required this.onDeleteApplicationRecord,
    this.onEditApplicationRecord,
  });

  final List<Experience> experiences;
  final List<ApplicationRecord> applicationRecords;
  final bool enabled;
  final VoidCallback onCreateApplicationRecord;
  final ValueChanged<ApplicationRecord> onDeleteApplicationRecord;
  final ValueChanged<ApplicationRecord>? onEditApplicationRecord;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.pagePadding,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Text(
                '지원 기록',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.onSurface,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: enabled ? onCreateApplicationRecord : null,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('지원 추가'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          applicationRecords.isEmpty ? '아직 등록된 지원이 없습니다.' : '${applicationRecords.length}곳',
          style: TextStyle(
            fontSize: applicationRecords.isEmpty ? 13 : 12,
            fontWeight: applicationRecords.isEmpty ? FontWeight.w400 : FontWeight.w600,
            height: 1.4,
            color: applicationRecords.isEmpty ? AppColors.onSurfaceVariant : AppColors.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 16),
        if (applicationRecords.isEmpty)
          const AppCard(
            child: Text(
              '기업을 추가하면 경험·자소서·면접 답변을 연결할 수 있습니다.',
              style: TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.onSurfaceVariant),
            ),
          )
        else
          for (int i = 0; i < applicationRecords.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _ApplicationCard(
              record: applicationRecords[i],
              experiences: experiences,
              enabled: enabled,
              onDelete: onDeleteApplicationRecord,
              onEdit: onEditApplicationRecord,
            ),
          ],
      ],
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.record,
    required this.experiences,
    required this.enabled,
    required this.onDelete,
    this.onEdit,
  });

  final ApplicationRecord record;
  final List<Experience> experiences;
  final bool enabled;
  final ValueChanged<ApplicationRecord> onDelete;
  final ValueChanged<ApplicationRecord>? onEdit;

  List<String> get _linkedExperienceTitles {
    final Map<String, String> byId = {
      for (final Experience experience in experiences)
        experience.id: experience.title.trim().isEmpty ? '(제목 없음)' : experience.title.trim(),
    };
    return [
      for (final String id in record.linkedExperienceIds) byId[id] ?? '삭제된 경험',
    ];
  }

  String get _linkLine {
    final List<String> parts = <String>[];
    final List<String> titles = _linkedExperienceTitles;
    if (titles.isNotEmpty) {
      parts.add(titles.take(2).join(' · '));
      if (titles.length > 2) {
        parts.add('외 ${titles.length - 2}');
      }
    }
    if (record.submittedEssayVersionIds.isNotEmpty) {
      parts.add('자소서 ${record.submittedEssayVersionIds.length}');
    }
    if (record.linkedInterviewAnswerIds.isNotEmpty) {
      parts.add('면접 ${record.linkedInterviewAnswerIds.length}');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final String linkLine = _linkLine;
    final DateTime? deadline = record.deadline;
    final Widget details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${record.companyName} · ${record.position}'.softWrapWords(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
            ),
            if (record.status.trim().isNotEmpty) ...[
              const SizedBox(width: 8),
              _StatusBadge(label: record.status.trim()),
            ],
          ],
        ),
        if (deadline != null) ...[
          const SizedBox(height: 6),
          Text(
            '마감 ${deadline.year}.${deadline.month.toString().padLeft(2, '0')}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.onSurfaceVariant),
          ),
        ],
        if (record.jobPostingUrl.trim().isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            record.jobPostingUrl.trim(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
        ],
        if (record.notes.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            record.notes.trim().softWrapWords(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.onSurfaceVariant),
          ),
        ],
        if (linkLine.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            linkLine,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, color: AppColors.onSurfaceVariant),
          ),
        ],
      ],
    );

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: onEdit == null
                ? details
                : Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: enabled ? () => onEdit!(record) : null,
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                      child: details,
                    ),
                  ),
          ),
          IconButton(
            tooltip: '삭제',
            visualDensity: VisualDensity.compact,
            onPressed: enabled ? () => onDelete(record) : null,
            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.onPrimaryContainer,
        ),
      ),
    );
  }
}
