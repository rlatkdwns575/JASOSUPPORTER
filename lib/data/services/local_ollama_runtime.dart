import 'dart:convert';
import 'dart:io';

import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/core/config/ollama_layout.dart';
import 'package:http/http.dart' as http;

/// `/api/pull` NDJSON 한 줄.
class OllamaPullProgress {
  const OllamaPullProgress({
    required this.status,
    this.completed,
    this.total,
    this.failed = false,
    this.model,
  });

  final String status;
  final int? completed;
  final int? total;
  final bool failed;
  final String? model;

  OllamaPullProgress withModel(String modelId) {
    return OllamaPullProgress(
      status: status,
      completed: completed,
      total: total,
      failed: failed,
      model: modelId,
    );
  }

  bool get done => status == 'success';

  double? get fraction {
    final int? whole = total;
    final int? soFar = completed;
    if (whole == null || whole <= 0 || soFar == null) {
      return null;
    }
    final double value = soFar / whole;
    if (value < 0) {
      return 0;
    }
    if (value > 1) {
      return 1;
    }
    return value;
  }
}

/// Ollama pull 응답 한 줄을 진행 상태로 바꾼다.
OllamaPullProgress? parseOllamaPullLine(String line) {
  final String trimmed = line.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(trimmed);
  } on FormatException {
    return null;
  }
  if (decoded is! Map) {
    return null;
  }
  final Object? error = decoded['error'];
  if (error is String && error.trim().isNotEmpty) {
    return OllamaPullProgress(status: error.trim(), failed: true);
  }
  final Object? status = decoded['status'];
  if (status is! String || status.trim().isEmpty) {
    return null;
  }
  return OllamaPullProgress(
    status: status.trim(),
    completed: _asInt(decoded['completed']),
    total: _asInt(decoded['total']),
  );
}

int? _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}

/// `/api/tags` 본문에서 설치된 모델 이름을 꺼낸다.
List<String> ollamaInstalledModelNames(Object? raw) {
  if (raw is! Map) {
    return const <String>[];
  }
  final Object? models = raw['models'];
  if (models is! List) {
    return const <String>[];
  }
  final List<String> names = <String>[];
  for (final Object? item in models) {
    if (item is! Map) {
      continue;
    }
    final Object? name = item['name'];
    if (name is String && name.trim().isNotEmpty) {
      names.add(name.trim());
    }
  }
  return names;
}

/// 태그 이름이 `model:latest` 처럼 붙어도 같은 모델로 본다.
bool ollamaModelInstalled(List<String> names, String modelId) {
  final String id = modelId.trim();
  return names.any(
    (String name) => name == id || name.startsWith('$id:'),
  );
}

/// 고른 모델이 아직 없으면, 이미 받아 둔 목록 모델을 쓴다.
String preferInstalledCatalogModel({
  required String preferred,
  required List<String> installed,
}) {
  if (ollamaModelInstalled(installed, preferred)) {
    return preferred;
  }
  for (final LocalOllamaModelOption option in LocalOllamaConfig.catalog) {
    if (ollamaModelInstalled(installed, option.id)) {
      return option.id;
    }
  }
  return preferred;
}

/// 이 PC의 Ollama 실행 환경. 프로그램과 모델은 앱과 같은 드라이브에 둔다.
class LocalOllamaRuntime {
  LocalOllamaRuntime({
    http.Client? httpClient,
    String? executablePath,
    bool Function(String directory)? hasPubspec,
  }) : _http = httpClient ?? http.Client(),
       _executablePath = executablePath,
       _hasPubspec = hasPubspec;

  final http.Client _http;
  final String? _executablePath;
  final bool Function(String directory)? _hasPubspec;

  String get runtimeDir {
    return resolveOllamaRuntimeDir(
      executablePath: _executablePath ?? Platform.resolvedExecutable,
      hasPubspec: _hasPubspec ?? (String directory) => File('$directory/pubspec.yaml').existsSync(),
    );
  }

  String get executableFile => '$runtimeDir/ollama.exe';

  String get modelsDir => ollamaModelsDir(runtimeDir);

  bool get isInstalled => File(executableFile).existsSync();

  Future<bool> isServing() async {
    try {
      final http.Response response = await _http
          .get(Uri.parse('${LocalOllamaConfig.baseUrl}/api/tags'))
          .timeout(const Duration(seconds: 2));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> installedModels() async {
    final http.Response response = await _http
        .get(Uri.parse('${LocalOllamaConfig.baseUrl}/api/tags'))
        .timeout(const Duration(seconds: 5));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const LocalOllamaUnavailable('설치된 모델 목록을 읽지 못했습니다.');
    }
    return ollamaInstalledModelNames(jsonDecode(response.body));
  }

  /// 이미 떠 있으면 그대로 둔다. 꺼져 있으면 모델 폴더를 이 드라이브로 지정하고 켠다.
  Future<void> ensureServing() async {
    if (await isServing()) {
      return;
    }
    if (!isInstalled) {
      throw const LocalOllamaUnavailable(
        'Ollama 실행 환경이 없습니다. 설정에서 받아 주세요.',
      );
    }
    await Directory(modelsDir).create(recursive: true);
    await Process.start(
      executableFile,
      <String>['serve'],
      environment: _childEnvironment(
        modelsDir: modelsDir,
        tempDir: null,
      ),
      mode: ProcessStartMode.detached,
    );
    final DateTime deadline = DateTime.now().add(const Duration(seconds: 20));
    while (DateTime.now().isBefore(deadline)) {
      if (await isServing()) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }
    throw const LocalOllamaUnavailable(
      'Ollama를 켰지만 연결되지 않습니다. 잠시 후 설정에서 다시 확인해 주세요.',
    );
  }

  Stream<OllamaPullProgress> pull(String modelId) async* {
    final http.Request request =
        http.Request(
            'POST',
            Uri.parse('${LocalOllamaConfig.baseUrl}/api/pull'),
          )
          ..headers['Content-Type'] = 'application/json'
          ..body = jsonEncode(<String, Object>{
            'name': modelId,
            'stream': true,
          });
    final http.StreamedResponse response = await _http.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const LocalOllamaUnavailable('모델을 받지 못했습니다.');
    }
    final Stream<String> lines = response.stream.transform(utf8.decoder).transform(const LineSplitter());
    await for (final String line in lines) {
      final OllamaPullProgress? progress = parseOllamaPullLine(line);
      if (progress == null) {
        continue;
      }
      if (progress.failed) {
        throw LocalOllamaUnavailable(progress.status);
      }
      yield progress;
    }
  }

  /// 설치 파일을 앱 드라이브에 받고, 그 폴더에 조용히 설치한다.
  Future<void> installRuntime({
    void Function(double fraction)? onProgress,
  }) async {
    if (isInstalled) {
      return;
    }
    final String setupPath = ollamaInstallerPath(runtimeDir);
    final String tempDir = '${ollamaParentPath(runtimeDir)}/ollama-tmp';
    await Directory(tempDir).create(recursive: true);
    await Directory(runtimeDir).create(recursive: true);
    await _downloadInstaller(setupPath, onProgress);
    final ProcessResult result = await Process.run(
      setupPath,
      <String>[
        '/VERYSILENT',
        '/SUPPRESSMSGBOXES',
        '/NORESTART',
        '/DIR=$runtimeDir',
      ],
      environment: _childEnvironment(modelsDir: modelsDir, tempDir: tempDir),
    );
    if (result.exitCode != 0 || !isInstalled) {
      throw LocalOllamaUnavailable(
        'Ollama 설치가 끝나지 않았습니다. 끝코드 ${result.exitCode}',
      );
    }
  }

  Future<void> _downloadInstaller(
    String setupPath,
    void Function(double fraction)? onProgress,
  ) async {
    final File file = File(setupPath);
    if (file.existsSync() && file.lengthSync() > 1000000000) {
      onProgress?.call(1);
      return;
    }
    final http.Request request = http.Request(
      'GET',
      Uri.parse(LocalOllamaConfig.windowsInstallerUrl),
    );
    final http.StreamedResponse response = await _http.send(request);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const LocalOllamaUnavailable('Ollama 설치 파일을 받지 못했습니다.');
    }
    final int? total = response.contentLength;
    final IOSink sink = file.openWrite();
    var received = 0;
    try {
      await for (final List<int> chunk in response.stream) {
        received += chunk.length;
        sink.add(chunk);
        if (total != null && total > 0) {
          onProgress?.call(received / total);
        }
      }
    } finally {
      await sink.close();
    }
  }

  Map<String, String> _childEnvironment({
    required String modelsDir,
    required String? tempDir,
  }) {
    final Map<String, String> env = <String, String>{
      'PATH': Platform.environment['PATH'] ?? '',
      'SYSTEMROOT': Platform.environment['SYSTEMROOT'] ?? r'C:\Windows',
      'OLLAMA_MODELS': modelsDir.replaceAll('/', '\\'),
      'OLLAMA_HOST': '127.0.0.1:11434',
    };
    final String? profile = Platform.environment['USERPROFILE'];
    if (profile != null && profile.isNotEmpty) {
      env['USERPROFILE'] = profile;
    }
    if (tempDir != null) {
      final String windowsTemp = tempDir.replaceAll('/', '\\');
      env['TEMP'] = windowsTemp;
      env['TMP'] = windowsTemp;
    }
    return env;
  }
}
