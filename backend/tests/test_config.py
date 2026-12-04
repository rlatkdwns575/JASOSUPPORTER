"""설정·보안 플래그 테스트."""

import pytest

from app.config import (
    DEFAULT_JWT_SECRET,
    MIN_JWT_SECRET_LENGTH,
    Settings,
    normalize_database_url,
)

_STRONG_SECRET = "this-is-a-long-production-secret-value"


def test_jwt_secret_is_default_detects_placeholder() -> None:
    settings = Settings(jwt_secret=DEFAULT_JWT_SECRET)
    assert settings.jwt_secret_is_default is True


def test_jwt_secret_is_default_detects_env_example_placeholder() -> None:
    settings = Settings(jwt_secret="반드시_긴_랜덤_문자열로_교체")
    assert settings.jwt_secret_is_default is True


def test_jwt_secret_is_default_detects_short_secret() -> None:
    settings = Settings(jwt_secret="short-but-custom")
    assert len("short-but-custom") < MIN_JWT_SECRET_LENGTH
    assert settings.jwt_secret_is_default is True


def test_jwt_secret_is_default_accepts_long_custom_secret() -> None:
    settings = Settings(jwt_secret=_STRONG_SECRET)
    assert len(_STRONG_SECRET) >= MIN_JWT_SECRET_LENGTH
    assert settings.jwt_secret_is_default is False


def test_assert_secure_auth_config_allows_local_dev() -> None:
    settings = Settings(auth_required=False, jwt_secret=DEFAULT_JWT_SECRET)
    settings.assert_secure_auth_config()


def test_assert_secure_auth_config_blocks_weak_secret_when_auth_required() -> None:
    settings = Settings(auth_required=True, jwt_secret=DEFAULT_JWT_SECRET)
    with pytest.raises(RuntimeError, match="JWT_SECRET"):
        settings.assert_secure_auth_config()


def test_assert_secure_auth_config_accepts_strong_secret() -> None:
    settings = Settings(auth_required=True, jwt_secret=_STRONG_SECRET)
    settings.assert_secure_auth_config()


def test_cors_is_open_detects_wildcard() -> None:
    assert Settings(cors_origins="*").cors_is_open is True
    assert Settings(cors_origins="https://app.example.com").cors_is_open is False


def test_active_llm_provider_is_ollama() -> None:
    settings = Settings()
    assert settings.active_llm_provider == "ollama"


def test_ollama_model_resolution() -> None:
    settings = Settings(
        ollama_model="jaso-coach",
        ollama_allowed_models="jaso-coach,qwen3:1.7b",
    )
    assert settings.resolve_ollama_model("qwen3:1.7b") == "qwen3:1.7b"
    assert settings.resolve_ollama_model("unknown") == "jaso-coach"
    assert "jaso-coach" in settings.allowed_ollama_models


def test_normalize_database_url_for_railway() -> None:
    assert normalize_database_url("postgres://u:p@h/db") == "postgresql+psycopg://u:p@h/db"
    assert (
        normalize_database_url("postgresql://u:p@h/db")
        == "postgresql+psycopg://u:p@h/db"
    )
    assert normalize_database_url("sqlite:///./x.db") == "sqlite:///./x.db"


def test_settings_normalizes_postgres_url() -> None:
    settings = Settings(database_url="postgresql://u:p@host:5432/railway")
    assert settings.database_url.startswith("postgresql+psycopg://")
