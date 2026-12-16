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

  test('a missing weight is not replaced by another installed model', () {
    expect(
      preferInstalledCatalogModel(
        preferred: 'jaso-insight',
        installed: <String>['qwen3.8:27b', 'jaso-balance'],
      ),
      'jaso-insight',
    );
    expect(
      preferInstalledCatalogModel(
        preferred: 'qwen3.8:27b',
        installed: <String>['qwen3.8:27b', 'jaso-evidence'],
      ),
      'jaso-balance',
    );
  });

  test('retired local models move to the default weight', () {
    expect(preferredLocalModel(''), 'jaso-balance');
    expect(preferredLocalModel('qwen2.5:7b-instruct'), 'jaso-balance');
    expect(preferredLocalModel('qwen3:8b'), 'jaso-balance');
    expect(preferredLocalModel('qwen3.8:27b'), 'jaso-balance');
    expect(preferredLocalModel('jaso-scan'), 'jaso-scan');
  });

  test('the selected weight is the generation model', () {
    expect(
      resolveLocalGenerationModel(
        requested: 'qwen3.8:27b',
        saved: 'jaso-balance',
        serverSuggested: 'jaso-coach',
        coachStyle: 'jaso-insight',
      ),
      'jaso-insight',
    );
    expect(
      resolveLocalGenerationModel(
        requested: 'jaso-coach',
        saved: 'qwen3.8:27b',
        serverSuggested: 'qwen2.5:7b-instruct',
      ),
      'jaso-balance',
    );
  });
}
