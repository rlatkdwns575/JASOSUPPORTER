/// 셸 액션 결과. UI는 snack/navigate만 처리하면 된다.
class ShellActionResult {
  const ShellActionResult({
    this.snack,
    this.navigateTo,
    this.cancelled = false,
    this.isError = false,
  });

  const ShellActionResult.cancelled()
      : snack = null,
        navigateTo = null,
        cancelled = true,
        isError = false;

  final String? snack;
  final String? navigateTo;
  final bool cancelled;
  final bool isError;

  bool get hasSnack => snack != null && snack!.trim().isNotEmpty;
}
