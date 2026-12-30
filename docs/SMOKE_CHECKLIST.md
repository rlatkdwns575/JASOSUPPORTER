# 스모크 체크리스트

로그인, 경험 저장, 채팅 프롬프트, Windows 코칭을 이 PC에서 확인합니다.

## 자동

```bash
python scripts/run_smoke.py
```

이 명령은 `scripts/check_release_config.py`로 dart-define과 릴리즈 설정만 확인합니다.

## 수동 (이 PC)

- [ ] `backend`에서 API가 `127.0.0.1:8000`에 떠 있고 `/health`가 200이다.
- [ ] `flutter run -d windows`로 로그인·경험 1건 저장·삭제가 된다.
- [ ] 코칭을 보내면 `POST /chat/prompt` 뒤 이 PC Ollama로 생성한다.
- [ ] 기본 모델이 없으면, 다른 모델로 대신 생성하지 않고 그 사실을 알린다.
- [ ] 채팅에서 `jaso-balance`, `jaso-evidence`, `jaso-insight`, `jaso-scan`을 고르면 같은 기본 모델에 그 출력 형식만 붙인다.
- [ ] `/jobs`와 `/applications`에서 코치가 저장된 지원 기록만 읽는다.
- [ ] 모델이 `[lookup_experience]` 또는 `[lookup_application]`을 쓰면 `POST /chat/tool`로 저장된 사실을 읽고 생성을 이어 간다.
- [ ] 생성이 끝나면 `POST /chat/ground`가 선택 경험과 지원 기록에 없는 숫자·역할·성과·도구를 `(미입력)`으로 두거나 확인 질문으로 돌린다.

Railway URL로 실행한 경우에는 로그인과 경력 저장만 확인하고, 코칭 모델은 그 서버에 있다고 보지 않습니다.
