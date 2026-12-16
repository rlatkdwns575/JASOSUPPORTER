"""가입 권한, 문서 소유권, 프롬프트 경계, 로그인 시도 제한."""

from __future__ import annotations

import json
import re
import time

ROLE_USER = "user"

# 공개 가입·소셜 로그인으로 만들 수 없는 계정 이름.
RESERVED_SIGNUP_LOCAL_PARTS = frozenset(
    {"admin", "administrator", "root", "system", "operator"}
)

# 클라이언트가 문서에 넣어도 소유권·비밀번호로 저장하지 않는 키.
# Experience.role(직무 역할)은 여기 없다.
OWNERSHIP_KEYS = frozenset(
    {
        "userId",
        "user_id",
        "ownerId",
        "owner_id",
        "isAdmin",
        "is_admin",
        "accountRole",
        "account_role",
        "password",
        "passwordHash",
        "password_hash",
        "authProvider",
        "auth_provider",
        "providerSubject",
        "provider_subject",
    }
)

_SOFT_USER_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$")
_DOC_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_.-]{0,80}$")
_EMAIL = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
_MAX_DOCUMENT_CHARS = 400_000


class RejectedInput(Exception):
    def __init__(self, detail: str) -> None:
        self.detail = detail
        super().__init__(detail)


class LoginThrottled(Exception):
    def __init__(self, detail: str) -> None:
        self.detail = detail
        super().__init__(detail)


_LOGIN_WINDOW_SEC = 600
_LOGIN_MAX_FAILURES = 8
_login_failures: dict[str, list[float]] = {}


def _login_key(email: str) -> str:
    return email.replace("\x00", "").lower().strip()


def assert_login_allowed(email: str) -> None:
    now = time.time()
    key = _login_key(email)
    recent = [stamp for stamp in _login_failures.get(key, []) if now - stamp < _LOGIN_WINDOW_SEC]
    _login_failures[key] = recent
    if len(recent) >= _LOGIN_MAX_FAILURES:
        raise LoginThrottled("로그인 시도가 너무 많습니다. 잠시 후 다시 시도해 주세요.")


def record_login_failure(email: str) -> None:
    key = _login_key(email)
    now = time.time()
    recent = [stamp for stamp in _login_failures.get(key, []) if now - stamp < _LOGIN_WINDOW_SEC]
    recent.append(now)
    _login_failures[key] = recent


def clear_login_failures(email: str) -> None:
    _login_failures.pop(_login_key(email), None)


def assert_public_member_email(email: str) -> str:
    """공개 가입은 일반 회원 이메일만 받는다. 권한 값은 받지 않는다."""
    normalized = email.replace("\x00", "").lower().strip()
    if not _EMAIL.match(normalized) or len(normalized) > 254:
        raise ValueError("유효한 이메일이 필요합니다.")
    local = normalized.split("@", 1)[0]
    if local in RESERVED_SIGNUP_LOCAL_PARTS:
        raise ValueError("이 이메일로는 가입할 수 없습니다.")
    return normalized


def assert_member_password(password: str) -> None:
    if "\x00" in password:
        raise ValueError("비밀번호에 허용되지 않은 문자가 있습니다.")
    if len(password) < 8:
        raise ValueError("비밀번호는 8자 이상이어야 합니다.")
    if len(password.encode("utf-8")) > 72:
        raise ValueError("비밀번호가 너무 깁니다.")


def checked_soft_user_id(candidate: str) -> str:
    value = candidate.replace("\x00", "").strip()
    if not _SOFT_USER_ID.match(value):
        raise RejectedInput("사용자 식별자 형식이 올바르지 않습니다.")
    return value


def checked_doc_id(doc_id: str) -> str:
    value = doc_id.replace("\x00", "").strip()
    if not _DOC_ID.match(value):
        raise RejectedInput("id 형식이 올바르지 않습니다.")
    return value


def scrub_document(data: dict) -> dict:
    """저장 본문에서 계정 소유권과 비밀번호 키를 뺀다."""
    cleaned = _scrub_value(data)
    if not isinstance(cleaned, dict):
        raise RejectedInput("저장 형식이 올바르지 않습니다.")
    encoded = json.dumps(cleaned, ensure_ascii=False)
    if len(encoded) > _MAX_DOCUMENT_CHARS:
        raise RejectedInput("저장 내용이 너무 깁니다.")
    return cleaned


def _scrub_value(value: object) -> object:
    if isinstance(value, dict):
        return {
            key: _scrub_value(item)
            for key, item in value.items()
            if key not in OWNERSHIP_KEYS
        }
    if isinstance(value, list):
        return [_scrub_value(item) for item in value]
    if isinstance(value, str):
        return value.replace("\x00", "")
    return value


def fence_untrusted(text: str) -> str:
    """사용자 문장이 시스템 구역 헤더로 읽히지 않게 줄 머리만 바꾼다."""
    lines: list[str] = []
    for line in text.replace("\x00", "").splitlines():
        stripped = line.lstrip()
        if stripped.startswith("[") or stripped.startswith("사용자:") or stripped.startswith("AI:"):
            lines.append("· " + line)
        else:
            lines.append(line)
    return "\n".join(lines)
