"""설정·보안 플래그 테스트."""

from app.config import DEFAULT_JWT_SECRET, Settings, normalize_database_url


def test_jwt_secret_is_default_detects_placeholder() -> None:
    settings = Settings(jwt_secret=DEFAULT_JWT_SECRET)
    assert settings.jwt_secret_is_default is True


def test_jwt_secret_is_default_accepts_long_custom_secret() -> None:
    settings = Settings(jwt_secret="this-is-a-long-production-secret-value")
    assert settings.jwt_secret_is_default is False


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
