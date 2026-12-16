import 'dart:async';
import 'dart:convert';

import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/core/config/local_ollama_preferences.dart';
import 'package:jasosupporter/data/services/ai_service.dart';
import 'package:jasosupporter/data/services/api_client.dart';
import 'package:jasosupporter/data/services/local_ollama_runtime.dart';
import 'package:http/http.dart' as http;

/// Ollama `/api/generate` NDJSON 한 줄에서 텍스트 조각을 꺼낸다.
String? ollamaResponseChunk(String line) {
  final String trimmed = line.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final Object? decoded = jsonDecode(trimmed);
  if (decoded is! Map) {
    return null;
  }
  final Object? chunk = decoded['response'];
  if (chunk is String && chunk.isNotEmpty) {
    return chunk;
  }
  return null;
}

/// 서버에서 프롬프트를 받은 뒤 이 PC의 Ollama로 스트리밍한다.
class LocalOllamaAiService implements AiService {
  LocalOllamaAiService({
    required ApiClient apiClient,
    http.Client? httpClient,
    Future<String> Function()? readModel,
  }) : _api = apiClient,
       _http = httpClient ?? http.Client(),
       _readModel = readModel ?? LocalOllamaPreferences.readModel;

  final ApiClient _api;
  final http.Client _http;
  final Future<String> Function() _readModel;

  @override
  Stream<String> streamChat({
    required String mode,
    required List<AiChatMessage> messages,
    String attachmentText = '',
    String targetJob = '',
    List<String> selectedExperienceIds = const <String>[],
    List<AiBinaryPart> attachments = const <AiBinaryPart>[],
    String model = '',
    String coachStyle = '',
  }) async* {
    if (attachments.isNotEmpty) {
      yield '[로컬 AI] Ollama 모델은 텍스트만 지원합니다. '
          '첨부 대신 경험 카드·텍스트로 요청해 주세요.';
      return;
    }

    final Object? raw;
    try {
      raw = await _api.postJson(
        '/chat/prompt',
        chatRequestBody(
          mode: mode,
          messages: messages,
          attachmentText: attachmentText,
          targetJob: targetJob,
          selectedExperienceIds: selectedExperienceIds,
          attachments: attachments,
          model: model,
          coachStyle: coachStyle,
        ),
        timeout: const Duration(seconds: 70),
      );
    } on ApiException catch (error) {
      if (error.statusCode == 404) {
        throw const LocalOllamaUnavailable(
          '이 서버는 아직 로컬 Ollama용 프롬프트를 주지 않습니다. '
          'API를 최신으로 올린 뒤 다시 시도해 주세요.',
        );
      }
      rethrow;
    }
    if (raw is! Map) {
      throw StateError('프롬프트 응답 형식이 올바르지 않습니다.');
    }
    final String prompt = '${raw['prompt'] ?? ''}'.trim();
    if (prompt.isEmpty) {
      throw StateError('프롬프트를 받지 못했습니다.');
    }
    final String resolvedModel = resolveLocalGenerationModel(
      requested: model,
      saved: await _readModel(),
      serverSuggested: '${raw['model'] ?? ''}',
      coachStyle: coachStyle,
    );
    await _requireInstalled(resolvedModel);

    final http.Request request =
        http.Request(
            'POST',
            Uri.parse('${LocalOllamaConfig.baseUrl}/api/generate'),
          )
          ..headers['Content-Type'] = 'application/json'
          ..body = jsonEncode(<String, Object>{
            'model': resolvedModel,
            'prompt': prompt,
            'system': LocalOllamaConfig.koreanOnlySystem,
            'stream': true,
            if (resolvedModel.startsWith('qwen3')) 'think': false,
          });

    final http.StreamedResponse response;
    try {
      response = await _http.send(request).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const LocalOllamaUnavailable();
    } on LocalOllamaUnavailable {
      rethrow;
    } catch (_) {
      throw const LocalOllamaUnavailable();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final String body = await response.stream.bytesToString();
      if (body.contains('not found')) {
        throw LocalOllamaUnavailable(_missingWeightMessage(resolvedModel));
      }
      throw LocalOllamaUnavailable();
    }

    final Stream<String> lines = response.stream.transform(utf8.decoder).transform(const LineSplitter());
    await for (final String line in lines) {
      final String? chunk = ollamaResponseChunk(line);
      if (chunk != null) {
        yield chunk;
      }
    }
  }

  /// 고른 가중치가 이 PC에 없으면 다른 모델로 넘기지 않는다.
  Future<void> _requireInstalled(String modelId) async {
    final http.Response tags;
    try {
      tags = await _http
          .get(Uri.parse('${LocalOllamaConfig.baseUrl}/api/tags'))
          .timeout(const Duration(seconds: 2));
    } on TimeoutException {
      throw const LocalOllamaUnavailable();
    } catch (_) {
      throw const LocalOllamaUnavailable();
    }
    if (tags.statusCode < 200 || tags.statusCode >= 300) {
      throw const LocalOllamaUnavailable();
    }
    final List<String> installed = ollamaInstalledModelNames(jsonDecode(tags.body));
    if (!ollamaModelInstalled(installed, modelId)) {
      throw LocalOllamaUnavailable(_missingWeightMessage(modelId));
    }
  }
}

String _missingWeightMessage(String modelId) {
  return '이 PC에 학습 가중치 $modelId 가 없습니다. 다른 모델로 대신 생성하지 않습니다.';
}

/// 웹에서는 생성하지 않고 Windows 앱을 안내한다.
class WindowsOnlyAiService implements AiService {
  const WindowsOnlyAiService();

  @override
  Stream<String> streamChat({
    required String mode,
    required List<AiChatMessage> messages,
    String attachmentText = '',
    String targetJob = '',
    List<String> selectedExperienceIds = const <String>[],
    List<AiBinaryPart> attachments = const <AiBinaryPart>[],
    String model = '',
    String coachStyle = '',
  }) async* {
    throw const CoachingRequiresWindowsApp();
  }
}
