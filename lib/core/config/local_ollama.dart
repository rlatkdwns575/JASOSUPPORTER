import 'package:flutter/foundation.dart';

/// 설정에서 받는 기본 생성 모델. 네 코칭 이름은 이 모델 위의 출력 형식이다.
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

  /// 고정 모델. jaso-balance 등은 이 모델의 출력 형식이다.
  static const String model = 'qwen3.8:27b';

  static const String familyName = 'jaso-coach';

  /// 기본 모델은 공개 모델이다. 네 출력 형식 이름은 따로 받지 않는다.
  static const bool registryPull = true;

  static const String toolMarker = '[lookup_experience]';
  static const String applicationToolMarker = '[lookup_application]';
  static const List<String> toolMarkers = <String>[toolMarker, applicationToolMarker];

  static const String specModel = 'Qwen 3.8 27B';
  static const String specSize = '약 18GB';
  static const String specMemory = '32GB 이상';
  static const String specGpu = '외장 GPU, VRAM 16GB 이상';
  static const String specNote =
      'jaso-coach는 qwen3.8:27b 한 모델을 씁니다. '
      'jaso-balance, jaso-evidence, jaso-insight, jaso-scan은 가중치가 아니라 출력 형식입니다. '
      '경험과 지원 기록은 도구가 카드에서 읽습니다. 기본 모델이 없으면 다른 모델로 대신 생성하지 않습니다. '
      '내장 그래픽은 발열과 끊김이 큽니다. 메모리 16GB와 Iris Xe는 권장보다 낮습니다. '
      'Android에서는 사용할 수 없습니다.';

  /// Ollama에 붙이는 시스템 지시. 생성 모델이 바뀌어도 한국어를 유지한다.
  static const String koreanOnlySystem =
      '답변 전체는 한국어만 사용한다. 중국어 문장, 한자 문단, 중국어 단어 나열을 쓰지 않는다. '
      '문장 중간에 언어를 바꾸지 않는다. 사용자가 적은 고유명사만 원문 그대로 둔다.';
  static const String windowsInstallerUrl =
      'https://github.com/ollama/ollama/releases/download/v0.40.21/OllamaSetup.exe';

  static const List<LocalOllamaModelOption> catalog = <LocalOllamaModelOption>[
    LocalOllamaModelOption(
      id: model,
      label: model,
      sizeLabel: specSize,
      memoryLabel: specMemory,
    ),
  ];

  static bool isCatalogModel(String id) {
    final String trimmed = id.trim();
    return trimmed == model || trimmed.startsWith('$model:');
  }

  /// 웹은 사용자 PC의 Ollama에 연결하지 않는다.
  static bool get useOnThisDevice => !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;
}

/// 저장된 선택이 기본 모델이 아니면 기본 모델을 쓴다. 예전 출력 형식 이름도 기본 모델로 본다.
String preferredLocalModel(String saved) {
  final String id = saved.trim();
  if (LocalOllamaConfig.isCatalogModel(id)) {
    return LocalOllamaConfig.model;
  }
  return LocalOllamaConfig.model;
}

/// 코칭 생성 모델. 출력 형식 이름과 서버 제안은 모델 태그로 쓰지 않는다.
String resolveLocalGenerationModel({
  required String requested,
  required String saved,
  required String serverSuggested,
  String coachStyle = '',
}) {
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
