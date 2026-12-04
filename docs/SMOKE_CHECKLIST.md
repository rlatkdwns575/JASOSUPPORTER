# E2E 스모크 체크리스트

로그인 · 경험 CRUD · 챗 · Pod Start/Stop UX를 배포 전·후 확인한다.

## 자동 (CI / 로컬)

```bash
python scripts/run_smoke.py
```

또는 개별 실행:

```bash
python scripts/check_release_config.py
cd backend && python -m pytest -q tests/test_e2e_smoke.py
cd backend && python smoke_test.py
flutter test test/e2e_smoke_checklist_test.dart
```

| 항목 | 자동화 |
|------|--------|
| `/health` + `ollamaReachable` / `corsOpen` | `test_e2e_smoke.py` |
| 회원가입·로그인·`/auth/me` | `test_e2e_smoke.py` |
| 경험 저장·조회·삭제 | `test_e2e_smoke.py` |
| `/chat` SSE 형태 | `test_e2e_smoke.py` |
| AI 불가 배너 Start/Stop 문구 | `e2e_smoke_checklist_test.dart` |
| 설정 가이드 라우트·Stop 안내 | `e2e_smoke_checklist_test.dart` |
| dart-define / CORS 템플릿 | `check_release_config.py` |

## 수동 (실서버 · RunPod)

외부 GPU가 필요하므로 CI에서 강제하지 않는다.

- [ ] RunPod 콘솔에서 Pod **Start** → 1~3분 대기
- [ ] 앱 설정 → **상태 새로고침** → AI 연결 **가능**
- [ ] 홈 배너의 AI 불가 경고가 사라짐
- [ ] 로그인 후 경험 1건 저장·상세·삭제
- [ ] 챗봇에 짧은 요청 → 응답 스트림 수신
- [ ] RunPod **Stop** → 설정에서 AI 연결 **불가 · Start 필요** / 홈 배너·가이드 복귀
- [ ] Railway `/health` 는 여전히 `status=ok`, `ollamaReachable=false`

참고: [`backend/deploy/ON_DEMAND_RUNPOD.md`](../backend/deploy/ON_DEMAND_RUNPOD.md) · [`RELEASE_CHECKLIST.md`](./RELEASE_CHECKLIST.md)
