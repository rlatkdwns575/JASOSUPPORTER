import 'package:jasosupporter/app/shell_action_result.dart';
import 'package:jasosupporter/core/utils/api_error_message.dart';
import 'package:jasosupporter/data/services/api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ShellActionResult marks error results', () {
    const ShellActionResult result = ShellActionResult(
      snack: '지원 기록 저장 실패: 요청에 실패했습니다.',
      isError: true,
    );
    expect(result.isError, isTrue);
    expect(result.hasSnack, isTrue);
  });

  test('actionErrorMessage formats save failures', () {
    expect(
      actionErrorMessage('지원 기록 저장 실패', ApiException(503, '{"detail":"busy"}')),
      contains('지원 기록 저장 실패'),
    );
  });
}
