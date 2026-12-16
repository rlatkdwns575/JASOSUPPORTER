"""JWT + 비밀번호 해시 인증."""

from __future__ import annotations

import uuid
from datetime import datetime, timedelta, timezone
from typing import Optional

import bcrypt
from jose import JWTError, jwt
from sqlmodel import Session, select

from ..config import get_settings
from ..db import AuthUser, engine
from ..logging_config import get_logger
from ..security import ROLE_USER, assert_member_password, assert_public_member_email

logger = get_logger(__name__)


def hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")


# 없는 계정에도 해시 비교를 한 번 해서 응답 속도로 가입 여부를 가리지 않는다.
_DUMMY_PASSWORD_HASH = hash_password("not-a-real-password")
_JWT_ALGORITHM = "HS256"


def verify_password(password: str, password_hash: str) -> bool:
    if not password_hash:
        return False
    try:
        return bcrypt.checkpw(password.encode("utf-8"), password_hash.encode("utf-8"))
    except Exception:
        return False


def create_access_token(*, user_id: str, email: str) -> str:
    settings = get_settings()
    expire = datetime.now(timezone.utc) + timedelta(minutes=settings.jwt_expire_minutes)
    payload = {
        "sub": user_id,
        "email": email,
        "exp": expire,
        "iat": datetime.now(timezone.utc),
    }
    return jwt.encode(payload, settings.jwt_secret, algorithm=_JWT_ALGORITHM)


def decode_token(token: str) -> Optional[dict]:
    settings = get_settings()
    try:
        return jwt.decode(token, settings.jwt_secret, algorithms=[_JWT_ALGORITHM])
    except JWTError:
        logger.info("invalid JWT")
        return None


def get_user_by_email(email: str) -> Optional[AuthUser]:
    with Session(engine) as session:
        return session.exec(select(AuthUser).where(AuthUser.email == email.lower().strip())).first()


def get_user_by_id(user_id: str) -> Optional[AuthUser]:
    with Session(engine) as session:
        return session.get(AuthUser, user_id)


def register_user(email: str, password: str) -> AuthUser:
    normalized = assert_public_member_email(email)
    assert_member_password(password)
    if get_user_by_email(normalized) is not None:
        raise ValueError("이미 등록된 이메일입니다.")
    user = AuthUser(
        id=str(uuid.uuid4()),
        email=normalized,
        password_hash=hash_password(password),
        created_at=datetime.now(timezone.utc).isoformat(),
        role=ROLE_USER,
    )
    with Session(engine) as session:
        session.add(user)
        session.commit()
        session.refresh(user)
        return user


def upsert_oauth_user(*, provider: str, subject: str, email: str) -> AuthUser:
    """소셜 계정으로 로그인한다. 같은 이메일이 있으면 그 계정에 연결한다."""
    if "@" not in email.lower().strip():
        raise ValueError("이메일 제공에 동의해 주세요.")
    normalized = assert_public_member_email(email)
    provider_name = provider.strip()
    subject_id = subject.strip()
    if not provider_name or not subject_id:
        raise ValueError("소셜 계정 정보가 없습니다.")
    with Session(engine) as session:
        linked = session.exec(
            select(AuthUser).where(
                AuthUser.auth_provider == provider_name,
                AuthUser.provider_subject == subject_id,
            )
        ).first()
        if linked is not None:
            return linked
        existing = session.exec(select(AuthUser).where(AuthUser.email == normalized)).first()
        if existing is not None:
            existing.auth_provider = provider_name
            existing.provider_subject = subject_id
            session.add(existing)
            session.commit()
            session.refresh(existing)
            return existing
        user = AuthUser(
            id=str(uuid.uuid4()),
            email=normalized,
            password_hash="",
            created_at=datetime.now(timezone.utc).isoformat(),
            role=ROLE_USER,
            auth_provider=provider_name,
            provider_subject=subject_id,
        )
        session.add(user)
        session.commit()
        session.refresh(user)
        return user


def authenticate(email: str, password: str) -> Optional[AuthUser]:
    user = get_user_by_email(email)
    password_hash = user.password_hash if user is not None and user.password_hash else _DUMMY_PASSWORD_HASH
    if not verify_password(password, password_hash):
        return None
    if user is None or not user.password_hash:
        return None
    return user


def claim_soft_identity(*, jwt_user_id: str, soft_user_id: str) -> int:
    """로그인 전 soft X-User-Id 데이터를 JWT 계정으로 이전.

    다른 AuthUser id 로의 이전은 거부한다.
    """
    from .. import store

    soft = soft_user_id.strip()
    jwt_id = jwt_user_id.strip()
    if not soft or soft == jwt_id:
        return 0
    if soft == "default":
        # 공유 default 키는 이전하지 않는다.
        return 0
    other = get_user_by_id(soft)
    if other is not None:
        raise ValueError("다른 계정의 데이터는 가져올 수 없습니다.")
    return store.reassign_user_id(from_user_id=soft, to_user_id=jwt_id)
