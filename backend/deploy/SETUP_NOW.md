# 지금 할 설정 (온디맨드 RunPod + Railway)

계정 로그인만 직접 하시면 됩니다. 아래 순서대로 진행하세요.

## A. RunPod (필요할 때만 켤 GPU)

1. https://www.runpod.io 로그인 / 가입
2. **Pods → Deploy**
3. GPU: VRAM **16GB+** (예: RTX 4000 Ada, A4000, L4 등)
4. Template: Ubuntu + Docker 가능 이미지 (또는 Ollama 템플릿이 있으면 그것)
5. **Expose HTTP Port: `11434`**
6. Deploy 후 Pod **Start**
7. Pod **Connect / Web Terminal** 에서:

```bash
curl -fsSL https://ollama.com/install.sh | sh
OLLAMA_HOST=0.0.0.0:11434 ollama serve &
# 잠깐 대기 후
ollama pull qwen2.5:7b-instruct
# jaso-coach 가 있으면:
# ollama create jaso-coach -f Modelfile
ollama list
```

8. Pod 상세에서 **Proxy URL** 복사  
   예: `https://xxxxxx-11434.proxy.runpod.net`
9. 확인:

```bash
curl https://xxxxxx-11434.proxy.runpod.net/api/tags
```

10. **테스트 끝나면 바로 Stop** (요금!)

레포 스크립트: `deploy/runpod_setup_ollama.sh`

---

## B. Railway (상시 API + Postgres)

1. https://railway.com 로그인 (GitHub 연동 권장)
2. **New Project**
3. **Add PostgreSQL**
4. **Add Service → GitHub Repo** → `rlatkdwns575/JASOSUPPORTER`
5. Service Settings:
   - **Root Directory:** `backend`
   - Builder: Dockerfile (`backend/Dockerfile`)
6. **Variables** 추가:

| Key | Value |
|-----|--------|
| `DATABASE_URL` | Postgres 서비스 참조 (Railway UI에서 연결) |
| `OLLAMA_BASE_URL` | RunPod Proxy URL (끝 `/` 없이) |
| `OLLAMA_MODEL` | `qwen2.5:7b-instruct` 또는 `jaso-coach` |
| `OLLAMA_ALLOWED_MODELS` | `jaso-coach,qwen2.5:7b-instruct` |
| `OLLAMA_TIMEOUT_SEC` | `300` |
| `JWT_SECRET` | 긴 랜덤 문자열 (아래 생성값 사용 가능) |
| `AUTH_REQUIRED` | `true` |
| `CORS_ORIGINS` | 우선 `*` (나중에 앱 origin으로 제한) |
| `LOG_LEVEL` | `INFO` |

7. Deploy 완료 후 Public Domain 발급
8. 확인:

```bash
curl https://<your-app>.up.railway.app/health
```

기대: `"status":"ok"`, `"ollamaReachable": true|false`

템플릿: `deploy/railway.variables.example`

---

## C. Flutter

```bash
flutter run --dart-define=API_BASE_URL=https://<your-app>.up.railway.app
```

설정 → 서버 상태 새로고침 → **Ollama 연결** 확인.

---

## D. 평소 루틴

1. AI 쓸 때: RunPod **Start** → 2~3분 → 앱 사용  
2. 끝나면: RunPod **Stop**  
3. Railway는 끄지 않음
