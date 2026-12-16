# E2E 스모크 체크리스트

로그인, 경험 저장, 프롬프트 API, Windows 코칭을 확인합니다.

## 자동

```bash
python scripts/run_smoke.py
```

또는:

```bash
python scripts/check_release_config.py
cd backend && python -m pytest -q tests/test_e2e_smoke.py
cd backend && python smoke_test.py
flutter test test/e2e_smoke_checklist_test.dart
```

| 항목 | 자동화 |
|------|--------|
| `/health` | `test_e2e_smoke.py` |
| 회원가입·로그인·`/auth/me` | `test_e2e_smoke.py` |
| 경험 저장·조회·삭제 | `test_e2e_smoke.py` |
| 채팅 SSE 형태 | `test_e2e_smoke.py` |
| dart-define / 릴리즈 설정 | `check_release_config.py` |
| 홈 배너가 이 PC Ollama를 안내 | `e2e_smoke_checklist_test.dart` |

## 수동 (이 PC)

- [ ] `backend`에서 API가 `127.0.0.1:8000`에 떠 있고 `/health`가 200이다.
- [ ] `flutter run -d windows`로 로그인·경험 1건 저장·삭제가 된다.
- [ ] 코칭을 보내면 `POST /chat/prompt` 뒤 이 PC Ollama로 생성한다.
- [ ] `ollama list`에 고른 태그가 없으면, 다른 모델로 대신 생성하지 않고 그 사실을 알린다.
- [ ] 태그가 있으면 `jaso-balance`, `jaso-evidence`, `jaso-insight`, `jaso-scan` 중 고른 하나만 호출한다.

Railway URL로 실행한 경우에는 로그인과 경력 저장만 확인하고, 코칭 가중치는 그 서버에 있다고 보지 않습니다.
