# RunPod 온디맨드 체크리스트

비용 원칙: **GPU는 쓸 때만 Start, 끝나면 바로 Stop.**

## 최초 1회

- [ ] RunPod GPU Pod 생성, HTTP **11434** 노출
- [ ] `bash deploy/runpod_setup_ollama.sh` (또는 수동 Ollama + 모델)
- [ ] Railway에 `OLLAMA_BASE_URL` 등록
- [ ] `curl https://<runpod>/api/tags` 성공

## 세션마다

| 단계 | 행동 |
|------|------|
| 시작 | RunPod **Start** → 2~3분 대기 |
| 확인 | `/health` 의 `ollamaReachable: true` 또는 `check_ollama.sh` |
| 사용 | Flutter / API 채팅 |
| 종료 | RunPod **Stop** (필수) |

## 꺼져 있을 때 증상

- 앱 설정: **Ollama 연결: 불가 (RunPod Stop?)**
- `/chat`: “RunPod을 Start 한 뒤…” 안내 메시지
- Railway `/health` 의 `status` 는 여전히 `ok` (API·DB는 정상)

## 비용 감각

- Stop 상태: GPU 과금 없음 (디스크/볼륨 정책은 RunPod 플랜 확인)
- Start 상태: **분·시간 단위 과금** → 데모 끝나면 즉시 Stop
