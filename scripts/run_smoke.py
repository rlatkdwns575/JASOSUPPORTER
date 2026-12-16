#!/usr/bin/env python3
"""릴리즈 설정 정적 점검만 실행한다."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main() -> None:
    cmd = [sys.executable, str(ROOT / "scripts" / "check_release_config.py")]
    print("+", " ".join(cmd))
    subprocess.run(cmd, cwd=ROOT, check=True)
    print("SMOKE BUNDLE PASSED")


if __name__ == "__main__":
    main()
