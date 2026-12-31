# JasoSupporter

취업 준비생이 경험·스펙을 구조화하고 마스터 자소서·면접·지원 기록으로 재사용하는 Flutter + FastAPI 워크스페이스입니다.

패키지 이름은 `jasosupporter`이고, 창에 보이는 이름은 **JasoSupporter**입니다. 이 앱은 Windows 전용이며 Android에서는 사용할 수 없습니다.

코칭은 이 PC의 Ollama가 순정 모델 `qwen3.8:27b` 하나를 실행합니다. `jaso-coach`는 그 코치의 이름입니다. ART 과제는 경험 정리, 자소서, 면접, 채용·지원입니다. `jaso-balance`, `jaso-evidence`, `jaso-insight`, `jaso-scan`은 가중치가 아니라 출력 형식입니다. FastAPI는 프롬프트를 만들고 경험·자소서·면접·지원 기록을 저장합니다. 생성이 끝나면 모든 출력 형식의 답을 `POST /chat/ground`가 선택 카드와 지원 기록에 대조합니다.

## 프로젝트 개요

| 구분 | 내용 |
|------|------|
| Experience | 사실 창고 (STAR-like). 자소서 문장 아님 |
| Master Essay | Q1–Q6 두괄식 5단. 선택 경험 사실만 인용 |
| 추론 | Windows에서 순정 `qwen3.8:27b` |
| 근거 검증 | 생성 후 `POST /chat/ground`. 모든 출력 형식에 적용 |
| ART 과제 | 경험 정리 / 자소서 / 면접 / 채용·지원 |
| 출력 형식 | `jaso-balance` / `jaso-evidence` / `jaso-insight` / `jaso-scan` |

## 아키텍처

```text
Flutter (Riverpod)
  → ApiClient (JWT Bearer 또는 soft X-User-Id)
  → FastAPI (프롬프트, 경험·지원 조회 도구, CRUD, 채팅방)
Windows 코칭
  → 이 PC의 Ollama 순정 모델
     qwen3.8:27b
  → ART 과제
     experienceSpec / masterResume / interview / jobApplication
  → 출력 형식
     jaso-balance / jaso-evidence / jaso-insight / jaso-scan
  → 생성 중 조회 도구 최대 2회
  → 생성 후 /chat/ground
```

| 구분 | 담당 |
|------|------|
| Windows 코칭 | 이 PC의 Ollama. 코치 이름 `jaso-coach` |
| 시스템 프롬프트·경험 컨텍스트 | 서버가 선택한 경험 카드로 조합 |
| 조회 도구 | `POST /chat/tool` 의 `lookup_experience`, `lookup_application` |
| 근거 검증 | `POST /chat/ground`. 선택 카드·지원 기록·공고·도구 결과만 허용 |
| 커리어 데이터·채팅방 | 서버 DB |
| JWT 세션 | OS 보안 저장소. 플러그인을 쓸 수 없으면 SharedPreferences |

## 실행

### 0) 이 PC의 Ollama (`jaso-coach`)

```bash
# Ollama 설치 후
ollama serve
ollama pull qwen3.8:27b
ollama list   # qwen3.8:27b 확인
```

설정 화면에서도 이 기본 모델을 받을 수 있습니다. 모델이 없으면 다른 모델로 대신 생성하지 않습니다.

CUDA 오류가 나면 CPU/Vulkan으로 `OLLAMA_HOST=127.0.0.1:11435 ollama serve` 후  
`backend/.env`의 `OLLAMA_BASE_URL=http://127.0.0.1:11435` 로 맞추세요.

### 1) 백엔드

```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env   # LLM_PROVIDER=ollama, OLLAMA_MODEL=qwen3.8:27b, JWT_SECRET
uvicorn app.main:app --reload --port 8000
```

로그인·경력 저장을 Railway에 둘 때: [`docs/RELEASE_CHECKLIST.md`](docs/RELEASE_CHECKLIST.md) · `python scripts/check_release_config.py`  
E2E 스모크: [`docs/SMOKE_CHECKLIST.md`](docs/SMOKE_CHECKLIST.md) · `python scripts/run_smoke.py`

Postgres(선택):

```bash
docker compose up -d
# .env: DATABASE_URL=postgresql+psycopg://jaso:jaso@localhost:5432/jaso_supporter
```

### Windows 앱의 로컬 모델

Windows 앱만 코칭합니다. 생성 모델은 `qwen3.8:27b` 하나입니다. 약 18GB이며, 권장은 메모리 32GB 이상과 외장 GPU VRAM 16GB 이상입니다. 내장 그래픽은 발열과 끊김이 큽니다.

화면이 ART 과제를 고릅니다.

- 경험 정리
- 마스터 자소서
- 면접 대비
- 채용 공고·지원 관리

채팅 패널에서 고르는 이름은 출력 형식입니다.

- `jaso-balance`
- `jaso-evidence`
- `jaso-insight`
- `jaso-scan`

경험 사실과 지원 기록은 저장된 카드에서 읽습니다. 없는 수치는 `(미입력)`으로 두고, 없는 사실은 질문합니다. 생성이 끝나면 모든 출력 형식의 답을 `/chat/ground`가 선택 카드와 지원 기록에 대조합니다. 기본 모델이 없으면 다른 모델로 대신 생성하지 않습니다.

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
python scripts/check_release_config.py
```

`main` 브랜치 push/PR 시 GitHub Actions에서 Flutter analyze와 릴리즈 설정 점검을 실행합니다.

코치 답변 평가는 앱 저장소가 아니라 [jasosupporter-ml](https://github.com/rlatkdwns575/jasosupporter-ml)의 [`docs/EVAL_BEFORE_AFTER.md`](https://github.com/rlatkdwns575/jasosupporter-ml/blob/main/docs/EVAL_BEFORE_AFTER.md)에서 진행합니다. 생성 모델은 순정 `qwen3.8:27b`이고, 스타일 이름은 출력 형식입니다. 평가는 FActScore, TICK, IFEval을 결합한 자동 평가입니다. 64건 세트는 설계이고, 아직 실행하지 않았습니다.

## 주요 API

| 경로 | 설명 |
|------|------|
| `POST /auth/register`, `/auth/login`, `GET /auth/me` | JWT 인증 |
| `GET/POST/DELETE /experiences` | 경험 CRUD (로컬 DB) |
| career CRUD | spec / essay / application / interview |
| `POST /chat/prompt` | Windows 코칭용 프롬프트 |
| `POST /chat/tool` | 경험 카드·지원 기록 조회 도구 |
| `POST /chat/ground` | 모든 출력 형식의 답을 선택 카드·지원 기록에 대조 |
| `POST /chat` | AI SSE (공식, Ollama) |
| `GET/POST/DELETE /chat-rooms` | 코치 대화 영속화 |
| `POST /essay/draft\|full-review` | `/chat` 편의 래퍼 |
| `GET /health`, `/models` | 헬스·Ollama 모델 목록 |

## 제품 원칙

Experience → MasterEssay → InterviewAnswer → ApplicationRecord

AI는 사용자 사실만 사용하며 허위 수치·성과·역할을 만들지 않습니다.

## 라이선스

`publish_to: none`. ProductSans 배포 시 라이선스를 확인하세요.
