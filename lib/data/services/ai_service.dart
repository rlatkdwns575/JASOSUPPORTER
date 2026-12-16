import 'dart:convert';
import 'dart:typed_data';

import 'package:jasosupporter/data/services/api_client.dart';

/// AI로 전달할 바이너리 첨부(이미지·PDF).
class AiBinaryPart {
  const AiBinaryPart({
    required this.name,
    required this.bytes,
    this.mimeType = 'application/octet-stream',
  });

  final String name;
  final Uint8List bytes;
  final String mimeType;
}

/// 대화 맥락 한 줄. role은 "user" 또는 "assistant".
class AiChatMessage {
  const AiChatMessage({
    required this.role,
    required this.text,
  });

  final String role;
  final String text;

  Map<String, Object?> toJson() => {'role': role, 'text': text};
}

/// `/chat`과 `/chat/prompt`가 같은 JSON 본문을 쓴다.
Map<String, Object?> chatRequestBody({
  required String mode,
  required List<AiChatMessage> messages,
  required String attachmentText,
  required String targetJob,
  required List<String> selectedExperienceIds,
  required List<AiBinaryPart> attachments,
  required String model,
  String coachStyle = '',
}) {
  return <String, Object?>{
    'mode': mode,
    'messages': messages.map((AiChatMessage m) => m.toJson()).toList(),
    'attachmentText': attachmentText,
    'targetJob': targetJob,
    'selectedExperienceIds': selectedExperienceIds,
    'model': model,
    'coachStyle': coachStyle,
    'attachments': attachments
        .map(
          (AiBinaryPart a) => <String, String>{
            'name': a.name,
            'mimeType': a.mimeType,
            'dataBase64': base64Encode(a.bytes),
          },
        )
        .toList(),
  };
}

/// AI 응답 스트림 계약. 프롬프트 조합은 서버가 담당한다.
abstract class AiService {
  Stream<String> streamChat({
    required String mode,
    required List<AiChatMessage> messages,
    String attachmentText,
    String targetJob,
    List<String> selectedExperienceIds,
    List<AiBinaryPart> attachments,
    String model,
    String coachStyle,
  });
}

/// FastAPI 백엔드의 `/chat` SSE 엔드포인트를 사용하는 구현.
class HttpAiService implements AiService {
  HttpAiService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  final ApiClient _api;

  @override
  Stream<String> streamChat({
    required String mode,
    required List<AiChatMessage> messages,
    String attachmentText = '',
    String targetJob = '',
    List<String> selectedExperienceIds = const [],
    List<AiBinaryPart> attachments = const [],
    String model = '',
    String coachStyle = '',
  }) {
    return _api.streamSse(
      '/chat',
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
    );
  }
}
