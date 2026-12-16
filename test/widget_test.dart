import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jasosupporter/app/app.dart';

void main() {
  testWidgets('JasoSupporter home dashboard renders at initial route', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const JasoApp());
      await tester.pump();

      expect(find.text('홈'), findsWidgets);
      expect(find.text('새 경험 추가'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Home dashboard lays out on wide screens without exceptions', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    try {
      tester.view.physicalSize = const Size(1440, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const JasoApp());
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('새 경험 추가'), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('Android sees the Windows-only notice', (WidgetTester tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    try {
      await tester.pumpWidget(const JasoApp());
      await tester.pump();

      expect(find.textContaining('Windows 전용'), findsOneWidget);
      expect(find.text('새 경험 추가'), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
