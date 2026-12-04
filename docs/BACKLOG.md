# JasoSupporter — 천천히 고칠 백로그

인프라(Railway + on-demand RunPod) 안정화 이후 점진 작업. 제품 슬림화 PR과 분리.

1. ~~RunPod Pod Start/Stop를 앱/문서에서 더 명확히~~ (완료 — 홈 배너 «가이드», 설정 AI·RunPod 카드, DEPLOY/ON_DEMAND 문구 정렬)
2. ~~Production JWT Secret 교체 점검·강제~~ (완료 — `AUTH_REQUIRED=true` 시 약한 JWT_SECRET 기동 거부, /health·배너 32자 기준)
3. ~~릴리즈 빌드 `dart-define` / CORS allowlist 주기 점검~~ (완료 — `check_release_config.py`+CI, `/health.corsOpen`, 설정 API 출처/CORS, RELEASE_CHECKLIST)
4. ~~포트폴리오 API·테이블 실제 삭제 및 클라이언트 모델 purge~~ (완료 — API/모델/enum 제거, DB에 남은 `portfolioProject` kind 행은 무시·선택 정리)
5. ~~`AssistantMode.portfolio` 잔존 프롬프트·칩 정리~~ (완료)
6. ~~경험 세부 폼 고용형 다듬기~~ (완료 — 잔여 subtype 연구실·수업프로젝트·공모전·워홀·어학연수에 segmented/상태·기간 처리 정렬)
7. ~~홈 대시보드 통계·CTA를 슬림 IA에 맞게 재배치~~ (완료)
8. ~~product rules / AGENTS.md / Figma 규칙에서 포트폴리오·장문 개요 문구 정리~~ (완료)
9. ~~E2E 스모크 체크리스트 자동화(로그인·경험 CRUD·챗·Pod stop UX)~~ (완료 — `test_e2e_smoke.py` + Flutter UX 계약 + `scripts/run_smoke.py` + `docs/SMOKE_CHECKLIST.md`)
