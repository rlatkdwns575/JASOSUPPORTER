import 'dart:async';
import 'dart:convert';

import 'package:jasosupporter/core/config/local_ollama.dart';
import 'package:jasosupporter/core/config/local_ollama_preferences.dart';
import 'package:jasosupporter/data/services/ai_service.dart';
import 'package:jasosupporter/data/services/api_client.dart';
import 'package:jasosupporter/data/services/local_ollama_runtime.dart';
import 'package:http/http.dart' as http;

/// Ollama `/api/chat` NDJSON 한 줄에서 텍스트 조각을 꺼낸다.
String? ollamaChatChunk(String line) {
  final String trimmed = line.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  final Object? decoded = jsonDecode(trimmed);
  if (decoded is! Map) {
    return null;
  }
  final Object? message = decoded['message'];
  if (message is! Map) {
    return null;
  }
  final Object? chunk = message['content'];
  if (chunk is String && chunk.isNotEmpty) {
    return chunk;
  }
  return null;
}

/// `/chat/prompt`의 messages 배열. 비어 있거나 형식이 아니면 null.
List<Map<String, String>>? ollamaChatMessages(Object? raw) {
  if (raw is! List || raw.isEmpty) {
    return null;
  }
  final List<Map<String, String>> messages = <Map<String, String>>[];
  for (final Object? item in raw) {
    if (item is! Map) {
      return null;
    }
    final String role = '${item['role'] ?? ''}'.trim();
    final String content = '${item['content'] ?? ''}'.trim();
    if (role.isEmpty || content.isEmpty) {
      return null;
    }
    messages.add(<String, String>{'role': role, 'content': content});
  }
  return messages;
}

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
    final List<Map<String, String>>? coachMessages = ollamaChatMessages(raw['messages']);
    if (prompt.isEmpty && coachMessages == null) {
      throw StateError('프롬프트를 받지 못했습니다.');
    }
    final String resolvedModel = resolveLocalGenerationModel(
      requested: model,
      saved: await _readModel(),
      serverSuggested: '${raw['model'] ?? ''}',
      coachStyle: coachStyle,
    );
    await _requireInstalled(resolvedModel);

    final bool useChat = coachMessages != null;
    List<Map<String, String>> turns = coachMessages ?? <Map<String, String>>[];
    final StringBuffer visible = StringBuffer();
    final List<String> toolResults = <String>[];
    var toolRounds = 0;
    while (true) {
      final StringBuffer spoken = StringBuffer();
      String? toolName;
      await for (final String chunk in _streamOnce(
        model: resolvedModel,
        useChat: useChat,
        messages: turns,
        prompt: prompt,
      )) {
        if (chunk.startsWith(_toolSignal)) {
          toolName = chunk.substring(_toolSignal.length);
          spoken.write(_markerForTool(toolName));
          break;
        }
        spoken.write(chunk);
        visible.write(chunk);
      }
      if (toolName == null || !useChat) {
        if (visible.isNotEmpty) {
          yield await _groundAnswer(
            answer: visible.toString(),
            mode: mode,
            messages: messages,
            selectedExperienceIds: selectedExperienceIds,
            toolResults: toolResults,
            coachStyle: coachStyle,
            attachmentText: attachmentText,
          );
        }
        return;
      }
      if (toolRounds >= 2) {
        if (visible.isNotEmpty) {
          yield await _groundAnswer(
            answer: visible.toString(),
            mode: mode,
            messages: messages,
            selectedExperienceIds: selectedExperienceIds,
            toolResults: toolResults,
            coachStyle: coachStyle,
            attachmentText: attachmentText,
          );
        }
        return;
      }
      toolRounds += 1;
      final String facts = await _runTool(
        tool: toolName,
        mode: mode,
        messages: messages,
        targetJob: targetJob,
        selectedExperienceIds: selectedExperienceIds,
      );
      toolResults.add(facts);
      turns = <Map<String, String>>[
        ...turns,
        <String, String>{'role': 'assistant', 'content': spoken.toString()},
        <String, String>{
          'role': 'user',
          'content':
              '[도구 결과 $toolName]\n$facts\n'
              '이 사실만 사용해 답변을 이어서 작성한다. 도구 표시는 다시 쓰지 않는다.',
        },
      ];
    }
  }

  Future<String> _groundAnswer({
    required String answer,
    required String mode,
    required List<AiChatMessage> messages,
    required List<String> selectedExperienceIds,
    required List<String> toolResults,
    required String coachStyle,
    required String attachmentText,
  }) async {
    try {
      final Object? raw = await _api.postJson(
        '/chat/ground',
        <String, Object>{
          'answer': answer,
          'mode': mode,
          'selectedExperienceIds': selectedExperienceIds,
          'toolResults': toolResults,
          'coachStyle': coachStyle,
          'attachmentText': attachmentText,
          'messages': <Map<String, String>>[
            for (final AiChatMessage message in messages)
              <String, String>{'role': message.role, 'text': message.text},
          ],
        },
        timeout: const Duration(seconds: 20),
      );
      if (raw is Map) {
        final String grounded = '${raw['answer'] ?? ''}'.trim();
        if (grounded.isNotEmpty) {
          return grounded;
        }
      }
    } on ApiException {
      // 서버 근거 확인이 없으면 도구로 읽은 사실만으로 숫자를 정리한다.
    }
    final String allowed = await _allowedFacts(
      mode: mode,
      messages: messages,
      selectedExperienceIds: selectedExperienceIds,
      toolResults: toolResults,
      attachmentText: attachmentText,
    );
    return sanitizeGroundedNumbers(answer, allowed);
  }

  Future<String> _allowedFacts({
    required String mode,
    required List<AiChatMessage> messages,
    required List<String> selectedExperienceIds,
    required List<String> toolResults,
    required String attachmentText,
  }) async {
    final StringBuffer allowed = StringBuffer();
    for (final String result in toolResults) {
      allowed.writeln(result);
    }
    allowed.writeln(
      await _runTool(
        tool: 'lookup_experience',
        mode: mode,
        messages: messages,
        targetJob: '',
        selectedExperienceIds: selectedExperienceIds,
      ),
    );
    if (mode == 'jobApplication') {
      allowed.writeln(
        await _runTool(
          tool: 'lookup_application',
          mode: mode,
          messages: messages,
          targetJob: '',
          selectedExperienceIds: selectedExperienceIds,
        ),
      );
      if (_looksLikePastedPosting(attachmentText)) {
        allowed.writeln(attachmentText);
      }
    }
    return allowed.toString();
  }

  Stream<String> _streamOnce({
    required String model,
    required bool useChat,
    required List<Map<String, String>> messages,
    required String prompt,
  }) async* {
    final http.Request request =
        http.Request(
            'POST',
            Uri.parse(
              '${LocalOllamaConfig.baseUrl}${useChat ? '/api/chat' : '/api/generate'}',
            ),
          )
          ..headers['Content-Type'] = 'application/json'
          ..body = jsonEncode(<String, Object>{
            'model': model,
            'stream': true,
            if (model.startsWith('qwen3')) 'think': false,
            if (useChat) 'messages': messages,
            if (!useChat) 'prompt': prompt,
            if (!useChat) 'system': LocalOllamaConfig.koreanOnlySystem,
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
        throw LocalOllamaUnavailable(_missingModelMessage(model));
      }
      throw LocalOllamaUnavailable();
    }

    final Stream<String> lines = response.stream.transform(utf8.decoder).transform(const LineSplitter());
    var pending = '';
    await for (final String line in lines) {
      final String? chunk = useChat ? ollamaChatChunk(line) : ollamaResponseChunk(line);
      if (chunk == null) {
        continue;
      }
      pending += chunk;
      final ({int index, String marker})? hit = _firstMarker(pending);
      if (hit != null) {
        final String before = pending.substring(0, hit.index);
        if (before.isNotEmpty) {
          yield before;
        }
        yield '$_toolSignal${_toolNameForMarker(hit.marker)}';
        return;
      }
      final int keep = _markerHoldLength(pending);
      final String emit = pending.substring(0, pending.length - keep);
      if (emit.isNotEmpty) {
        yield emit;
      }
      pending = pending.substring(pending.length - keep);
    }
    if (pending.isNotEmpty) {
      yield pending;
    }
  }

  Future<String> _runTool({
    required String tool,
    required String mode,
    required List<AiChatMessage> messages,
    required String targetJob,
    required List<String> selectedExperienceIds,
  }) async {
    final Object? raw = await _api.postJson(
      '/chat/tool',
      <String, Object>{
        'tool': tool,
        'mode': mode,
        'targetJob': targetJob,
        'selectedExperienceIds': selectedExperienceIds,
        'messages': <Map<String, String>>[
          for (final AiChatMessage message in messages)
            <String, String>{'role': message.role, 'text': message.text},
        ],
      },
      timeout: const Duration(seconds: 20),
    );
    if (raw is! Map) {
      return tool == 'lookup_application'
          ? '지원 기록을 읽지 못했습니다. 없는 사실은 질문한다.'
          : '경험 카드를 읽지 못했습니다. 없는 사실은 질문한다.';
    }
    final String result = '${raw['result'] ?? ''}'.trim();
    if (result.isEmpty) {
      return tool == 'lookup_application'
          ? '저장된 지원 기록이 없습니다. 없는 사실은 질문한다.'
          : '선택한 경험 카드가 없습니다. 없는 사실은 질문한다.';
    }
    return result;
  }

  /// 기본 모델이 이 PC에 없으면 다른 모델로 넘기지 않는다.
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
      throw LocalOllamaUnavailable(_missingModelMessage(modelId));
    }
  }
}

const String _toolSignal = '\u0001';

({int index, String marker})? _firstMarker(String text) {
  int best = -1;
  String marker = '';
  for (final String candidate in LocalOllamaConfig.toolMarkers) {
    final int at = text.indexOf(candidate);
    if (at >= 0 && (best < 0 || at < best)) {
      best = at;
      marker = candidate;
    }
  }
  if (best < 0) {
    return null;
  }
  return (index: best, marker: marker);
}

int _markerHoldLength(String text) {
  var keep = 0;
  for (final String marker in LocalOllamaConfig.toolMarkers) {
    final int length = _markerPrefixLength(text, marker);
    if (length > keep) {
      keep = length;
    }
  }
  return keep;
}

int _markerPrefixLength(String text, String marker) {
  final int max = text.length < marker.length - 1 ? text.length : marker.length - 1;
  for (var length = max; length > 0; length--) {
    if (marker.startsWith(text.substring(text.length - length))) {
      return length;
    }
  }
  return 0;
}

String _toolNameForMarker(String marker) {
  if (marker == LocalOllamaConfig.applicationToolMarker) {
    return 'lookup_application';
  }
  return 'lookup_experience';
}

String _markerForTool(String tool) {
  if (tool == 'lookup_application') {
    return LocalOllamaConfig.applicationToolMarker;
  }
  return LocalOllamaConfig.toolMarker;
}

final RegExp _numberToken = RegExp(r'\d+(?:[.,]\d+)?%?');

String _normalizeNumber(String value) {
  return value.replaceAll(',', '').replaceAll('%', '');
}

Set<String> _numbersIn(String text) {
  return <String>{
    for (final Match match in _numberToken.allMatches(text)) _normalizeNumber(match.group(0)!),
  };
}

const List<String> _postingMarkers = <String>[
  '자격요건',
  '자격 요건',
  '담당업무',
  '담당 업무',
  '주요업무',
  '주요 업무',
  '우대사항',
  '우대 사항',
  '지원자격',
  '지원 자격',
  '모집부문',
  '모집 부문',
  '모집요강',
  '채용공고',
  '전형절차',
  '전형 절차',
  '근무지',
  '접수기간',
  '접수 기간',
  '마감일',
  '지원 마감',
  'Job Description',
  'Qualifications',
  'Responsibilities',
];

bool _looksLikePastedPosting(String text) {
  String raw = text.trim();
  const String extraMarker = '[추가 요청]';
  if (raw.contains(extraMarker)) {
    raw = raw.split(extraMarker).last.trim();
  }
  if (raw.length < 40) {
    return false;
  }
  if (!_postingMarkers.any(raw.contains)) {
    return false;
  }
  final List<String> lines = raw
      .split('\n')
      .map((String line) => line.trim())
      .where((String line) => line.isNotEmpty)
      .toList();
  const List<String> requestMarkers = <String>[
    '정리해 주세요',
    '정리해줘',
    '골라 주세요',
    '골라줘',
    '질문해 주세요',
    '질문해줘',
    '만들어 주세요',
    '만들어줘',
  ];
  if (requestMarkers.any(raw.contains) && lines.length <= 2) {
    return false;
  }
  return true;
}

/// 카드와 지원 기록에 없는 숫자는 사용자 사실로 두지 않는다.
String sanitizeGroundedNumbers(String answer, String source) {
  final Set<String> allowed = _numbersIn(source);
  return answer.replaceAllMapped(_numberToken, (Match match) {
    final String raw = match.group(0)!;
    if (allowed.contains(_normalizeNumber(raw))) {
      return raw;
    }
    return '(미입력)';
  });
}

String _missingModelMessage(String modelId) {
  return '이 PC에 기본 모델 $modelId 가 없습니다. 설정에서 받아 주세요. 다른 모델로 대신 생성하지 않습니다.';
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
