"""JasoSupporter FastAPI 앱 진입점."""

from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from .config import get_settings
from .db import init_db
from .logging_config import get_logger, setup_logging
from .middleware_observability import ObservabilityMiddleware
from .routers import auth, career, chat, chat_rooms, essay, experiences
from .security import LoginThrottled, RejectedInput
from .services.ollama_health import probe_ollama_reachable


@asynccontextmanager
async def lifespan(app: FastAPI):
    settings = get_settings()
    setup_logging(settings.log_level)
    logger = get_logger(__name__)
    logger.info(
        "startup llm=ollama model=%s auth_required=%s",
        settings.ollama_model,
        settings.auth_required,
    )
    if settings.auth_required and settings.cors_is_open:
        logger.warning(
            "AUTH_REQUIRED=true with open CORS_ORIGINS (*). "
            "Desktop/native is fine; Flutter Web must allowlist real origins."
        )
    try:
        settings.assert_secure_auth_config()
    except RuntimeError:
        logger.error(
            "refusing to start: AUTH_REQUIRED=true requires a strong JWT_SECRET "
            "(not default/placeholder, length >= %s)",
            settings.MIN_JWT_SECRET_LENGTH,
        )
        raise
    if not settings.auth_required and settings.jwt_secret_is_default:
        logger.warning(
            "JWT_SECRET is default/placeholder or shorter than %s chars; "
            "replace before enabling AUTH_REQUIRED",
            settings.MIN_JWT_SECRET_LENGTH,
        )
    init_db()
    yield


_settings = get_settings()
_MAX_BODY_BYTES = 2_000_000
# 로그인 필수인 배포에서는 API 스키마 문서를 열지 않는다.
_public_docs = not _settings.auth_required

app = FastAPI(
    title="JasoSupporter API",
    version="1.2.0",
    lifespan=lifespan,
    docs_url="/docs" if _public_docs else None,
    redoc_url="/redoc" if _public_docs else None,
    openapi_url="/openapi.json" if _public_docs else None,
)

app.add_middleware(ObservabilityMiddleware)
app.add_middleware(
    CORSMiddleware,
    allow_origins=_settings.cors_origin_list or ["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "Accept", "X-User-Id"],
)

@app.middleware("http")
async def security_headers(request: Request, call_next):
    length = request.headers.get("content-length")
    if length is not None:
        try:
            if int(length) > _MAX_BODY_BYTES:
                return JSONResponse(status_code=413, content={"detail": "요청이 너무 큽니다."})
        except ValueError:
            return JSONResponse(status_code=400, content={"detail": "요청 크기를 확인할 수 없습니다."})
    response = await call_next(request)
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["X-Frame-Options"] = "DENY"
    response.headers["Referrer-Policy"] = "no-referrer"
    response.headers["Cache-Control"] = "no-store"
    return response


@app.exception_handler(RejectedInput)
def rejected_input(_request: Request, exc: RejectedInput) -> JSONResponse:
    return JSONResponse(status_code=400, content={"detail": exc.detail})


@app.exception_handler(LoginThrottled)
def login_throttled(_request: Request, exc: LoginThrottled) -> JSONResponse:
    return JSONResponse(status_code=429, content={"detail": exc.detail})


app.include_router(auth.router)
app.include_router(experiences.router)
app.include_router(career.router)
app.include_router(chat.router)
app.include_router(chat_rooms.router)
app.include_router(essay.router)


@app.get("/health", tags=["meta"])
def health() -> dict:
    # API 자체는 RunPod이 꺼져 있어도 ok. ollamaReachable 만 별도 표시.
    ollama_up = probe_ollama_reachable()
    return {
        "status": "ok",
        "gemini": False,
        "authRequired": _settings.auth_required,
        "jwtSecretConfigured": not _settings.jwt_secret_is_default,
        "corsOpen": _settings.cors_is_open,
        "genaiSdk": None,
        "llmProvider": "ollama",
        "ollamaConfigured": True,
        "ollamaReachable": ollama_up,
        "cloudAiEnabled": False,
        "localModel": _settings.ollama_model,
    }
