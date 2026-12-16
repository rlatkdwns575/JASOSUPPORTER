import 'package:flutter/foundation.dart';

/// 설정에서 고르는 로컬 모델. 앱이 이 파일을 따로 받는다.
class LocalOllamaModelOption {
  const LocalOllamaModelOption({
    required this.id,
    required this.label,
    required this.sizeLabel,
    required this.memoryLabel,
  });

  final String id;
  final String label;
  final String sizeLabel;
  final String memoryLabel;
}

/// Windows 앱이 이 PC에서 돌리는 Ollama.
class LocalOllamaConfig {
  const LocalOllamaConfig._();

  static const String baseUrl = 'http://127.0.0.1:11434';

  /// Windows 코칭 기본 모델. Qwen 2.5는 중국어로 바뀌고, Qwen 3 8B는 기호만 출력한다.
  static const String model = 'qwen3.8:27b';

  static const String specModel = 'Qwen 3.8 27B';
  static const String specSize = '약 18GB';
  static const String specMemory = '32GB 이상';
  static const String specGpu = '외장 GPU, VRAM 16GB 이상';
  static const String specNote = '내장 그래픽은 발열과 끊김이 큽니다. 메모리 16GB와 Iris Xe는 권장보다 낮습니다.';

  /// Ollama에 붙이는 시스템 지시. 생성 모델이 바뀌어도 한국어를 유지한다.
  static const String koreanOnlySystem =
      '답변 전체는 한국어만 사용한다. 중국어 문장, 한자 문단, 중국어 단어 나열을 쓰지 않는다. '
      '문장 중간에 언어를 바꾸지 않는다. 사용자가 적은 고유명사만 원문 그대로 둔다.';
  static const String windowsInstallerUrl =
      'https://github.com/ollama/ollama/releases/download/v0.40.21/OllamaSetup.exe';

  static const List<LocalOllamaModelOption> catalog = <LocalOllamaModelOption>[
    LocalOllamaModelOption(
      id: model,
      label: specModel,
      sizeLabel: specSize,
      memoryLabel: specMemory,
    ),
  ];

  static bool isCatalogModel(String id) {
    final String trimmed = id.trim();
    return catalog.any((LocalOllamaModelOption option) => option.id == trimmed);
  }

  /// 웹은 사용자 PC의 Ollama에 연결하지 않는다.
  static bool get useOnThisDevice => !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
}

/// 저장된 선택이 없거나 목록에 없으면 현재 기본 모델을 쓴다.
String preferredLocalModel(String saved) {
  final String id = saved.trim();
  if (LocalOllamaConfig.isCatalogModel(id)) {
    return id;
  }
  return LocalOllamaConfig.model;
}

/// 코칭에 쓸 로컬 모델. 서버가 다른 이름을 돌려줘도 목록에 있는 선택을 우선한다.
String resolveLocalGenerationModel({
  required String requested,
  required String saved,
  required String serverSuggested,
}) {
  for (final String candidate in <String>[requested, saved, serverSuggested]) {
    final String id = candidate.trim();
    if (LocalOllamaConfig.isCatalogModel(id)) {
      return id;
    }
  }
  final String server = serverSuggested.trim();
  if (server.isNotEmpty) {
    return server;
  }
  return LocalOllamaConfig.model;
}

/// 이 PC에서 Ollama가 꺼져 있거나 모델이 없을 때.
class LocalOllamaUnavailable implements Exception {
  const LocalOllamaUnavailable([this.detail]);

  final String? detail;

  @override
  String toString() => 'LocalOllamaUnavailable';
}

/// Chrome 등 웹에서는 코칭 생성을 하지 않는다.
class CoachingRequiresWindowsApp implements Exception {
  const CoachingRequiresWindowsApp();

  @override
  String toString() => 'CoachingRequiresWindowsApp';
}
