#!/usr/bin/env python3
"""릴리즈 dart-define / CORS 설정 정적 점검.

CI와 로컬에서 주기적으로 실행한다.
실제 Railway Variables 값은 읽지 않고, 레포에 커밋된 템플릿·런치 구성을 검증한다.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PRODUCTION_URL = "https://jasosupporter-api-production.up.railway.app"


def _fail(message: str) -> None:
    print(f"FAIL: {message}")
    raise SystemExit(1)


def _ok(message: str) -> None:
    print(f"OK: {message}")


def _warn(message: str) -> None:
    print(f"WARN: {message}")


def check_app_config_constant() -> None:
    path = ROOT / "lib" / "core" / "config" / "app_config.dart"
    text = path.read_text(encoding="utf-8")
    if PRODUCTION_URL not in text:
        _fail(f"{path} missing productionApiBaseUrl={PRODUCTION_URL}")
    _ok("AppConfig.productionApiBaseUrl matches expected Railway URL")


def check_launch_json() -> None:
    path = ROOT / ".vscode" / "launch.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    configs = data.get("configurations") or []
    by_name = {item.get("name"): item for item in configs}

    required = {
        "JasoSupporter (Railway)": PRODUCTION_URL,
        "JasoSupporter (Railway release)": PRODUCTION_URL,
        "JasoSupporter (localhost)": "http://localhost:8000",
    }
    for name, expected in required.items():
        cfg = by_name.get(name)
        if cfg is None:
            _fail(f"launch.json missing configuration: {name}")
        args = cfg.get("args") or []
        joined = " ".join(args)
        if f"API_BASE_URL={expected}" not in joined:
            _fail(f"{name} must include --dart-define=API_BASE_URL={expected}")
        if name.endswith("release") and cfg.get("flutterMode") != "release":
            _fail(f"{name} must set flutterMode=release")
    _ok("launch.json dart-define configs are aligned")


def check_assets_env_example() -> None:
    path = ROOT / "assets" / ".env.example"
    text = path.read_text(encoding="utf-8")
    if "dart-define" not in text or "API_BASE_URL" not in text:
        _fail(f"{path} must document dart-define and API_BASE_URL")
    if PRODUCTION_URL not in text:
        _fail(f"{path} must mention production API URL")
    _ok("assets/.env.example documents dart-define priority")


def check_cors_templates() -> None:
    railway = ROOT / "backend" / "deploy" / "railway.variables.example"
    env_example = ROOT / "backend" / ".env.example"
    railway_text = railway.read_text(encoding="utf-8")
    env_text = env_example.read_text(encoding="utf-8")

    if "AUTH_REQUIRED=true" not in railway_text:
        _fail("railway.variables.example must set AUTH_REQUIRED=true")
    if "CORS_ORIGINS" not in railway_text:
        _fail("railway.variables.example must mention CORS_ORIGINS")
    if re.search(r"(?m)^CORS_ORIGINS=\*$", railway_text):
        _warn(
            "railway.variables.example still uses CORS_ORIGINS=* "
            "(desktop OK; Flutter Web must allowlist origins)"
        )
    else:
        _ok("railway.variables.example CORS is not wildcard")

    if "CORS_ORIGINS" not in env_text:
        _fail("backend/.env.example must define CORS_ORIGINS")
    if "origin" not in env_text.lower() and "프로덕션" not in env_text:
        _fail("backend/.env.example should guide production CORS origins")
    _ok("CORS template guidance present")


def check_deploy_docs() -> None:
    deploy = (ROOT / "backend" / "DEPLOY.md").read_text(encoding="utf-8")
    checklist = ROOT / "docs" / "RELEASE_CHECKLIST.md"
    smoke = ROOT / "docs" / "SMOKE_CHECKLIST.md"
    if "dart-define" not in deploy:
        _fail("DEPLOY.md must mention dart-define")
    if "CORS_ORIGINS" not in deploy:
        _fail("DEPLOY.md must mention CORS_ORIGINS")
    if not checklist.exists():
        _fail("docs/RELEASE_CHECKLIST.md missing")
    text = checklist.read_text(encoding="utf-8")
    for needle in ("dart-define", "CORS", "API_BASE_URL", PRODUCTION_URL):
        if needle not in text:
            _fail(f"RELEASE_CHECKLIST.md missing '{needle}'")
    if not smoke.exists():
        _fail("docs/SMOKE_CHECKLIST.md missing")
    smoke_text = smoke.read_text(encoding="utf-8")
    for needle in ("로그인", "경험", "채팅", "jaso-balance", "run_smoke.py"):
        if needle not in smoke_text:
            _fail(f"SMOKE_CHECKLIST.md missing '{needle}'")
    _ok("DEPLOY + RELEASE_CHECKLIST + SMOKE_CHECKLIST present")


def main() -> None:
    check_app_config_constant()
    check_launch_json()
    check_assets_env_example()
    check_cors_templates()
    check_deploy_docs()
    print("release config check passed")


if __name__ == "__main__":
    main()
