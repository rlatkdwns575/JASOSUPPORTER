import 'dart:async';

import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/data/providers/coach_prefs_provider.dart';
import 'package:jasosupporter/core/theme/app_colors.dart';
import 'package:jasosupporter/core/utils/string_extensions.dart';
import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/data/providers/local_ollama_provider.dart';
import 'package:jasosupporter/data/services/local_ollama_runtime.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 설정에서 Ollama 실행 환경과 모델을 받는 카드.
class LocalOllamaPanel extends ConsumerStatefulWidget {
  const LocalOllamaPanel({super.key, this.showTitle = true});

  final bool showTitle;

  @override
  ConsumerState<LocalOllamaPanel> createState() => _LocalOllamaPanelState();
}

class _LocalOllamaPanelState extends ConsumerState<LocalOllamaPanel> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    if (!LocalOllamaConfig.useOnThisDevice) {
      return;
    }
    _refreshTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      final LocalOllamaSetupState state = ref.read(localOllamaSetupProvider);
      if (state.pull != null || state.installFraction != null) {
        return;
      }
      ref.read(localOllamaSetupProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!LocalOllamaConfig.useOnThisDevice) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.showTitle) ...[
              const SectionHeader(
                title: 'AI · 로컬 Ollama',
                icon: Icons.memory_outlined,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            const Text(
              'JasoSupporter는 Windows 전용 앱입니다. Android에서는 사용할 수 없습니다.',
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final LocalOllamaSetupState state = ref.watch(localOllamaSetupProvider);
    final LocalOllamaSetupNotifier notifier = ref.read(localOllamaSetupProvider.notifier);
    final bool busy = state.pull != null || state.installFraction != null;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showTitle) ...[
            const SectionHeader(
              title: 'AI · 로컬 Ollama',
              icon: Icons.memory_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          const Text(
            '실행 환경과 모델은 이 앱과 같은 드라이브에 받습니다.',
            style: TextStyle(
              fontSize: 13,
              height: 1.45,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          const _HardwareSpecTable(),
          const SizedBox(height: 16),
          _InfoLine(
            label: '실행 환경',
            value: state.loading
                ? '확인 중'
                : state.installed
                ? '설치됨'
                : '없음',
          ),
          const SizedBox(height: 6),
          _InfoLine(
            label: '연결',
            value: state.serving ? '켜짐' : '꺼짐',
          ),
          if (state.installFraction != null) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(value: state.installFraction),
            const SizedBox(height: 4),
            Text(
              '실행 환경 받는 중 ${(state.installFraction! * 100).round()}%',
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
          if (!state.loading && !state.installed) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: busy ? null : notifier.installRuntime,
                icon: const Icon(Icons.download_outlined, size: 18),
                label: const Text('Ollama 받기'),
              ),
            ),
          ],
          if (state.installed && !state.serving && !state.loading) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: busy ? null : notifier.ensureServing,
                icon: const Icon(Icons.play_arrow_outlined, size: 18),
                label: const Text('Ollama 켜기'),
              ),
            ),
          ],
          const SizedBox(height: 14),
          for (final LocalOllamaModelOption option in LocalOllamaConfig.catalog) ...[
            _ModelRow(
              option: option,
              ready: state.modelReady(option.id),
              selected: state.selectedModel == option.id,
              pull: state.pull,
              busy: busy,
              onUse: () {
                notifier.useModel(option.id);
                ref.read(selectedCoachStyleProvider.notifier).select(option.id);
              },
              onDownload: () => notifier.downloadModel(option.id),
              allowDownload: LocalOllamaConfig.registryPull,
            ),
            if (option != LocalOllamaConfig.catalog.last) const Divider(height: 18, color: AppColors.outlineVariant),
          ],
          if (state.error != null) ...[
            const SizedBox(height: 10),
            Text(
              state.error!.softWrapWords(),
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: AppColors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ModelRow extends StatelessWidget {
  const _ModelRow({
    required this.option,
    required this.ready,
    required this.selected,
    required this.pull,
    required this.busy,
    required this.onUse,
    required this.onDownload,
    required this.allowDownload,
  });

  final LocalOllamaModelOption option;
  final bool ready;
  final bool selected;
  final OllamaPullProgress? pull;
  final bool busy;
  final VoidCallback onUse;
  final VoidCallback onDownload;
  final bool allowDownload;

  @override
  Widget build(BuildContext context) {
    final bool thisPull = pull?.model == option.id;
    final double? fraction = thisPull ? pull!.fraction : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    option.sizeLabel,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _ModelAction(
              ready: ready,
              selected: selected,
              pulling: thisPull,
              busy: busy,
              fraction: fraction,
              onUse: onUse,
              onDownload: onDownload,
              allowDownload: allowDownload,
            ),
          ],
        ),
        if (thisPull) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(value: fraction),
          const SizedBox(height: 4),
          Text(
            fraction == null ? pull!.status : '받는 중 ${(fraction * 100).round()}%',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _ModelAction extends StatelessWidget {
  const _ModelAction({
    required this.ready,
    required this.selected,
    required this.pulling,
    required this.busy,
    required this.fraction,
    required this.onUse,
    required this.onDownload,
    required this.allowDownload,
  });

  final bool ready;
  final bool selected;
  final bool pulling;
  final bool busy;
  final double? fraction;
  final VoidCallback onUse;
  final VoidCallback onDownload;
  final bool allowDownload;

  @override
  Widget build(BuildContext context) {
    if (ready && selected) {
      return const Text(
        '사용 중',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      );
    }
    if (ready) {
      return OutlinedButton(
        onPressed: busy ? null : onUse,
        child: const Text('이 모델 사용'),
      );
    }
    if (pulling) {
      final String label = fraction == null ? '받는 중' : '${(fraction! * 100).round()}%';
      return Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      );
    }
    if (!allowDownload) {
      return const Text(
        '학습 후 이 PC에 둡니다',
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurfaceVariant,
        ),
      );
    }
    return FilledButton(
      onPressed: busy ? null : onDownload,
      child: const Text('받기'),
    );
  }
}

class _HardwareSpecTable extends StatelessWidget {
  const _HardwareSpecTable();

  static const List<(String, String)> _rows = <(String, String)>[
    ('이름', LocalOllamaConfig.specModel),
    ('구성', LocalOllamaConfig.specSize),
    ('실행', LocalOllamaConfig.specMemory),
    ('대상', LocalOllamaConfig.specGpu),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '권장 사양',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < _rows.length; i++) ...[
          if (i > 0) const Divider(height: 1, thickness: 1, color: AppColors.outline),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 64,
                  child: Text(
                    _rows[i].$1,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    _rows[i].$2,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: AppColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 4),
        const Text(
          LocalOllamaConfig.specNote,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.45,
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              height: 1.35,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
