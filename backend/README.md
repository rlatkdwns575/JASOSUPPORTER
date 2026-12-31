# JasoSupporter Backend (FastAPI)

프롬프트 구성, 경험 조회 도구, 커리어 CRUD, JWT 인증을 담당합니다.  
Windows 코칭 생성은 이 PC의 Ollama 순정 모델 `qwen3.8:27b`입니다. Google API 키는 필요하지 않습니다. 생성이 끝나면 모든 출력 형식의 답을 `/chat/ground`가 선택 카드와 지원 기록에 대조합니다.

`jaso-coach`는 코치 이름입니다. ART 과제는 화면 모드이고, `jaso-balance` 등 네 이름은 출력 형식입니다.

## 구조

```text
backend/
├─ app/
│  ├─ main.py / config.py / deps.py / db.py / store.py
│  ├─ routers/   auth, experiences, career, chat, chat_rooms, essay
│  └─ services/  auth, llm (ollama), rag, prompt_builder, …
├─ docker-compose.yml   # Postgres
└─ requirements.txt
```

## 실행

1. 이 PC Ollama에 `qwen3.8:27b` 준비
2. 백엔드:

```bash
cd backend
python -m venv .venv
.venv\Scripts\Activate.ps1   # Windows
pip install -r requirements.txt
copy .env.example .env
# LLM_PROVIDER=ollama
# OLLAMA_MODEL=qwen3.8:27b
uvicorn app.main:app --reload --port 8000
```

### PostgreSQL

```bash
docker compose up -d
DATABASE_URL=postgresql+psycopg://jaso:jaso@localhost:5432/jaso_supporter
```

Railway에 계정·경력 저장을 올릴 때는 [docs/RELEASE_CHECKLIST.md](../docs/RELEASE_CHECKLIST.md)를 참고하세요. Windows 코칭은 이 PC의 Ollama입니다.

## 인증

| 설정 | 동작 |
|------|------|
| `Authorization: Bearer <jwt>` | `sub` = user_id (권장) |
| `AUTH_REQUIRED=false` (기본) | Bearer 없으면 `X-User-Id` soft 폴백 |
| `AUTH_REQUIRED=true` | Bearer 필수 |

## 주요 API

| 경로 | 설명 |
|------|------|
| `/health` | llmProvider / ollama / auth |
| `/models`, `/chat` | Ollama 모델 목록, AI SSE |
| `/chat/prompt` | Windows 앱이 이 PC Ollama로 생성할 프롬프트 |
| `/chat/tool` | `lookup_experience`, `lookup_application`으로 저장된 사실을 읽음 |
| `/chat/ground` | 모든 출력 형식의 답을 선택 경험 ID와 지원 기록에 대조 |
| `/chat-rooms` | 코치 대화 영속화 |
| `/experiences` | CRUD (선택 경험은 채팅 시 카드 컨텍스트로 주입) |
| career CRUD | spec, essays, applications, interview |
| `/essay/draft`, `/essay/full-review` | `/chat` 편의 래퍼 |

## 경험 컨텍스트

- 기본: 사용자가 고른 Experience ID를 카드 텍스트로 프롬프트에 삽입
- 미선택 시: 로컬 DB의 최근 경험 `RAG_TOP_K`개 폴백 (벡터 DB 없음)
- 생성 중 모델이 `[lookup_experience]` 또는 `[lookup_application]`을 쓰면 앱이 `/chat/tool`로 같은 기록을 다시 읽음
