"""Ollama(RunPod 포함) 연결 가능 여부. /health 용 짧은 프로브."""

from __future__ import annotations

import httpx

from ..config import get_settings

_PROBE_TIMEOUT_SEC = 2.0


def probe_ollama_reachable() -> bool:
    settings = get_settings()
    url = f"{settings.ollama_base_url.rstrip('/')}/api/tags"
    try:
        with httpx.Client(timeout=_PROBE_TIMEOUT_SEC) as client:
            response = client.get(url)
            # Stop된 RunPod proxy는 종종 404를 돌려준다. 2xx만 연결 가능으로 본다.
            return 200 <= response.status_code < 300
    except Exception:  # noqa: BLE001
        return False
