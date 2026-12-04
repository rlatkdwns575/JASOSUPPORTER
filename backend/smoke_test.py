"""로컬/수동용 스모크 엔트리.

pytest 경로: `backend/tests/test_e2e_smoke.py`
통합 실행: `python scripts/run_smoke.py`
"""

from __future__ import annotations

import os
import sys
import tempfile
from pathlib import Path

_BACKEND_ROOT = Path(__file__).resolve().parent
if str(_BACKEND_ROOT) not in sys.path:
    sys.path.insert(0, str(_BACKEND_ROOT))

_tmp_db = os.path.join(tempfile.gettempdir(), "jaso_smoke.db")
if os.path.exists(_tmp_db):
    os.remove(_tmp_db)
os.environ["DATABASE_URL"] = f"sqlite:///{_tmp_db}"

from fastapi.testclient import TestClient  # noqa: E402

from app.main import app  # noqa: E402


def _load_e2e_test():
    import importlib.util

    path = _BACKEND_ROOT / "tests" / "test_e2e_smoke.py"
    spec = importlib.util.spec_from_file_location("test_e2e_smoke", path)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.test_e2e_smoke_login_experience_chat_health


def main() -> None:
    run_e2e = _load_e2e_test()
    with TestClient(app) as client:
        run_e2e(client)
    print("\nSMOKE TEST PASSED")


if __name__ == "__main__":
    main()
