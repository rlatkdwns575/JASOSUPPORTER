"""공용 의존성. JWT Bearer 우선, 개발용 soft X-User-Id 폴백."""

from typing import Optional

from fastapi import Header, HTTPException, Query

from .config import get_settings
from .security import RejectedInput, checked_soft_user_id
from .services import auth_service


def get_user_id(
    authorization: Optional[str] = Header(default=None),
    user_id_q: Optional[str] = Query(default=None, alias="userId"),
    user_id_h: Optional[str] = Header(default=None, alias="X-User-Id"),
) -> str:
    settings = get_settings()

    if authorization and authorization.lower().startswith("bearer "):
        token = authorization.split(" ", 1)[1].strip()
        payload = auth_service.decode_token(token)
        if payload is None or not str(payload.get("sub") or "").strip():
            raise HTTPException(status_code=401, detail="Invalid or expired token")
        return str(payload["sub"])

    if settings.auth_required:
        raise HTTPException(status_code=401, detail="Authorization Bearer token required")

    raw = (user_id_q or user_id_h or "").strip()
    if not raw:
        return settings.default_user_id
    try:
        candidate = checked_soft_user_id(raw)
    except RejectedInput as exc:
        raise HTTPException(status_code=400, detail=exc.detail) from exc
    # 로그인 계정 id를 헤더로 흉내 내 그 데이터를 읽지 못하게 한다.
    if auth_service.get_user_by_id(candidate) is not None:
        raise HTTPException(status_code=403, detail="다른 계정의 식별자는 사용할 수 없습니다.")
    return candidate
