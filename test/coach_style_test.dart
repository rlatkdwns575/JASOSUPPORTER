import 'package:jasosupporter/data/providers/coach_prefs_provider.dart';
import 'package:jasosupporter/data/services/ai_service.dart';
import 'package:jasosupporter/domain/models/coach_style.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unknown coach style falls back to balance', () {
    expect(CoachStyle.resolve(''), CoachStyle.balanceId);
    expect(CoachStyle.resolve('not-a-style'), CoachStyle.balanceId);
    expect(CoachStyle.resolve(CoachStyle.scanId), CoachStyle.scanId);
    expect(CoachStyle.byId(CoachStyle.balanceId).label, 'Jaso-Balance');
    expect(CoachStyle.byId(CoachStyle.evidenceId).description, '수치와 결과 중심');
  });

  test('selecting a style updates the next request body', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(selectedCoachStyleProvider), CoachStyle.balanceId);
    container.read(selectedCoachStyleProvider.notifier).select(CoachStyle.evidenceId);
    container.read(selectedCoachStyleProvider.notifier).select('not-a-style');

    final String selected = container.read(selectedCoachStyleProvider);
    expect(selected, CoachStyle.evidenceId);

    final Map<String, Object?> body = chatRequestBody(
      mode: 'masterResume',
      messages: const <AiChatMessage>[
        AiChatMessage(role: 'user', text: '초안'),
      ],
      attachmentText: '',
      targetJob: '백엔드',
      selectedExperienceIds: const <String>[],
      attachments: const <AiBinaryPart>[],
      model: 'qwen2.5:7b-instruct',
      coachStyle: selected,
    );

    expect(body['coachStyle'], CoachStyle.evidenceId);
    expect(body['model'], 'qwen2.5:7b-instruct');
  });
}
