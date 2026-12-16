import 'package:jasosupporter/features/auth/social_login_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('소셜 로고가 예외 없이 그려진다', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SocialLoginButtons(enabled: true, onProvider: (_) {}),
          ),
        ),
      ),
    );

    expect(find.byTooltip('Google'), findsOneWidget);
    expect(find.byTooltip('Kakao'), findsOneWidget);
    expect(find.byTooltip('Naver'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
