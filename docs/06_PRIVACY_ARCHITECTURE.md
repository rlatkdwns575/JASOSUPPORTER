# 프라이버시·AI 아키텍처

경력 원본은 앱이 붙는 API의 DB가 기준입니다. 코칭은 사용자가 입력하고 고른 Experience와 지원 기록만 사용합니다.

## 생성

```text
Flutter (Windows)
  → POST /chat/prompt     FastAPI가 선택 경험과 지원 기록으로 프롬프트를 만든다
  → 이 PC Ollama          qwen3.8:27b
  → POST /chat/tool       모델이 멈추면 저장된 사실을 다시 읽는다
```

`jaso-coach`는 코치 이름입니다. ART 과제는 경험 정리, 자소서, 면접, 채용·지원입니다. `jaso-balance`, `jaso-evidence`, `jaso-insight`, `jaso-scan`은 같은 모델 위의 출력 형식입니다. 모델 파일은 이 저장소와 실행 파일에 넣지 않습니다. 기본 모델이 없으면 다른 모델로 생성하지 않습니다.

Windows 코칭은 RunPod나 Railway의 Ollama를 사용하지 않습니다.

## 저장

| 실행 | 데이터 |
|------|--------|
| `flutter run -d windows` | 이 PC의 FastAPI, SQLite |
| Railway `API_BASE_URL` | 계정과 경력 문서. PostgreSQL |

자소서 전문은 벡터 인덱스에 올리지 않습니다. 인덱스를 쓸 때는 Experience id만 찾고, 본문은 DB에서 다시 읽습니다.

로그인 JWT는 OS 보안 저장소에 둡니다. 그 플러그인을 쓸 수 없으면 SharedPreferences로 남깁니다. API 키는 서버 `.env`만 사용합니다.

## 모델

이 PC Ollama에 `qwen3.8:27b`를 둡니다. 작업 과제는 화면이 고르고, 네 출력 형식은 프롬프트로 나눕니다.

## 헬스

`GET /health`는 API가 살아 있는지를 봅니다. `ollamaReachable`은 그 API 프로세스가 보는 Ollama입니다. Windows 앱의 코칭 가능 여부와 항상 같지는 않습니다. 앱은 이 PC의 `http://127.0.0.1:11434`를 따로 확인합니다.

## 금지

`docs/05_AI_POLICY.md`. 없는 경험·수치·기업명을 만들지 않습니다.
