import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/core/config/local_ollama_preferences.dart';
import 'package:jasosupporter/core/utils/api_error_message.dart';
import 'package:jasosupporter/data/services/local_ollama_runtime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocalOllamaSetupState {
  const LocalOllamaSetupState({
    this.loading = true,
    this.installed = false,
    this.serving = false,
    this.runtimeDir = '',
    this.modelsDir = '',
    this.selectedModel = LocalOllamaConfig.model,
    this.installedModels = const <String>[],
    this.pull,
    this.installFraction,
    this.error,
  });

  final bool loading;
  final bool installed;
  final bool serving;
  final String runtimeDir;
  final String modelsDir;
  final String selectedModel;
  final List<String> installedModels;
  final OllamaPullProgress? pull;
  final double? installFraction;
  final String? error;

  bool modelReady(String modelId) => ollamaModelInstalled(installedModels, modelId);

  LocalOllamaSetupState copyWith({
    bool? loading,
    bool? installed,
    bool? serving,
    String? runtimeDir,
    String? modelsDir,
    String? selectedModel,
    List<String>? installedModels,
    OllamaPullProgress? pull,
    bool clearPull = false,
    double? installFraction,
    bool clearInstall = false,
    String? error,
    bool clearError = false,
  }) {
    return LocalOllamaSetupState(
      loading: loading ?? this.loading,
      installed: installed ?? this.installed,
      serving: serving ?? this.serving,
      runtimeDir: runtimeDir ?? this.runtimeDir,
      modelsDir: modelsDir ?? this.modelsDir,
      selectedModel: selectedModel ?? this.selectedModel,
      installedModels: installedModels ?? this.installedModels,
      pull: clearPull ? null : (pull ?? this.pull),
      installFraction: clearInstall ? null : (installFraction ?? this.installFraction),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class LocalOllamaSetupNotifier extends Notifier<LocalOllamaSetupState> {
  LocalOllamaRuntime? _runtime;

  LocalOllamaRuntime get runtime => _runtime ??= LocalOllamaRuntime();

  @override
  LocalOllamaSetupState build() {
    ref.keepAlive();
    Future<void>(refresh);
    return const LocalOllamaSetupState();
  }

  Future<void> refresh() async {
    final LocalOllamaRuntime current = runtime;
    final String selected = await LocalOllamaPreferences.readModel();
    final bool serving = await current.isServing();
    List<String> installed = const <String>[];
    String? error;
    if (serving) {
      try {
        installed = await current.installedModels();
      } catch (caught) {
        error = apiErrorMessage(caught);
      }
    }
    state = state.copyWith(
      loading: false,
      installed: current.isInstalled,
      serving: serving,
      runtimeDir: current.runtimeDir,
      modelsDir: current.modelsDir,
      selectedModel: preferredLocalModel(selected),
      installedModels: installed,
      error: error,
      clearError: error == null,
    );
  }

  Future<void> installRuntime() async {
    if (state.installed || state.installFraction != null) {
      return;
    }
    state = state.copyWith(clearError: true, installFraction: 0);
    try {
      await runtime.installRuntime(
        onProgress: (double fraction) {
          state = state.copyWith(installFraction: fraction);
        },
      );
      await runtime.ensureServing();
      state = state.copyWith(clearInstall: true);
      await refresh();
    } catch (caught) {
      state = state.copyWith(
        clearInstall: true,
        error: apiErrorMessage(caught),
      );
    }
  }

  Future<void> ensureServing() async {
    state = state.copyWith(clearError: true);
    try {
      await runtime.ensureServing();
      await refresh();
    } catch (caught) {
      state = state.copyWith(error: apiErrorMessage(caught));
    }
  }

  Future<void> useModel(String modelId) async {
    if (!LocalOllamaConfig.isCatalogModel(modelId)) {
      return;
    }
    await LocalOllamaPreferences.writeModel(modelId);
    state = state.copyWith(selectedModel: modelId, clearError: true);
  }

  Future<void> downloadModel(String modelId) async {
    if (!LocalOllamaConfig.registryPull ||
        !LocalOllamaConfig.isCatalogModel(modelId) ||
        state.pull != null) {
      return;
    }
    state = state.copyWith(
      clearError: true,
      pull: const OllamaPullProgress(status: '준비 중').withModel(modelId),
    );
    try {
      await runtime.ensureServing();
      await for (final OllamaPullProgress progress in runtime.pull(modelId)) {
        state = state.copyWith(
          pull: progress.withModel(modelId),
          serving: true,
          installed: true,
        );
        if (progress.done) {
          break;
        }
      }
      await useModel(modelId);
      state = state.copyWith(clearPull: true);
      await refresh();
    } catch (caught) {
      state = state.copyWith(
        clearPull: true,
        error: apiErrorMessage(caught),
      );
    }
  }
}

final localOllamaSetupProvider = NotifierProvider<LocalOllamaSetupNotifier, LocalOllamaSetupState>(
  LocalOllamaSetupNotifier.new,
);
