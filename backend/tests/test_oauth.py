"""소셜 로그인 주소와 설정 검사."""

import pytest

from app.config import Settings
from app.services import oauth_service


def test_google_authorize_url_keeps_state_and_redirect() -> None:
    url = oauth_service.authorize_url(
        provider="google",
        redirect_uri="http://127.0.0.1:43821/callback",
        state="state-1",
        client_id="google-client",
    )

    assert url.startswith("https://accounts.google.com/o/oauth2/v2/auth?")
    assert "state=state-1" in url
    assert "client_id=google-client" in url
    assert "redirect_uri=http%3A%2F%2F127.0.0.1%3A43821%2Fcallback" in url


def test_start_rejects_a_different_redirect(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(
        oauth_service,
        "get_settings",
        lambda: Settings(
            google_client_id="id",
            google_client_secret="secret",
            oauth_redirect_uri="http://127.0.0.1:43821/callback",
        ),
    )

    with pytest.raises(ValueError, match="리다이렉트"):
        oauth_service.start_login(
            provider="google",
            redirect_uri="https://evil.example/callback",
        )


def test_start_requires_provider_credentials(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(
        oauth_service,
        "get_settings",
        lambda: Settings(
            kakao_client_id="",
            kakao_client_secret="",
            oauth_redirect_uri="http://127.0.0.1:43821/callback",
        ),
    )

    with pytest.raises(ValueError, match="설정되지 않았습니다"):
        oauth_service.start_login(
            provider="kakao",
            redirect_uri="http://127.0.0.1:43821/callback",
        )
