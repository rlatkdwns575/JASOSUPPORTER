/// Ollama 실행 파일과 모델이 놓이는 폴더. 앱과 같은 드라이브에 둔다.
String ollamaParentPath(String path) {
  final String normalized = path.replaceAll('\\', '/');
  final int slash = normalized.lastIndexOf('/');
  if (slash < 0) {
    return normalized;
  }
  if (slash == 0) {
    return '/';
  }
  return normalized.substring(0, slash);
}

/// 개발 중에는 저장소의 `tools/ollama`, 설치된 앱은 실행 파일 옆이다.
String resolveOllamaRuntimeDir({
  required String executablePath,
  required bool Function(String directory) hasPubspec,
}) {
  String dir = ollamaParentPath(executablePath);
  for (var i = 0; i < 12; i++) {
    if (hasPubspec(dir)) {
      return '$dir/tools/ollama';
    }
    final String parent = ollamaParentPath(dir);
    if (parent == dir) {
      break;
    }
    dir = parent;
  }
  return '${ollamaParentPath(executablePath)}/ollama-runtime';
}

/// 모델 가중치. 실행 파일 폴더의 형제 디렉터리라 빌드 폴더와 섞이지 않는다.
String ollamaModelsDir(String runtimeDir) {
  return '${ollamaParentPath(runtimeDir)}/ollama-models';
}

String ollamaInstallerPath(String runtimeDir) {
  return '${ollamaParentPath(runtimeDir)}/OllamaSetup.exe';
}
