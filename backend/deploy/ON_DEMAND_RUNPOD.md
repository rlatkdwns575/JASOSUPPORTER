# RunPod 온디맨드 체크리스트

비용 원칙: **GPU는 쓸 때만 Start, 끝나면 바로 Stop.**

## 최초 1회

- [x] RunPod GPU Pod 생성, HTTP **11434** 노출 (`jaso-ollama-migration` / `ji0aesu4ndqi9t`)
- [x] Global volume `pleased_rose_newt` → `/root/.ollama` + `qwen2.5:7b-instruct`
- [x] Railway `OLLAMA_BASE_URL` = `https://ji0aesu4ndqi9t-11434.proxy.runpod.net`
- [x] Railway API = `https://jasosupporter-api-production.up.railway.app`

## 세션마다

| 단계 | 행동 |
|------|------|
| 시작 | RunPod **Start** → 2~3분 대기 |
| 확인 | `/health` 의 `ollamaReachable: true` 또는 `check_ollama.sh` |
| 사용 | Flutter / API 채팅 |
| 종료 | RunPod **Stop** (필수) |

## 꺼져 있을 때 증상

- 홈 배너: **AI(Ollama)에 연결되지 않습니다… Start… Stop…** → «다시 시도» / «가이드»
- 앱 설정 → **AI 연결: 불가 · RunPod Pod Start 필요**
- 설정 **AI · RunPod 가이드** 카드에 Start → 사용 → Stop 순서 표시
- `/chat`: “설정 → 상태 새로고침…” 안내 메시지
- Railway `/health` 의 `status` 는 여전히 `ok` (API·DB는 정상)

## 비용 감각

- Stop 상태: GPU 과금 없음 (디스크/볼륨 정책은 RunPod 플랜 확인)
- Start 상태: **분·시간 단위 과금** → 데모 끝나면 즉시 Stop
