# 지금 할 설정 (온디맨드 RunPod + Railway)

계정 로그인만 직접 하시면 됩니다. 아래 순서대로 진행하세요.

## 채워 둔 값 (2026-12-03)

| 항목 | 값 |
|------|-----|
| Pod | `jaso-ollama-migration` (`ji0aesu4ndqi9t`) — 이전 `l11ooc7xwfl3my`에서 마이그레이션 |
| Global volume | `pleased_rose_newt` → mount `/root/.ollama` |
| GPU | RTX 2000 Ada · `$0.24/hr` |
| `OLLAMA_BASE_URL` | `https://ji0aesu4ndqi9t-11434.proxy.runpod.net` |
| `OLLAMA_MODEL` | `qwen2.5:7b-instruct` (pull·generate 확인됨) |
| `JWT_SECRET` | Railway Variables에 설정됨 (문서에 평문 보관 안 함) |
| Railway API | `https://jasosupporter-api-production.up.railway.app` |
| Railway 프로젝트 | `JasoSupporter` / 서비스 `jasosupporter-api` |

사용 후 Pod는 **Stop**. 모델은 Global volume에 남음.

Flutter:
```bash
flutter run --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
# 릴리즈: IDE의 "JasoSupporter (Railway release)" 또는
# flutter run --release --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
```

CORS: Windows/데스크톱 앱은 `CORS_ORIGINS=*` 유지. Flutter Web을 쓰면 Railway에서 origin을 제한한다.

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

## B. Railway (상시 API + Postgres) — 완료

- 프로젝트 `JasoSupporter` / 서비스 `jasosupporter-api`
- Postgres Online, GitHub `rlatkdwns575/JASOSUPPORTER` (`main`) 연결
- Root Directory `backend`, Dockerfile, healthcheck `/health`
- Public URL: `https://jasosupporter-api-production.up.railway.app`

```bash
curl https://jasosupporter-api-production.up.railway.app/health
```

Variables 템플릿: `deploy/railway.variables.example`

---

## C. Flutter

```bash
flutter run --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
```

또는 IDE 런치: **JasoSupporter (Railway)** (`.vscode/launch.json`)  
또는 `assets/.env`의 `API_BASE_URL` (gitignore, 로컬 전용).

앱에서 **회원가입/로그인** 후 설정 → 서버 상태 새로고침 → **Ollama 연결** 확인.  
(AI는 RunPod Start 후에만 연결됨.)

---

## D. 평소 루틴

1. AI 쓸 때: RunPod **Start** → 2~3분 → 앱 사용  
2. 끝나면: RunPod **Stop**  
3. Railway는 끄지 않음
