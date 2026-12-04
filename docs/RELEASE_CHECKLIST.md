# 릴리즈 점검 체크리스트

배포·스토어/공유 빌드 전에 아래를 확인한다. 정적 검증:

```bash
python scripts/check_release_config.py
```

## Flutter `dart-define`

- [ ] 릴리즈 빌드에 API URL을 주입한다.
  ```bash
  flutter build apk --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
  flutter build windows --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
  flutter build web --dart-define=API_BASE_URL=https://jasosupporter-api-production.up.railway.app
  ```
- [ ] Cursor/VS Code에서는 **JasoSupporter (Railway release)** 런치 구성을 사용한다.
- [ ] 앱 설정 → **API 출처** 가 `dart-define` 인지 확인한다.
- [ ] 릴리즈인데 API가 `localhost`이면 배너/설정 경고를 보고 재빌드한다.
- [ ] `assets/.env`에만 의존한 릴리즈 배포는 피한다(기기마다 파일이 없을 수 있음).

기준 URL: `https://jasosupporter-api-production.up.railway.app`  
(`AppConfig.productionApiBaseUrl` · `.vscode/launch.json` 과 동일해야 함)

## CORS allowlist

| 클라이언트 | `CORS_ORIGINS` |
|------------|----------------|
| Windows / 모바일 네이티브 | `*` 허용 가능 (브라우저 CORS 미적용) |
| Flutter Web | 실제 origin만 쉼표로 나열 (`*` 금지 권장) |

- [ ] Railway Variables의 `CORS_ORIGINS`를 클라이언트 형태에 맞게 둔다.
- [ ] `AUTH_REQUIRED=true` + Web이면 origin allowlist를 쓴다.
- [ ] 앱 설정 → **CORS** 행이 `전체 허용(*)`이면 Web 배포 전 제한 여부를 재검토한다.
- [ ] `/health` 의 `corsOpen` 필드로도 확인 가능.

## 같이 볼 항목

- [ ] `JWT_SECRET` 32자+ / `jwtSecretConfigured=true`
- [ ] `AUTH_REQUIRED=true` (프로덕션)
- [ ] RunPod Start → AI 연결 가능 → 사용 후 Stop

상세 배포: [`backend/DEPLOY.md`](../backend/DEPLOY.md)  
기능 스모크: [`SMOKE_CHECKLIST.md`](./SMOKE_CHECKLIST.md) · `python scripts/run_smoke.py`
