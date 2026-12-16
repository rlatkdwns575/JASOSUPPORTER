import 'package:jasosupporter/features/auth/login_screen.dart';
import 'package:jasosupporter/features/auth/register_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('LoginScreen shows login form without register fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('로그인'), findsWidgets);
    expect(find.widgetWithText(FilledButton, '로그인'), findsOneWidget);
    expect(find.text('비밀번호 확인'), findsNothing);
    expect(find.text('계정이 없나요? 회원가입'), findsOneWidget);
  });

  testWidgets('RegisterScreen shows confirm password field', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: RegisterScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('회원가입'), findsWidgets);
    expect(find.text('비밀번호 확인'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '가입하고 시작하기'), findsOneWidget);
    expect(find.text('이미 계정이 있나요? 로그인'), findsOneWidget);
  });
}
