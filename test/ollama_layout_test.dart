import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/core/config/ollama_layout.dart';
import 'package:jasosupporter/data/services/local_ollama_runtime.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('runtime dir stays on the project drive', () {
    final String dir = resolveOllamaRuntimeDir(
      executablePath: r'D:\Project Files\JASOSUPPORTER\build\windows\x64\runner\Debug\jasosupporter.exe',
      hasPubspec: (String directory) => directory.endsWith('JASOSUPPORTER'),
    );

    expect(dir, 'D:/Project Files/JASOSUPPORTER/tools/ollama');
    expect(
      ollamaModelsDir(dir),
      'D:/Project Files/JASOSUPPORTER/tools/ollama-models',
    );
    expect(
      ollamaInstallerPath(dir),
      'D:/Project Files/JASOSUPPORTER/tools/OllamaSetup.exe',
    );
  });

  test('installed app keeps the runtime beside the executable', () {
    final String dir = resolveOllamaRuntimeDir(
      executablePath: r'D:\Apps\JasoSupporter\jasosupporter.exe',
      hasPubspec: (String directory) => false,
    );

    expect(dir, 'D:/Apps/JasoSupporter/ollama-runtime');
  });

  test('pull line reports fraction and failure', () {
    final OllamaPullProgress? progress = parseOllamaPullLine(
      '{"status":"pulling","completed":470000000,"total":4700000000}',
    );

    expect(progress, isNotNull);
    expect(progress!.fraction, closeTo(0.1, 0.001));
    expect(parseOllamaPullLine('{"error":"disk"}')!.failed, isTrue);
    expect(parseOllamaPullLine('not-json'), isNull);
  });

  test('tag names match a model with the latest suffix', () {
    final List<String> names = ollamaInstalledModelNames(<String, Object>{
      'models': <Map<String, String>>[
        <String, String>{'name': 'qwen2.5:7b-instruct:latest'},
      ],
    });

    expect(ollamaModelInstalled(names, 'qwen2.5:7b-instruct'), isTrue);
    expect(ollamaModelInstalled(names, 'qwen2.5:1.5b-instruct'), isFalse);
  });

  test('an uninstalled preference uses the catalog model already on disk', () {
    expect(
      preferInstalledCatalogModel(
        preferred: 'qwen2.5:7b-instruct',
        installed: <String>['qwen3.8:27b'],
      ),
      'qwen3.8:27b',
    );
    expect(
      preferInstalledCatalogModel(
        preferred: 'qwen3.8:27b',
        installed: <String>['qwen3.8:27b'],
      ),
      'qwen3.8:27b',
    );
  });

  test('retired local models move to Qwen 3.8 27B', () {
    expect(preferredLocalModel(''), 'qwen3.8:27b');
    expect(preferredLocalModel('qwen2.5:7b-instruct'), 'qwen3.8:27b');
    expect(preferredLocalModel('qwen3:8b'), 'qwen3.8:27b');
    expect(preferredLocalModel('qwen3.8:27b'), 'qwen3.8:27b');
  });

  test('a saved catalog model is used instead of the server name', () {
    expect(
      resolveLocalGenerationModel(
        requested: 'jaso-coach',
        saved: 'qwen3.8:27b',
        serverSuggested: 'jaso-coach',
      ),
      'qwen3.8:27b',
    );
  });
}
