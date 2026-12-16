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

  /// 묶음 이름 jaso-coach의 기본 가중치.
  static const String model = 'jaso-balance';

  static const String familyName = 'jaso-coach';

  /// 공개 레지스트리에서 받지 않는다. 학습 뒤 이 PC에서 만든다.
  static const bool registryPull = false;

  static const String specModel = 'jaso-coach';
  static const String specSize = '가중치 4개';
  static const String specMemory = '이 PC의 Ollama';
  static const String specGpu = 'Windows 전용';
  static const String specNote =
      'jaso-coach는 jaso-balance, jaso-evidence, jaso-insight, jaso-scan을 묶은 이름입니다. '
      '고른 가중치가 이 PC에 있을 때만 코칭합니다. '
      '없으면 다른 모델로 대신 생성하지 않습니다. Android에서는 사용할 수 없습니다.';

  /// Ollama에 붙이는 시스템 지시. 생성 모델이 바뀌어도 한국어를 유지한다.
  static const String koreanOnlySystem =
      '답변 전체는 한국어만 사용한다. 중국어 문장, 한자 문단, 중국어 단어 나열을 쓰지 않는다. '
      '문장 중간에 언어를 바꾸지 않는다. 사용자가 적은 고유명사만 원문 그대로 둔다.';
  static const String windowsInstallerUrl =
      'https://github.com/ollama/ollama/releases/download/v0.40.21/OllamaSetup.exe';

  static const List<LocalOllamaModelOption> catalog = <LocalOllamaModelOption>[
    LocalOllamaModelOption(
      id: 'jaso-balance',
      label: 'jaso-balance',
      sizeLabel: 'Qwen + QLoRA',
      memoryLabel: familyName,
    ),
    LocalOllamaModelOption(
      id: 'jaso-evidence',
      label: 'jaso-evidence',
      sizeLabel: 'Qwen + QLoRA',
      memoryLabel: familyName,
    ),
    LocalOllamaModelOption(
      id: 'jaso-insight',
      label: 'jaso-insight',
      sizeLabel: 'Qwen + QLoRA',
      memoryLabel: familyName,
    ),
    LocalOllamaModelOption(
      id: 'jaso-scan',
      label: 'jaso-scan',
      sizeLabel: 'Qwen + QLoRA',
      memoryLabel: familyName,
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

/// 코칭에 쓸 가중치. 목록에 있는 id만 쓰고, 없으면 jaso-balance다.
String resolveLocalGenerationModel({
  required String requested,
  required String saved,
  required String serverSuggested,
  String coachStyle = '',
}) {
  for (final String candidate in <String>[coachStyle, requested, saved, serverSuggested]) {
    final String id = candidate.trim();
    if (LocalOllamaConfig.isCatalogModel(id)) {
      return id;
    }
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
