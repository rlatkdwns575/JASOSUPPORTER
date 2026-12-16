"""SQLModel 기반 저장소.

- CareerDocument: 커리어 JSON 문서
- AuthUser: 이메일/비밀번호 계정
"""

from typing import Optional

from sqlalchemy import inspect
from sqlmodel import Field, SQLModel, create_engine

from .config import get_settings


class CareerDocument(SQLModel, table=True):
    __tablename__ = "career_documents"

    pk: Optional[int] = Field(default=None, primary_key=True)
    user_id: str = Field(index=True)
    kind: str = Field(index=True)
    doc_id: str = Field(index=True)
    data: str = ""
    updated_at: str = ""


class AuthUser(SQLModel, table=True):
    __tablename__ = "auth_users"

    id: str = Field(primary_key=True)
    email: str = Field(index=True, unique=True)
    password_hash: str = ""
    created_at: str = ""
    # 공개 가입은 user 만 기록한다. admin 은 이 API로 만들지 않는다.
    role: str = "user"
    auth_provider: str = ""
    provider_subject: str = ""


_settings = get_settings()
_connect_args = {"check_same_thread": False} if _settings.database_url.startswith("sqlite") else {}
engine = create_engine(_settings.database_url, echo=False, connect_args=_connect_args)


def init_db() -> None:
    SQLModel.metadata.create_all(engine)
    _ensure_auth_user_columns()


def _ensure_auth_user_columns() -> None:
    """기존 auth_users 에 없는 열만 더한다. create_all 은 기존 표를 바꾸지 않는다."""
    names = {column["name"] for column in inspect(engine).get_columns("auth_users")}
    statements: list[str] = []
    if "auth_provider" not in names:
        statements.append("ALTER TABLE auth_users ADD COLUMN auth_provider VARCHAR DEFAULT ''")
    if "provider_subject" not in names:
        statements.append("ALTER TABLE auth_users ADD COLUMN provider_subject VARCHAR DEFAULT ''")
    if "role" not in names:
        statements.append("ALTER TABLE auth_users ADD COLUMN role VARCHAR DEFAULT 'user'")
    if not statements:
        return
    with engine.begin() as conn:
        for statement in statements:
            conn.exec_driver_sql(statement)
