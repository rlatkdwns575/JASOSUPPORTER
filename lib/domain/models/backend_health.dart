/// FastAPI `/health` 응답.
class BackendHealth {
  const BackendHealth({
    required this.status,
    required this.geminiEnabled,
    required this.authRequired,
    this.jwtSecretConfigured = true,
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
      genaiSdk: json['genaiSdk']?.toString(),
      llmProvider: json['llmProvider']?.toString() ?? 'ollama',
      ollamaConfigured: json['ollamaConfigured'] != false,
      ollamaReachable: json.containsKey('ollamaReachable')
          ? json['ollamaReachable'] == true
          : null,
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
      return '가능';
    }
    return '불가 (RunPod Stop? Start 후 재시도)';
  }

  String get cloudAiLabel => '비활성 — Ollama만 사용';
}
