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
    return '불가 · RunPod Pod Start 필요';
  }

  /// 설정 화면 RunPod 가이드에 쓸 짧은 상태 한 줄.
  String get runPodGuideStatusLine {
    if (!isLocalLlm || !ollamaConfigured) {
      return '서버 OLLAMA_* 설정을 확인하세요.';
    }
    if (ollamaReachable == true) {
      return 'AI 연결됨. 작업이 끝나면 RunPod에서 Pod를 Stop 하세요.';
    }
    if (ollamaReachable == false) {
      return 'AI 끊김. RunPod 콘솔에서 Pod를 Start → 1~3분 대기 → 상태 새로고침.';
    }
    return 'AI 상태를 아직 확인하지 못했습니다. «상태 새로고침»을 눌러 주세요.';
  }

  String get cloudAiLabel => '비활성 — Ollama만 사용';
}
