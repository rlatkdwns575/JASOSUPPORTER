"""애플리케이션 설정. 비밀 키는 .env 에서만 로드한다."""

from functools import lru_cache
from typing import ClassVar

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

DEFAULT_JWT_SECRET = "dev-change-me-jaso-supporter"
# DEPLOY.md: 프로덕션 JWT_SECRET 은 32자+ 랜덤.
MIN_JWT_SECRET_LENGTH = 32
# .env.example / railway 템플릿에 자주 남는 플레이스홀더.
WEAK_JWT_PLACEHOLDERS = frozenset(
    {
        DEFAULT_JWT_SECRET,
        "반드시_긴_랜덤_문자열로_교체",
        "REPLACE_WITH_LONG_RANDOM_SECRET",
        "change-me",
        "changeme",
        "secret",
        "jwt-secret",
        "your-secret-here",
    }
)


def normalize_database_url(url: str) -> str:
    """Railway 등이 주는 postgresql:// 를 psycopg 드라이버 URL로 맞춘다."""
    value = (url or "").strip()
    if value.startswith("postgres://"):
        return "postgresql+psycopg://" + value[len("postgres://") :]
    if value.startswith("postgresql://"):
        return "postgresql+psycopg://" + value[len("postgresql://") :]
    return value


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    # LLM — Ollama (로컬 또는 RunPod 등 원격)
    llm_provider: str = "ollama"
    ollama_base_url: str = "http://127.0.0.1:11435"
    ollama_model: str = "jaso-coach"
    ollama_allowed_models: str = "jaso-coach,qwen3:1.7b"
    ollama_timeout_sec: int = 300

    # App
    default_user_id: str = "default"
    database_url: str = "sqlite:///./jaso_supporter.db"
    cors_origins: str = "*"
    # 선택 경험이 없을 때 최근 Experience 폴백 개수
    rag_top_k: int = 5
    log_level: str = "INFO"

    jwt_secret: str = DEFAULT_JWT_SECRET
    jwt_algorithm: str = "HS256"
    jwt_expire_minutes: int = 60 * 24 * 7
    auth_required: bool = False

    # OAuth. 비밀은 .env 만. 리다이렉트는 데스크톱 앱이 받는 고정 주소.
    google_client_id: str = ""
    google_client_secret: str = ""
    kakao_client_id: str = ""
    kakao_client_secret: str = ""
    naver_client_id: str = ""
    naver_client_secret: str = ""
    oauth_redirect_uri: str = "http://127.0.0.1:43821/callback"

    DEFAULT_JWT_SECRET: ClassVar[str] = DEFAULT_JWT_SECRET
    MIN_JWT_SECRET_LENGTH: ClassVar[int] = MIN_JWT_SECRET_LENGTH

    @field_validator("database_url", mode="before")
    @classmethod
    def _normalize_database_url(cls, value: object) -> object:
        if isinstance(value, str):
            return normalize_database_url(value)
        return value

    @property
    def jwt_secret_is_default(self) -> bool:
        """기본·플레이스홀더·짧은 비밀키면 True. /health jwtSecretConfigured 에 사용."""
        secret = self.jwt_secret.strip()
        if not secret:
            return True
        if secret in WEAK_JWT_PLACEHOLDERS:
            return True
        if len(secret) < MIN_JWT_SECRET_LENGTH:
            return True
        return False

    def assert_secure_auth_config(self) -> None:
        """AUTH_REQUIRED=true 이면 약한 JWT_SECRET 으로 기동하지 못하게 한다."""
        if not self.auth_required:
            return
        if self.jwt_secret_is_default:
            raise RuntimeError(
                "AUTH_REQUIRED=true 인데 JWT_SECRET 이 기본값·플레이스홀더이거나 "
                f"{MIN_JWT_SECRET_LENGTH}자 미만입니다. "
                "Railway Variables / backend/.env 에서 긴 랜덤 비밀키로 교체하세요."
            )

    @property
    def cors_origin_list(self) -> list[str]:
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]

    @property
    def cors_is_open(self) -> bool:
        """`*` 또는 비어 있으면 모든 origin 허용."""
        origins = self.cors_origin_list
        return not origins or origins == ["*"]

    @property
    def ollama_enabled(self) -> bool:
        return True

    @property
    def allowed_ollama_models(self) -> list[str]:
        models = [
            item.strip()
            for item in self.ollama_allowed_models.split(",")
            if item.strip()
        ]
        default = self.ollama_model.strip()
        if default and default not in models:
            models.insert(0, default)
        return models

    def resolve_ollama_model(self, requested: str | None) -> str:
        candidate = (requested or "").strip()
        allowed = self.allowed_ollama_models
        if candidate and candidate in allowed:
            return candidate
        return self.ollama_model

    @property
    def active_llm_provider(self) -> str:
        return "ollama"


@lru_cache
def get_settings() -> Settings:
    return Settings()
