# 릴리즈 점검 체크리스트

Windows 빌드를 공유하기 전에 확인합니다.

```bash
python scripts/check_release_config.py
```

## 앱

- [ ] 대상은 Windows뿐입니다. Android·웹 빌드는 만들지 않습니다.
- [ ] 로그인·경력 API를 Railway로 보낼 때만 URL을 주입합니다.

```bash
flutter build windows --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
```

- [ ] 이 PC에서 개발할 때는 dart-define 없이 `flutter run -d windows`를 씁니다. API는 `http://localhost:8000`입니다.
- [ ] `assets/.env`는 배포물에 넣지 않습니다.

기준 URL: `https://jasosupporter-api-production.up.railway.app`

## API

- [ ] `JWT_SECRET` 32자 이상, `/health`의 `jwtSecretConfigured=true`
- [ ] 프로덕션 `AUTH_REQUIRED=true`
- [ ] Windows 앱은 브라우저가 아니라서 브라우저 CORS에 막히지 않습니다. API 템플릿의 `CORS_ORIGINS`는 서버 설정으로 남겨 둡니다.
- [ ] 계정과 경력 문서는 Railway PostgreSQL
- [ ] Windows 코칭용 가중치 4개는 Railway에 올리지 않습니다. 각 사용자 PC의 Ollama에 둡니다.

## 코칭

- [ ] 이 PC `ollama list`에 필요한 태그가 있습니다. `jaso-balance`, `jaso-evidence`, `jaso-insight`, `jaso-scan`
- [ ] 없는 태그는 다른 모델로 대신 생성하지 않습니다.

기능 스모크: [`SMOKE_CHECKLIST.md`](./SMOKE_CHECKLIST.md) · `python scripts/run_smoke.py`
