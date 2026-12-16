/// FastAPI `/health` 응답.
class BackendHealth {
  const BackendHealth({
    required this.status,
    required this.geminiEnabled,
    required this.authRequired,
    this.jwtSecretConfigured = true,
    this.corsOpen,
    this.genaiSdk,
    this.llmProvider = 'ollama',
    this.ollamaConfigured = true,
    this.ollamaReachable,
    this.cloudAiEnabled = false,
    this.localModel,
  });

  final String status;
  final bool geminiEnabled;
  final bool authRequired;
  final bool jwtSecretConfigured;

  /// null = 구버전 서버. true = CORS `*`(또는 비어 있음).
  final bool? corsOpen;
  final String? genaiSdk;
  final String llmProvider;
  final bool ollamaConfigured;

  /// null = 서버가 필드를 안 보냄(구버전). true/false = 프로브 결과.
  final bool? ollamaReachable;
  final bool cloudAiEnabled;
  final String? localModel;

  bool get isOk => status == 'ok';

  bool get isLocalLlm => llmProvider == 'ollama';

  factory BackendHealth.fromJson(Map<String, dynamic> json) {
    return BackendHealth(
      status: '${json['status'] ?? ''}',
      geminiEnabled: json['gemini'] == true,
      authRequired: json['authRequired'] == true,
      jwtSecretConfigured: json['jwtSecretConfigured'] != false,
      corsOpen: json.containsKey('corsOpen') ? json['corsOpen'] == true : null,
      genaiSdk: json['genaiSdk']?.toString(),
      llmProvider: json['llmProvider']?.toString() ?? 'ollama',
      ollamaConfigured: json['ollamaConfigured'] != false,
      ollamaReachable: json.containsKey('ollamaReachable') ? json['ollamaReachable'] == true : null,
      cloudAiEnabled: json['cloudAiEnabled'] == true,
      localModel: json['localModel']?.toString(),
    );
  }

  String get statusLabel {
    if (!isOk) {
      return '비정상';
    }
    return '정상';
  }

  String get geminiLabel => geminiEnabled ? '활성' : '비활성 (키 없음)';

  String get authRequiredLabel => authRequired ? 'JWT 필수' : 'Soft ID 허용';

  String get corsLabel {
    if (corsOpen == null) {
      return '미확인';
    }
    if (corsOpen!) {
      return '전체 허용(*) · Web이면 origin 제한 권장';
    }
    return 'allowlist';
  }

  String get llmProviderLabel {
    if (isLocalLlm) {
      final String model = localModel ?? 'jaso-coach';
      return 'Ollama · $model';
    }
    return '미설정';
  }

  String get ollamaReachableLabel {
    if (ollamaReachable == null) {
      return '미확인';
    }
    if (ollamaReachable!) {
      return '가능 · AI 사용 가능';
    }
    return '이 PC의 Ollama를 확인해 주세요';
  }

  /// 설정 화면 로컬 Ollama 안내 한 줄.
  String get runPodGuideStatusLine {
    if (ollamaReachable == true) {
      return '서버에도 모델이 연결되어 있습니다. Windows 앱은 이 PC의 Ollama를 사용합니다.';
    }
    return 'Windows 앱이 이 PC의 Ollama에서 jaso-coach 가중치를 고릅니다. '
        '없는 가중치는 다른 모델로 대신하지 않습니다.';
  }

  String get cloudAiLabel => '비활성 — Ollama만 사용';
}
