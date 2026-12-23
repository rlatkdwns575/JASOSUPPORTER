import 'package:jasosupporter/domain/models/gemini_model_option.dart';

/// jaso-coach의 출력 형식. 같은 사실 카드 위에서 강조만 바꾼다. Ollama 태그가 아니다.
class CoachStyle {
  const CoachStyle({
    required this.id,
    required this.label,
    required this.description,
  });

  final String id;
  final String label;
  final String description;

  static const String balanceId = 'jaso-balance';
  static const String evidenceId = 'jaso-evidence';
  static const String insightId = 'jaso-insight';
  static const String scanId = 'jaso-scan';

  static const List<CoachStyle> catalog = <CoachStyle>[
    CoachStyle(
      id: balanceId,
      label: 'Jaso-Balance',
      description: '사실과 의미 중심',
    ),
    CoachStyle(
      id: evidenceId,
      label: 'Jaso-Evidence',
      description: '수치와 결과 중심',
    ),
    CoachStyle(
      id: insightId,
      label: 'Jaso-Insight',
      description: '판단과 배운 점 중심',
    ),
    CoachStyle(
      id: scanId,
      label: 'Jaso-Scan',
      description: '두괄식 목록 중심',
    ),
  ];

  static bool isKnown(String id) {
    final String trimmed = id.trim();
    return catalog.any((CoachStyle style) => style.id == trimmed);
  }

  /// 비어 있거나 목록에 없으면 균형.
  static String resolve(String id) {
    final String trimmed = id.trim();
    if (isKnown(trimmed)) {
      return trimmed;
    }
    return balanceId;
  }

  static CoachStyle byId(String id) {
    final String resolved = resolve(id);
    return catalog.firstWhere((CoachStyle style) => style.id == resolved);
  }

  GeminiModelOption toOption() {
    return GeminiModelOption(id: id, label: label, subtitle: description);
  }

  static List<GeminiModelOption> get options => <GeminiModelOption>[
    for (final CoachStyle style in catalog) style.toOption(),
  ];
}
