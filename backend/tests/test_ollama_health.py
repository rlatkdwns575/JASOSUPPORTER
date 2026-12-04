"""Ollama reachability probe — Stop된 RunPod proxy(404)는 연결 불가로 본다."""

from __future__ import annotations

from unittest.mock import MagicMock, patch

from app.services.ollama_health import probe_ollama_reachable


def test_probe_treats_404_as_unreachable() -> None:
    response = MagicMock()
    response.status_code = 404
    with patch("app.services.ollama_health.httpx.Client") as client_cls:
        client = client_cls.return_value.__enter__.return_value
        client.get.return_value = response
        assert probe_ollama_reachable() is False


def test_probe_treats_200_as_reachable() -> None:
    response = MagicMock()
    response.status_code = 200
    with patch("app.services.ollama_health.httpx.Client") as client_cls:
        client = client_cls.return_value.__enter__.return_value
        client.get.return_value = response
        assert probe_ollama_reachable() is True
