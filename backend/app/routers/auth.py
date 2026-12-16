"""회원가입·로그인·내 정보."""

from typing import Optional

from fastapi import APIRouter, Depends, Header, HTTPException
from pydantic import BaseModel, ConfigDict, Field

from ..deps import get_user_id
from ..security import LoginThrottled, assert_login_allowed, clear_login_failures, record_login_failure
from ..services import auth_service, oauth_service

router = APIRouter(prefix="/auth", tags=["auth"])


class AuthCredentials(BaseModel):
    """권한 필드는 받지 않는다. role, isAdmin 이 있으면 422."""

    model_config = ConfigDict(extra="forbid")

    email: str = Field(min_length=3, max_length=254)
    password: str = Field(min_length=8, max_length=128)


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user_id: str
    email: str


class OAuthStartRequest(BaseModel):
    provider: str = Field(min_length=1)
    redirect_uri: str = Field(min_length=1)


class OAuthCompleteRequest(BaseModel):
    provider: str = Field(min_length=1, max_length=32)
    code: str = Field(min_length=1, max_length=2048)
    redirect_uri: str = Field(min_length=1, max_length=300)
    state: str = Field(min_length=1, max_length=128)


class ClaimRequest(BaseModel):
    soft_user_id: str = Field(min_length=1)


class ClaimResponse(BaseModel):
    moved: int


def _require_jwt_user_id(authorization: Optional[str] = Header(default=None)) -> str:
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="Authorization Bearer token required")
    token = authorization.split(" ", 1)[1].strip()
    payload = auth_service.decode_token(token)
    if payload is None or not str(payload.get("sub") or "").strip():
        raise HTTPException(status_code=401, detail="Invalid or expired token")
    return str(payload["sub"])


@router.post("/register", response_model=TokenResponse)
def register(body: AuthCredentials) -> TokenResponse:
    try:
        user = auth_service.register_user(body.email, body.password)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    token = auth_service.create_access_token(user_id=user.id, email=user.email)
    return TokenResponse(access_token=token, user_id=user.id, email=user.email)


@router.post("/login", response_model=TokenResponse)
def login(body: AuthCredentials) -> TokenResponse:
    try:
        assert_login_allowed(body.email)
    except LoginThrottled as exc:
        raise HTTPException(status_code=429, detail=exc.detail) from exc
    user = auth_service.authenticate(body.email, body.password)
    if user is None:
        record_login_failure(body.email)
        raise HTTPException(status_code=401, detail="이메일 또는 비밀번호가 올바르지 않습니다.")
    clear_login_failures(body.email)
    token = auth_service.create_access_token(user_id=user.id, email=user.email)
    return TokenResponse(access_token=token, user_id=user.id, email=user.email)


@router.post("/oauth/start")
def oauth_start(body: OAuthStartRequest) -> dict:
    try:
        return oauth_service.start_login(provider=body.provider, redirect_uri=body.redirect_uri)
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc


@router.post("/oauth/complete", response_model=TokenResponse)
def oauth_complete(body: OAuthCompleteRequest) -> TokenResponse:
    try:
        subject, email = oauth_service.complete_login(
            provider=body.provider,
            code=body.code,
            redirect_uri=body.redirect_uri,
            state=body.state,
        )
        user = auth_service.upsert_oauth_user(
            provider=body.provider.strip().lower(),
            subject=subject,
            email=email,
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    token = auth_service.create_access_token(user_id=user.id, email=user.email)
    return TokenResponse(access_token=token, user_id=user.id, email=user.email)


@router.post("/claim", response_model=ClaimResponse)
def claim(
    body: ClaimRequest,
    jwt_user_id: str = Depends(_require_jwt_user_id),
) -> ClaimResponse:
    """로그인 직후 기기 soft identity 문서를 JWT 계정으로 이전."""
    try:
        moved = auth_service.claim_soft_identity(
            jwt_user_id=jwt_user_id,
            soft_user_id=body.soft_user_id,
        )
    except ValueError as exc:
        raise HTTPException(status_code=400, detail=str(exc)) from exc
    return ClaimResponse(moved=moved)


@router.get("/me")
def me(user_id: str = Depends(get_user_id)) -> dict:
    user = auth_service.get_user_by_id(user_id)
    if user is None:
        # soft identity (개발 폴백)일 수 있음
        return {"user_id": user_id, "email": None, "auth": "soft"}
    return {"user_id": user.id, "email": user.email, "auth": "jwt", "role": "user"}
