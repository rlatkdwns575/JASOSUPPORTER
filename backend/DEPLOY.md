# JasoSupporter 배포 가이드

권장 구성: **Railway (FastAPI + Postgres) + RunPod (Ollama GPU, 온디맨드)**

```text
Flutter
  → https://<railway-app>          ← 상시 On (저렴)
       ├─ Postgres (Railway)
       └─ OLLAMA_BASE_URL=https://<runpod-proxy>
            → RunPod GPU           ← 필요할 때만 Start
```

- 집 PC를 서버로 쓰지 않음
- **RunPod은 가끔만 On** → GPU 비용 최소화
- Railway API는 Pod가 꺼져 있어도 살아 있음 (`/health`의 `ollamaReachable=false`)

---

## 온디맨드 운영 (매일 쓰는 순서)

### AI 쓰기 전 (Start)

1. RunPod 콘솔 → 해당 Pod **Start / Resume**
2. 1~3분 대기 (부팅 + 모델 로드)
3. 확인:
   ```bash
   bash deploy/check_ollama.sh https://<runpod> https://<railway>
   # 또는 앱 설정 → «상태 새로고침» → AI 연결: «가능 · AI 사용 가능»
   ```
4. Flutter에서 자소서/채팅 사용  
   (홈에 AI 불가 배너가 뜨면 «가이드»로 설정 화면의 Start/Stop 안내를 연다)

### 다 쓴 뒤 (Stop) — 중요

1. RunPod 콘솔 → Pod **Stop**
2. Stop 안 하면 **시간당 GPU 요금이 계속** 청구됨
3. Railway는 그대로 두어도 됨 (경험·로그인·CRUD는 동작, AI만 불가)
4. 앱 설정 **AI · RunPod 가이드**에도 동일 순서가 표시됨

### URL이 바뀌었을 때

Pod를 **재생성**하면 Proxy URL이 바뀔 수 있음 → Railway Variables의 `OLLAMA_BASE_URL` 갱신 후 재배포/재시작.

상세 체크리스트: [`deploy/ON_DEMAND_RUNPOD.md`](./deploy/ON_DEMAND_RUNPOD.md)

---

## 0) 사전 준비

| 항목 | 내용 |
|------|------|
| GitHub | `JASOSUPPORTER` main 최신 |
| RunPod | GPU Pod (VRAM 16GB+ 권장) |
| Railway | 계정 + GitHub 연결 |
| 모델 | `jaso-coach` 또는 베이스 `qwen2.5:7b-instruct` |

학습·Modelfile은 형제 레포 `jasosupporter-ml`을 사용합니다.

---

## 1) RunPod — Ollama

1. GPU Pod 생성 (CUDA 지원 이미지)
2. **HTTP 포트 11434** 노출 (RunPod Proxy / TCP)
3. Pod 터미널에서:

```bash
# 레포를 클론했거나 스크립트만 복사한 경우
bash deploy/runpod_setup_ollama.sh qwen2.5:7b-instruct
```

커스텀 코치:

```bash
ollama create jaso-coach -f /path/to/Modelfile
ollama list
```

확인:

```bash
curl https://<YOUR_RUNPOD_PROXY>/api/tags
```

스크립트: [`deploy/runpod_setup_ollama.sh`](./deploy/runpod_setup_ollama.sh)

**운영 팁**
- 안 쓸 때 Pod **Stop** → GPU 비용 절약
- Pod 재생성 시 Proxy URL이 바뀌면 Railway `OLLAMA_BASE_URL` 갱신
- Proxy URL이 공개되면 누구나 호출 가능 → 가능하면 접근 제한·비밀 경로 검토

---

## 2) Railway — Postgres + FastAPI

### 2-1. Postgres

1. Railway 프로젝트 생성
2. **Add → Database → PostgreSQL**
3. Variables에서 `DATABASE_URL` 확인  
   (`postgres://` / `postgresql://` 그대로 넣어도 앱이 `postgresql+psycopg://`로 정규화함)

### 2-2. FastAPI 서비스

1. **New → GitHub Repo** → `JASOSUPPORTER`
2. **Root Directory** = `backend`
3. Builder: Dockerfile (`backend/Dockerfile`, `railway.toml` 참고)
4. Start는 Dockerfile `CMD` 사용:

```bash
uvicorn app.main:app --host 0.0.0.0 --port ${PORT}
```

### 2-3. 환경 변수

| 변수 | 값 |
|------|-----|
| `DATABASE_URL` | Railway Postgres (자동 참조 가능) |
| `OLLAMA_BASE_URL` | `https://xxxx.proxy.runpod.net` (끝에 `/` 없이) |
| `OLLAMA_MODEL` | `jaso-coach` 또는 `qwen2.5:7b-instruct` |
| `OLLAMA_ALLOWED_MODELS` | `jaso-coach,qwen2.5:7b-instruct` |
| `OLLAMA_TIMEOUT_SEC` | `300` |
| `JWT_SECRET` | 32자+ 랜덤 (필수). `AUTH_REQUIRED=true` 인데 기본값·플레이스홀더·짧은 값이면 **기동 거부** |
| `AUTH_REQUIRED` | `true` |
| `CORS_ORIGINS` | Windows/데스크톱은 `*` 유지 가능. Flutter Web이면 실제 origin으로 제한 |
| `LOG_LEVEL` | `INFO` |

### 2-4. 배포 후 확인

```bash
bash deploy/check_ollama.sh https://<runpod> https://<railway-app>
# 또는
curl https://<railway-app>/health
curl https://<railway-app>/models
```

기대 `/health` 필드: `llmProvider=ollama`, `localModel`, `authRequired=true`, `jwtSecretConfigured=true`, `corsOpen`(Web이면 `false` 권장)

---

## 3) Flutter 클라이언트

```bash
flutter run --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
```

또는 Cursor/VS Code에서 **JasoSupporter (Railway)** / **Railway release** 런치 구성 사용 (`.vscode/launch.json`).

릴리즈 빌드에도 동일한 `API_BASE_URL`을 **반드시** `--dart-define` 으로 넣습니다.

```bash
flutter build windows --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
```

`AUTH_REQUIRED=true`이면 설정 화면에서 **회원가입/로그인** 필수입니다.

주기 점검: `python scripts/check_release_config.py` · [`docs/RELEASE_CHECKLIST.md`](../docs/RELEASE_CHECKLIST.md)

---

## 4) 로컬에서 배포 구성 흉내 (선택)

```bash
cd backend
docker compose up -d
cp .env.example .env
# DATABASE_URL=postgresql+psycopg://jaso:jaso@localhost:5432/jaso_supporter
# OLLAMA_BASE_URL=http://127.0.0.1:11434
uvicorn app.main:app --reload --port 8000
```

Docker 이미지 로컬 검증:

```bash
cd backend
docker build -t jaso-api .
docker run --rm -p 8000:8000 \
  -e DATABASE_URL=sqlite:///./jaso_supporter.db \
  -e JWT_SECRET=local-dev-secret-at-least-32chars \
  -e OLLAMA_BASE_URL=http://host.docker.internal:11434 \
  jaso-api
```

---

## 5) 보안 체크리스트

- [ ] `.env` / Railway Variables에 비밀키 — Git 커밋 금지
- [ ] `JWT_SECRET` 기본값(`dev-change-me-jaso-supporter`)·플레이스홀더·32자 미만 사용 금지
- [ ] `AUTH_REQUIRED=true` (이 조합에서 약한 `JWT_SECRET` 이면 API가 시작되지 않음)
- [ ] `CORS_ORIGINS=*` 금지
- [ ] RunPod Ollama URL 노출 최소화
- [ ] 프로덕션 DB는 SQLite 말고 Postgres

---

## 6) 트러블슈팅

| 증상 | 확인 |
|------|------|
| `/chat` 타임아웃 | RunPod Pod On? `OLLAMA_TIMEOUT_SEC`? 모델 pull 완료? |
| DB 연결 실패 | `DATABASE_URL` / `psycopg` / Railway private network |
| `jwtSecretConfigured=false` | `JWT_SECRET` 을 32자+ 랜덤으로 교체 |
| 서버 기동 실패 (`JWT_SECRET`) | `AUTH_REQUIRED=true` + 약한 비밀키 → Variables에서 교체 후 재배포 |
| CORS 오류 | Flutter Web origin을 `CORS_ORIGINS`에 추가 |
| SSE 중 끊김 | Railway/프록시 idle timeout, Ollama 응답 지연 |

관련 파일:

- [`Dockerfile`](./Dockerfile)
- [`railway.toml`](./railway.toml)
- [`Procfile`](./Procfile)
- [`deploy/runpod_setup_ollama.sh`](./deploy/runpod_setup_ollama.sh)
- [`deploy/check_ollama.sh`](./deploy/check_ollama.sh)
