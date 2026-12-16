"""Google · Kakao · Naver 인가 코드 교환. 클라이언트 비밀은 서버 .env 만."""

from __future__ import annotations

import secrets
import time
from typing import Optional
from urllib.parse import urlencode

import httpx

from ..config import Settings, get_settings
from ..logging_config import get_logger

logger = get_logger(__name__)

PROVIDERS = ("google", "kakao", "naver")
_STATE_TTL_SEC = 600
_pending_states: dict[str, tuple[str, float]] = {}


def _credentials(settings: Settings, provider: str) -> tuple[str, str]:
    if provider == "google":
        return settings.google_client_id.strip(), settings.google_client_secret.strip()
    if provider == "kakao":
        return settings.kakao_client_id.strip(), settings.kakao_client_secret.strip()
    if provider == "naver":
        return settings.naver_client_id.strip(), settings.naver_client_secret.strip()
    raise ValueError("지원하지 않는 로그인입니다.")


def provider_ready(provider: str, settings: Optional[Settings] = None) -> bool:
    current = settings or get_settings()
    client_id, secret = _credentials(current, provider)
    return bool(client_id and secret)


def _prune_states() -> None:
    now = time.time()
    expired = [key for key, (_, created) in _pending_states.items() if now - created > _STATE_TTL_SEC]
    for key in expired:
        _pending_states.pop(key, None)


def authorize_url(*, provider: str, redirect_uri: str, state: str, client_id: str) -> str:
    if provider == "google":
        query = urlencode(
            {
                "client_id": client_id,
                "redirect_uri": redirect_uri,
                "response_type": "code",
                "scope": "openid email profile",
                "state": state,
                "prompt": "select_account",
            }
        )
        return f"https://accounts.google.com/o/oauth2/v2/auth?{query}"
    if provider == "kakao":
        query = urlencode(
            {
                "client_id": client_id,
                "redirect_uri": redirect_uri,
                "response_type": "code",
                "scope": "account_email",
                "state": state,
            }
        )
        return f"https://kauth.kakao.com/oauth/authorize?{query}"
    if provider == "naver":
        query = urlencode(
            {
                "client_id": client_id,
                "redirect_uri": redirect_uri,
                "response_type": "code",
                "state": state,
            }
        )
        return f"https://nid.naver.com/oauth2.0/authorize?{query}"
    raise ValueError("지원하지 않는 로그인입니다.")


def start_login(*, provider: str, redirect_uri: str) -> dict[str, str]:
    name = provider.strip().lower()
    if name not in PROVIDERS:
        raise ValueError("지원하지 않는 로그인입니다.")
    settings = get_settings()
    if redirect_uri.strip() != settings.oauth_redirect_uri.strip():
        raise ValueError("리다이렉트 주소가 서버 설정과 다릅니다.")
    client_id, secret = _credentials(settings, name)
    if not client_id or not secret:
        raise ValueError(f"{name} 로그인이 설정되지 않았습니다. 서버 환경 변수를 확인해 주세요.")
    _prune_states()
    state = secrets.token_urlsafe(24)
    _pending_states[state] = (name, time.time())
    return {
        "provider": name,
        "state": state,
        "url": authorize_url(
            provider=name,
            redirect_uri=redirect_uri.strip(),
            state=state,
            client_id=client_id,
        ),
    }


def _take_state(provider: str, state: str) -> None:
    _prune_states()
    saved = _pending_states.pop(state.strip(), None)
    if saved is None or saved[0] != provider:
        raise ValueError("로그인 요청이 만료되었습니다. 다시 시도해 주세요.")


def _exchange_token(*, provider: str, code: str, redirect_uri: str, state: str) -> str:
    settings = get_settings()
    client_id, secret = _credentials(settings, provider)
    form = {
        "grant_type": "authorization_code",
        "client_id": client_id,
        "client_secret": secret,
        "code": code,
        "redirect_uri": redirect_uri,
    }
    if provider == "google":
        url = "https://oauth2.googleapis.com/token"
    elif provider == "kakao":
        url = "https://kauth.kakao.com/oauth/token"
    else:
        form["state"] = state
        url = "https://nid.naver.com/oauth2.0/token"
    with httpx.Client(timeout=20) as client:
        response = client.post(url, data=form)
    if response.status_code >= 400:
        logger.info("oauth token exchange failed provider=%s status=%s", provider, response.status_code)
        raise ValueError("로그인 인증에 실패했습니다.")
    token = str(response.json().get("access_token") or "").strip()
    if not token:
        raise ValueError("로그인 인증에 실패했습니다.")
    return token


def _profile(*, provider: str, access_token: str) -> tuple[str, str]:
    headers = {"Authorization": f"Bearer {access_token}"}
    with httpx.Client(timeout=20) as client:
        if provider == "google":
            response = client.get("https://openidconnect.googleapis.com/v1/userinfo", headers=headers)
            payload = response.json() if response.status_code < 400 else {}
            return str(payload.get("sub") or ""), str(payload.get("email") or "")
        if provider == "kakao":
            response = client.get("https://kapi.kakao.com/v2/user/me", headers=headers)
            payload = response.json() if response.status_code < 400 else {}
            account = payload.get("kakao_account") if isinstance(payload.get("kakao_account"), dict) else {}
            return str(payload.get("id") or ""), str(account.get("email") or "")
        response = client.get("https://openapi.naver.com/v1/nid/me", headers=headers)
        payload = response.json() if response.status_code < 400 else {}
        body = payload.get("response") if isinstance(payload.get("response"), dict) else {}
        return str(body.get("id") or ""), str(body.get("email") or "")


def complete_login(*, provider: str, code: str, redirect_uri: str, state: str) -> tuple[str, str]:
    """인가 코드를 프로필로 바꾼다. 반환은 (subject, email)."""
    name = provider.strip().lower()
    if name not in PROVIDERS:
        raise ValueError("지원하지 않는 로그인입니다.")
    settings = get_settings()
    if redirect_uri.strip() != settings.oauth_redirect_uri.strip():
        raise ValueError("리다이렉트 주소가 서버 설정과 다릅니다.")
    if not code.strip():
        raise ValueError("로그인 인증 코드가 없습니다.")
    _take_state(name, state)
    access_token = _exchange_token(
        provider=name,
        code=code.strip(),
        redirect_uri=redirect_uri.strip(),
        state=state.strip(),
    )
    subject, email = _profile(provider=name, access_token=access_token)
    if not subject:
        raise ValueError("소셜 계정 정보를 읽지 못했습니다.")
    if not email.strip():
        raise ValueError("이메일 제공에 동의해 주세요.")
    return subject, email.strip()
