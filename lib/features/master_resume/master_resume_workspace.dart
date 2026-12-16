import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/data/providers/master_essay_selection_provider.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/data/services/export_service.dart';
import 'package:jasosupporter/core/constants/jaso_constants.dart';
import 'package:jasosupporter/features/master_resume/master_resume_tip_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Q1~Q6 문항 표시 + 문항별 초안 입력, 전체 초고 첨삭 탭.
class MasterResumeWorkspace extends ConsumerStatefulWidget {
  const MasterResumeWorkspace({
    super.key,
    required this.tabController,
    required this.qControllers,
    required this.fullDraftController,
    required this.targetJobController,
    required this.availableExperiences,
    required this.savedVersionCounts,
    required this.enabled,
    required this.onAiForQuestion,
    required this.onAiExperienceMatch,
    required this.onAiFullReview,
    required this.onSaveEssayVersion,
    required this.onLoadEssayVersion,
    required this.onDeleteEssayVersions,
  });

  final TabController tabController;
  final List<TextEditingController> qControllers;
  final TextEditingController fullDraftController;
  final TextEditingController targetJobController;
  final List<Experience> availableExperiences;
  final Map<int, int> savedVersionCounts;
  final bool enabled;
  final void Function(int qIndex0Based, List<String> selectedExperienceIds) onAiForQuestion;
  final void Function(int qIndex0Based) onAiExperienceMatch;
  final VoidCallback onAiFullReview;
  final Future<void> Function(int tabIndex, String body, List<String> selectedExperienceIds) onSaveEssayVersion;
  final Future<List<String>?> Function(int tabIndex) onLoadEssayVersion;
  final Future<void> Function(int tabIndex) onDeleteEssayVersions;

  @override
  ConsumerState<MasterResumeWorkspace> createState() => _MasterResumeWorkspaceState();
}

class _MasterResumeWorkspaceState extends ConsumerState<MasterResumeWorkspace> {
  bool _experiencesOpen = false;
  bool _reviewExperiencesOpen = false;

  MasterEssaySelectionNotifier get _selection => ref.read(masterEssaySelectionProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _consumePendingSelection());
  }

  @override
  void didUpdateWidget(covariant MasterResumeWorkspace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.availableExperiences.length != widget.availableExperiences.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _consumePendingSelection());
    }
  }

  void _consumePendingSelection() {
    if (!mounted) {
      return;
    }
    final List<String> pending = ref.read(masterEssayPendingSelectionProvider.notifier).takeAll();
    if (pending.isEmpty) {
      return;
    }
    final Set<String> availableIds = widget.availableExperiences.map((Experience e) => e.id).toSet();
    _selection.addAll(
      0,
      pending.where((String id) => availableIds.contains(id)),
    );
  }

  void _showTip(MasterResumeTipContent content) {
    final double height = MediaQuery.sizeOf(context).height * 0.72;
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            side: const BorderSide(color: AppColors.outline),
          ),
          child: SizedBox(
            width: 440,
            height: height > 560 ? 560 : height,
            child: MasterResumeTipPanel(
              content: content,
              onClose: () => Navigator.of(dialogContext).pop(),
            ),
          ),
        );
      },
    );
  }

  Future<void> _exportBundle(BuildContext context) async {
    final StringBuffer buf = StringBuffer();
    final String job = widget.targetJobController.text.trim();
    if (job.isNotEmpty) {
      buf.writeln('=== 지원 희망 직무 ===');
      buf.writeln(job);
      buf.writeln();
    }
    for (int i = 0; i < 6; i++) {
      buf.writeln('=== ${MasterQuestionCopy.all[i].id} ===');
      buf.writeln(widget.qControllers[i].text.trim());
      buf.writeln();
    }
    final String body = buf.toString().trim();
    if (body.isEmpty) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('저장할 문항 내용이 없습니다.')),
      );
      return;
    }
    await ExportService.pickFormatAndSaveRequest(
      context,
      request: ExportRequest(
        defaultBaseName: 'master_Q1_Q6',
        content: body,
        artifactType: ExportArtifactType.masterEssay,
        title: 'Q1~Q6 합본',
        sourceIds: ref
            .read(masterEssaySelectionProvider)
            .values
            .expand((Set<String> ids) => ids)
            .toSet()
            .toList(growable: false),
      ),
    );
  }

  Future<void> _export(BuildContext context, int tabIndex) async {
    final String body;
    final String name;
    if (tabIndex < 6) {
      body = widget.qControllers[tabIndex].text.trim();
      name = MasterQuestionCopy.all[tabIndex].id;
    } else {
      body = widget.fullDraftController.text.trim();
      name = "전체초고";
    }
    if (body.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("저장할 내용이 없습니다.")),
      );
      return;
    }
    await ExportService.pickFormatAndSaveRequest(
      context,
      request: ExportRequest(
        defaultBaseName: name,
        content: body,
        artifactType: ExportArtifactType.masterEssay,
        title: tabIndex < 6 ? MasterQuestionCopy.all[tabIndex].id : "전체 초고",
        sourceIds: tabIndex < 6 ? _selectedIdsForQuestion(tabIndex) : const [],
      ),
    );
  }

  List<String> _selectedIdsForQuestion(int index) {
    return _selection.idsFor(index);
  }

  int _versionCountForTab(int tabIndex) {
    return widget.savedVersionCounts[tabIndex] ?? 0;
  }

  void _toggleExperienceForQuestion(int questionIndex, String experienceId) {
    _selection.toggle(questionIndex, experienceId);
  }

  void _selectAllExperiencesForQuestion(int questionIndex) {
    _selection.selectAll(
      questionIndex,
      widget.availableExperiences.map((Experience e) => e.id),
    );
  }

  void _clearExperiencesForQuestion(int questionIndex) {
    _selection.clearQuestion(questionIndex);
  }

  Future<void> _loadVersion(int tabIndex) async {
    final List<String>? sourceIds = await widget.onLoadEssayVersion(tabIndex);
    if (sourceIds == null || tabIndex >= 6) {
      return;
    }
    _selection.replaceQuestion(tabIndex, sourceIds);
  }

  Widget _buildQuestionExperienceSelector(int questionIndex) {
    if (widget.availableExperiences.isEmpty) {
      return const Text(
        '저장된 경험이 없습니다. 경험 정리에서 카드를 추가하세요.',
        style: TextStyle(
          fontSize: 13,
          height: 1.45,
          color: AppColors.onSurfaceVariant,
        ),
      );
    }
    final Map<int, Set<String>> selectionByQuestion = ref.watch(masterEssaySelectionProvider);
    final Set<String> selected = selectionByQuestion[questionIndex] ?? const <String>{};
    final String summary = widget.availableExperiences
        .where((Experience experience) => selected.contains(experience.id))
        .map((Experience experience) {
          final String title = experience.title.trim();
          return title.isEmpty ? '(제목 없음)' : title;
        })
        .join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _experienceFoldHeader(
          label: _experiencesOpen
              ? '연결 경험'
              : (summary.isEmpty ? '연결 경험 없음' : '연결 경험  $summary'),
          open: _experiencesOpen,
          onTap: widget.enabled ? () => setState(() => _experiencesOpen = !_experiencesOpen) : null,
        ),
        if (_experiencesOpen) ...[
          Row(
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: AppColors.primary,
                ),
                onPressed: widget.enabled ? () => _selectAllExperiencesForQuestion(questionIndex) : null,
                child: const Text('전체'),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  foregroundColor: AppColors.onSurfaceVariant,
                ),
                onPressed: widget.enabled && selected.isNotEmpty
                    ? () => _clearExperiencesForQuestion(questionIndex)
                    : null,
                child: const Text('해제'),
              ),
            ],
          ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final Experience experience in widget.availableExperiences)
                FilterChip(
                  selected: selected.contains(experience.id),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  label: Text(
                    experience.title.trim().isEmpty ? '(제목 없음)' : experience.title.trim(),
                    overflow: TextOverflow.ellipsis,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected.contains(experience.id) ? AppColors.onPrimaryContainer : AppColors.onSurface,
                  ),
                  selectedColor: AppColors.primaryContainer,
                  backgroundColor: AppColors.surface,
                  side: BorderSide(
                    color: selected.contains(experience.id) ? AppColors.primary : AppColors.outline,
                  ),
                  onSelected: widget.enabled ? (_) => _toggleExperienceForQuestion(questionIndex, experience.id) : null,
                ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<List<String>>(masterEssayPendingSelectionProvider, (
      List<String>? previous,
      List<String> next,
    ) {
      if (next.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _consumePendingSelection());
      }
    });

    return Column(
      children: [
        Material(
          surfaceTintColor: Colors.transparent,
          color: AppColors.scaffold,
          child: TabBar(
            controller: widget.tabController,
            isScrollable: true,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.onSurfaceVariant,
            indicatorColor: AppColors.primary,
            dividerColor: AppColors.outlineVariant,
            tabs: [
              for (final q in MasterQuestionCopy.all) Tab(text: q.id),
              const Tab(text: "전체 첨삭"),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: widget.tabController,
            children: [
              for (int i = 0; i < 6; i++) _buildQuestionPage(context, i),
              _buildFullReviewPage(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionPage(BuildContext context, int i) {
    final MasterQuestionCopy q = MasterQuestionCopy.all[i];
    final int versions = _versionCountForTab(i);
    return _documentDesk(
      page: _DocumentPage(
        title: q.title,
        subtitle: q.body,
        meta: _buildQuestionExperienceSelector(i),
        controller: widget.qControllers[i],
        enabled: widget.enabled,
        hintText: '이 문항에 대한 답을 적어 주세요.',
        status: _manuscriptFooter(
          context: context,
          controller: widget.qControllers[i],
          limitLabel: '${q.charHint}, 공백 포함',
          versions: versions,
          tabIndex: i,
          tip: MasterResumeTipContent.forQuestion(q),
          leading: _statusAction(
            label: '경험 매칭',
            onPressed: widget.enabled ? () => widget.onAiExperienceMatch(i) : null,
          ),
          primary: _statusAction(
            label: '초안 작성',
            emphasized: true,
            onPressed: widget.enabled ? () => widget.onAiForQuestion(i, _selectedIdsForQuestion(i)) : null,
          ),
        ),
      ),
    );
  }

  Widget _buildFullReviewPage(BuildContext context) {
    final Map<int, Set<String>> selectionByQuestion = ref.watch(masterEssaySelectionProvider);
    final Set<String> allSelectedIds = selectionByQuestion.values.expand((Set<String> ids) => ids).toSet();
    final List<Experience> selectedExperiences = widget.availableExperiences
        .where((Experience e) => allSelectedIds.contains(e.id))
        .toList(growable: false);

    final int versions = _versionCountForTab(6);
    final String linked = selectedExperiences
        .map((Experience experience) {
          final String title = experience.title.trim();
          return title.isEmpty ? '(제목 없음)' : title;
        })
        .join(' · ');
    return _documentDesk(
      page: _DocumentPage(
        title: '전체 초고 첨삭',
        subtitle: '문항을 모아 읽고, 과장이나 빠진 연결을 점검합니다.',
        meta: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _experienceFoldHeader(
              label: _reviewExperiencesOpen
                  ? '연결 경험'
                  : (linked.isEmpty ? '연결 경험 없음' : '연결 경험  $linked'),
              open: _reviewExperiencesOpen,
              onTap: () => setState(() => _reviewExperiencesOpen = !_reviewExperiencesOpen),
            ),
            if (_reviewExperiencesOpen) ...[
              const SizedBox(height: 8),
              if (selectedExperiences.isEmpty)
                const Text(
                  '문항에서 고른 경험이 여기에 모입니다.',
                  style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.onSurfaceVariant),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final Experience experience in selectedExperiences)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        label: Text(
                          experience.title.trim().isEmpty ? '(제목 없음)' : experience.title.trim(),
                          overflow: TextOverflow.ellipsis,
                        ),
                        labelStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onPrimaryContainer,
                        ),
                        backgroundColor: AppColors.primaryContainer,
                        side: BorderSide.none,
                      ),
                  ],
                ),
            ],
          ],
        ),
        controller: widget.fullDraftController,
        enabled: widget.enabled,
        hintText: '전체 초고를 붙여 넣으세요.',
        status: _manuscriptFooter(
          context: context,
          controller: widget.fullDraftController,
          limitLabel: '문항별 분량을 합친 초고',
          versions: versions,
          tabIndex: 6,
          tip: MasterResumeTipContent.fullReview(),
          primary: _statusAction(
            label: '첨삭하기',
            emphasized: true,
            onPressed: widget.enabled ? widget.onAiFullReview : null,
          ),
        ),
      ),
    );
  }

  Widget _documentDesk({required Widget page}) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth >= 784 ? 720 : constraints.maxWidth;
        final bool flush = width >= 720;
        return ColoredBox(
          color: AppColors.scaffold,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: width,
              height: constraints.maxHeight,
              child: Padding(
                padding: EdgeInsets.fromLTRB(flush ? 0 : 16, 16, flush ? 0 : 16, 16),
                child: page,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statusAction({
    required String label,
    required VoidCallback? onPressed,
    bool emphasized = false,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: emphasized ? AppColors.primary : AppColors.onSurfaceVariant,
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: const Size(0, 32),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: TextStyle(
          fontSize: 13,
          fontWeight: emphasized ? FontWeight.w700 : FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
      child: Text(label),
    );
  }

  Widget _experienceFoldHeader({
    required String label,
    required bool open,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ),
            Icon(
              open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
              size: 18,
              color: AppColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _manuscriptFooter({
    required BuildContext context,
    required TextEditingController controller,
    required String limitLabel,
    required int versions,
    required int tabIndex,
    required MasterResumeTipContent tip,
    Widget? leading,
    required Widget primary,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: ListenableBuilder(
              listenable: controller,
              builder: (BuildContext context, Widget? child) {
                final String versionLabel = versions > 0 ? ' · 버전 $versions' : '';
                return Text(
                  '${controller.text.length}자 · $limitLabel$versionLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.3,
                    color: AppColors.onSurfaceVariant,
                  ),
                );
              },
            ),
          ),
          if (leading != null) leading,
          _overflowButton(context: context, tabIndex: tabIndex, tip: tip),
          primary,
        ],
      ),
    );
  }

  Widget _overflowButton({
    required BuildContext context,
    required int tabIndex,
    required MasterResumeTipContent tip,
  }) {
    final int versions = _versionCountForTab(tabIndex);
    return PopupMenuButton<String>(
      enabled: widget.enabled,
      tooltip: '더보기',
      padding: EdgeInsets.zero,
      color: AppColors.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.sm),
        side: const BorderSide(color: AppColors.outline),
      ),
      onSelected: (String action) {
        final String body = tabIndex < 6
            ? widget.qControllers[tabIndex].text.trim()
            : widget.fullDraftController.text.trim();
        final List<String> sourceIds = tabIndex < 6
            ? _selectedIdsForQuestion(tabIndex)
            : ref
                  .read(masterEssaySelectionProvider)
                  .values
                  .expand((Set<String> ids) => ids)
                  .toSet()
                  .toList(growable: false);
        switch (action) {
          case 'tip':
            _showTip(tip);
          case 'version':
            widget.onSaveEssayVersion(tabIndex, body, sourceIds);
          case 'load':
            _loadVersion(tabIndex);
          case 'export':
            _export(context, tabIndex);
          case 'bundle':
            _exportBundle(context);
          case 'delete':
            widget.onDeleteEssayVersions(tabIndex);
        }
      },
      itemBuilder: (BuildContext context) {
        return [
          const PopupMenuItem<String>(value: 'tip', child: Text('작성 팁')),
          const PopupMenuItem<String>(value: 'version', child: Text('버전 저장')),
          PopupMenuItem<String>(
            value: 'load',
            enabled: versions > 0,
            child: const Text('버전 불러오기'),
          ),
          const PopupMenuItem<String>(value: 'export', child: Text('파일로 저장')),
          const PopupMenuItem<String>(value: 'bundle', child: Text('Q1~Q6 합본 저장')),
          PopupMenuItem<String>(
            value: 'delete',
            enabled: versions > 0,
            child: const Text('저장본 삭제'),
          ),
        ];
      },
      icon: const Icon(Icons.more_horiz_rounded, color: AppColors.onSurfaceVariant),
    );
  }
}

class _DocumentPage extends StatelessWidget {
  const _DocumentPage({
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.controller,
    required this.enabled,
    required this.hintText,
    required this.status,
  });

  final String title;
  final String subtitle;
  final Widget meta;
  final TextEditingController controller;
  final bool enabled;
  final String hintText;
  final Widget status;

  static const TextStyle _kicker = TextStyle(
    fontSize: 12,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
    color: AppColors.onPrimaryContainer,
  );

  static const TextStyle _title = TextStyle(
    fontSize: 18,
    height: 1.35,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: AppColors.onSurface,
  );

  static const TextStyle _subtitle = TextStyle(
    fontSize: 13.5,
    height: 1.55,
    color: AppColors.onSurfaceVariant,
  );

  static const TextStyle _body = TextStyle(
    color: AppColors.onSurface,
    fontSize: 14.5,
    height: 1.7,
  );

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.outline),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: AppColors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 18, 28, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('질문', style: _kicker),
                    const SizedBox(height: 6),
                    Text(title, style: _title),
                    const SizedBox(height: 6),
                    Text(subtitle, style: _subtitle),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 120),
                      child: SingleChildScrollView(child: meta),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.outline),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 14, 28, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('답변', style: _kicker),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        enabled: enabled,
                        cursorColor: AppColors.primary,
                        cursorWidth: 1.4,
                        expands: true,
                        maxLines: null,
                        minLines: null,
                        textAlignVertical: TextAlignVertical.top,
                        style: _body,
                        decoration: InputDecoration(
                          hintText: hintText,
                          hintStyle: _body.copyWith(color: AppColors.onSurfaceVariant),
                          filled: false,
                          isCollapsed: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.fromLTRB(0, 8, 0, 8),
                        ),
                      ),
                    ),
                    status,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
