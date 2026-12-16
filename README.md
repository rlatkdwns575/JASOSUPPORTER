# JasoSupporter

취업 준비생이 경험·스펙을 구조화하고 마스터 자소서·면접·지원 기록으로 재사용하는 Flutter + FastAPI 워크스페이스입니다.

패키지 이름은 `jasosupporter`이고, 창에 보이는 이름은 **JasoSupporter**입니다. 이 앱은 Windows 전용이며 Android에서는 사용할 수 없습니다.

코칭은 이 PC의 Ollama가 `jaso-coach` 가중치를 실행합니다. `jaso-coach`는 `jaso-balance`, `jaso-evidence`, `jaso-insight`, `jaso-scan` 네 개를 묶은 이름입니다. FastAPI는 프롬프트를 만들고 경험·자소서·면접·지원 기록을 저장합니다.

학습·Gold 데이터는 형제 레포 [jasosupporter-ml](../jasosupporter-ml)에서 수행합니다.

## 프로젝트 개요

| 구분 | 내용 |
|------|------|
| Experience | 사실 창고 (STAR-like). 자소서 문장 아님 |
| Master Essay | Q1–Q6 두괄식 5단. 선택 경험 사실만 인용 |
| 추론 | Windows에서 고른 `jaso-coach` 가중치 |
| 학습 | `jasosupporter-ml` QLoRA → `ollama create jaso-coach` |

## 아키텍처

```text
Flutter (Riverpod)
  → ApiClient (JWT Bearer 또는 soft X-User-Id)
  → FastAPI (프롬프트, CRUD, 채팅방)
Windows 코칭
  → 이 PC의 Ollama 가중치 하나
     jaso-balance / jaso-evidence / jaso-insight / jaso-scan
```

| 구분 | 담당 |
|------|------|
| Windows 코칭 | 이 PC의 Ollama. 묶음 이름 `jaso-coach` |
| 시스템 프롬프트·경험 컨텍스트 | 서버가 선택한 경험 카드로 조합 |
| 커리어 데이터·채팅방 | 서버 DB |
| JWT 세션 | OS 보안 저장소. 플러그인을 쓸 수 없으면 SharedPreferences |

## 실행

### 0) 이 PC의 Ollama (`jaso-coach`)

```bash
# Ollama 설치 후
ollama serve
# 학습·create: jasosupporter-ml README 참고
ollama list   # jaso-balance, jaso-evidence, jaso-insight, jaso-scan 확인
```

CUDA 오류가 나면 CPU/Vulkan으로 `OLLAMA_HOST=127.0.0.1:11435 ollama serve` 후  
`backend/.env`의 `OLLAMA_BASE_URL=http://127.0.0.1:11435` 로 맞추세요.

### 1) 백엔드

```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env   # LLM_PROVIDER=ollama, OLLAMA_MODEL=jaso-coach, JWT_SECRET
uvicorn app.main:app --reload --port 8000
```

프로덕션(Railway + RunPod Ollama): [`backend/DEPLOY.md`](backend/DEPLOY.md)  
온디맨드 요약: AI 쓰기 전 RunPod **Start** → 앱 설정에서 **상태 새로고침** → 끝나면 **Stop** ([`backend/deploy/ON_DEMAND_RUNPOD.md`](backend/deploy/ON_DEMAND_RUNPOD.md)).  
릴리즈 `dart-define`/CORS: [`docs/RELEASE_CHECKLIST.md`](docs/RELEASE_CHECKLIST.md) · `python scripts/check_release_config.py`  
E2E 스모크: [`docs/SMOKE_CHECKLIST.md`](docs/SMOKE_CHECKLIST.md) · `python scripts/run_smoke.py`

Postgres(선택):

```bash
docker compose up -d
# .env: DATABASE_URL=postgresql+psycopg://jaso:jaso@localhost:5432/jaso_supporter
```

### Windows 앱의 로컬 모델

Windows 앱만 코칭합니다. 모델은 Qwen에 QLoRA를 적용한 가중치 4개이고, 묶음 이름은 `jaso-coach`입니다.

- `jaso-balance`
- `jaso-evidence`
- `jaso-insight`
- `jaso-scan`

학습으로 이 PC에 만들기 전에는 그 가중치로 생성하지 않습니다. 다른 모델로 대신 생성하지 않습니다.

### 2) Flutter

```bash
flutter pub get
flutter run -d windows
```

로컬 API 주소는 `http://localhost:8000`입니다. Railway에 붙일 때는 `--dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app` 를 넣습니다.

설정 화면에서 회원가입/로그인하면 JWT로 전환됩니다. 토큰은 OS 보안 저장소에 둡니다.

### 검증

```bash
flutter analyze
flutter test
cd backend && pytest
python -m eval.generation_eval
```

`main` 브랜치 push/PR 시 GitHub Actions에서 Flutter analyze·test와 backend pytest를 실행합니다.

## 주요 API

| 경로 | 설명 |
|------|------|
| `POST /auth/register`, `/auth/login`, `GET /auth/me` | JWT 인증 |
| `GET/POST/DELETE /experiences` | 경험 CRUD (로컬 DB) |
| career CRUD | spec / essay / application / interview |
| `POST /chat` | AI SSE (공식, Ollama) |
| `GET/POST/DELETE /chat-rooms` | 코치 대화 영속화 |
| `POST /essay/draft\|full-review` | `/chat` 편의 래퍼 |
| `GET /health`, `/models` | 헬스·Ollama 모델 목록 |

## 제품 원칙

Experience → MasterEssay → InterviewAnswer → ApplicationRecord

AI는 사용자 사실만 사용하며 허위 수치·성과·역할을 만들지 않습니다.

## 라이선스

`publish_to: none`. ProductSans 배포 시 라이선스를 확인하세요.
