#!/usr/bin/env python3
"""E2E 스모크 자동 묶음 실행.

1) dart-define / CORS 정적 점검
2) backend E2E pytest (로그인·경험·챗·헬스)
3) Flutter Pod-stop UX 계약 테스트 (flutter 사용 가능 시)
"""

from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def _run(cmd: list[str], *, cwd: Path | None = None) -> None:
    print("+", " ".join(cmd))
    subprocess.run(cmd, cwd=cwd or ROOT, check=True)


def main() -> None:
    _run([sys.executable, str(ROOT / "scripts" / "check_release_config.py")])

    backend = ROOT / "backend"
    _run(
        [
            sys.executable,
            "-m",
            "pytest",
            "-q",
            "tests/test_e2e_smoke.py",
        ],
        cwd=backend,
    )

    flutter = shutil.which("flutter")
    if flutter:
        _run(
            [
                flutter,
                "test",
                "test/e2e_smoke_checklist_test.dart",
            ]
        )
    else:
        print("SKIP: flutter not on PATH — run `flutter test test/e2e_smoke_checklist_test.dart`")

    print("SMOKE BUNDLE PASSED")


if __name__ == "__main__":
    main()
