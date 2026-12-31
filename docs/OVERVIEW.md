# JasoSupporter 프로젝트 개요

## 한 줄 요약

Windows 전용 앱입니다. 경험 카드를 마스터 자소서·면접·지원 기록으로 재사용하고, 코칭은 이 PC의 Ollama 순정 모델 `qwen3.8:27b` 하나로 합니다. 생성이 끝나면 모든 출력 형식의 답을 `POST /chat/ground`가 선택 카드와 지원 기록에 대조합니다.

## 레포 역할

| 레포 | 역할 |
|------|------|
| `JASOSUPPORTER` | Windows UI, FastAPI 프롬프트·사실 조회·저장·로그인 |

모델 파일은 이 저장소에 두지 않습니다.

## 데이터 흐름

```text
Experience
→ MasterEssay / EssayVersion
→ InterviewAnswer
→ ApplicationRecord
```

포트폴리오 개요와 시각물은 제품 밖입니다.

## 코칭

코치 이름은 `jaso-coach`입니다. 생성 모델은 `qwen3.8:27b` 하나입니다.

ART 과제는 화면이 고릅니다.

- 경험 정리
- 마스터 자소서
- 면접 대비
- 채용 공고·지원 관리

출력 형식은 다음 네 개입니다.

- `jaso-balance`
- `jaso-evidence`
- `jaso-insight`
- `jaso-scan`

FastAPI는 고른 경험과 지원 기록으로 프롬프트를 만듭니다. 생성은 `http://127.0.0.1:11434`입니다. 모델이 `[lookup_experience]` 또는 `[lookup_application]`을 쓰면 앱이 저장된 사실을 읽고 생성을 이어 갑니다. 생성이 끝나면 `POST /chat/ground`가 선택 경험 ID와 지원 기록에 없는 숫자·역할·성과·도구를 `(미입력)`으로 두거나 확인 질문으로 돌립니다. 사용자 요청에만 있는 숫자는 사실로 두지 않습니다. 기본 모델이 없으면 다른 모델로 대신하지 않습니다.

## 원칙

- Experience는 사실이고, 자소서 문장이 아닙니다.
- AI는 사용자가 입력·선택한 Experience만 사용합니다.
- 클라우드 생성 LLM은 제품 경로가 아닙니다.
- 화면은 좌측 내비, 중앙 작업, 우측 코칭 패널입니다. 설정에는 코칭 패널이 없습니다.

## 관련 문서

- `00_PROJECT_BRIEF.md` ~ `06_PRIVACY_ARCHITECTURE.md`
- `RELEASE_CHECKLIST.md`, `SMOKE_CHECKLIST.md`
- 코치 답변 평가: `jasosupporter-ml`의 `docs/EVAL_BEFORE_AFTER.md`
