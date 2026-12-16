import 'package:jasosupporter/domain/enums/experience_type.dart';
import 'package:jasosupporter/domain/models/date_range.dart';
import 'package:jasosupporter/domain/models/experience.dart';
import 'package:jasosupporter/features/master_resume/master_resume_workspace.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Experience _experience() {
  return Experience(
    id: 'exp-1',
    title: '동아리 운영',
    type: ExperienceType.project,
    period: DateRange(start: DateTime(2024, 1), end: DateTime(2024, 6)),
    organization: '동아리',
    role: '팀장',
    situation: '상황',
    task: '과제',
    action: '행동',
    result: '결과',
    learned: '배움',
    techStacks: const ['Flutter'],
    competencyTags: const ['리더십'],
    evidenceLinks: const [],
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

void main() {
  testWidgets('문항 원고에 글자 수가 표시되고 좁은 폭에서 넘치지 않는다', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(680, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: _Harness())),
      ),
    );
    await tester.pump();

    expect(find.textContaining('0자 · 600~700자'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextField).first, '지원');
    await tester.pump();

    expect(find.textContaining('2자 · 600~700자'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('전체 첨삭'));
    await tester.pumpAndSettle();
    expect(find.text('첨삭하기'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _Harness extends StatefulWidget {
  const _Harness();

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> with TickerProviderStateMixin {
  late final TabController _tabs;
  late final List<TextEditingController> _questions;
  late final TextEditingController _fullDraft;
  late final TextEditingController _targetJob;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 7, vsync: this);
    _questions = List<TextEditingController>.generate(6, (_) => TextEditingController());
    _fullDraft = TextEditingController();
    _targetJob = TextEditingController();
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final TextEditingController controller in _questions) {
      controller.dispose();
    }
    _fullDraft.dispose();
    _targetJob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MasterResumeWorkspace(
      tabController: _tabs,
      qControllers: _questions,
      fullDraftController: _fullDraft,
      targetJobController: _targetJob,
      availableExperiences: <Experience>[_experience()],
      savedVersionCounts: const <int, int>{0: 2},
      enabled: true,
      onAiForQuestion: (_, _) {},
      onAiExperienceMatch: (_) {},
      onAiFullReview: () {},
      onSaveEssayVersion: (_, _, _) async {},
      onLoadEssayVersion: (_) async => null,
      onDeleteEssayVersions: (_) async {},
    );
  }
}
