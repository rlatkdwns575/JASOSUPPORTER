import 'package:jasosupporter/core/widgets/app_components.dart';
import 'package:jasosupporter/data/providers/backend_health_provider.dart';
import 'package:jasosupporter/domain/models/backend_health.dart';
import 'package:jasosupporter/features/home/home_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('narrow home tip card matches the continue card width', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(720, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendHealthProvider.overrideWith(
            (Ref ref) async => const BackendHealth(
              status: 'ok',
              geminiEnabled: false,
              authRequired: false,
            ),
          ),
        ],
        child: MaterialApp(
          home: HomeDashboard(
            experiences: const [],
            applicationRecords: const [],
            savedEssayVersionCount: 0,
            interviewAnswerCount: 0,
            onNavigate: (_) {},
            onAddExperience: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder tipCard = find
        .ancestor(of: find.text('안내'), matching: find.byType(AppCard))
        .first;
    final Finder continueCard = find
        .ancestor(of: find.text('이어서 작업'), matching: find.byType(AppCard))
        .first;

    expect(tester.getSize(tipCard).width, tester.getSize(continueCard).width);
    expect(tester.getTopLeft(tipCard).dx, tester.getTopLeft(continueCard).dx);

    final Size button = tester.getSize(find.text('경험 허브 열기'));
    expect(button.width, lessThan(tester.getSize(tipCard).width));
  });
}
