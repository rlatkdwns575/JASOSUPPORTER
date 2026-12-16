# JasoSupporter 프로젝트 개요

## 한 줄 요약

Windows 전용 앱입니다. 경험 카드를 마스터 자소서·면접·지원 기록으로 재사용하고, 코칭은 이 PC의 Ollama 가중치 4개 중 하나로 합니다.

## 레포 역할

| 레포 | 역할 |
|------|------|
| `JASOSUPPORTER` | Windows UI, FastAPI 프롬프트·저장·로그인 |
| `jasosupporter-ml` | QLoRA 학습. 끝난 뒤 이 PC Ollama에 태그 4개 등록 |

가중치 파일은 이 저장소에 두지 않습니다.

## 데이터 흐름

```text
Experience
→ MasterEssay / EssayVersion
→ InterviewAnswer
→ ApplicationRecord
```

포트폴리오 개요와 시각물은 제품 밖입니다.

## 코칭

묶음 이름은 `jaso-coach`입니다. Ollama 태그는 다음 네 개입니다.

- `jaso-balance`
- `jaso-evidence`
- `jaso-insight`
- `jaso-scan`

FastAPI는 고른 경험으로 프롬프트를 만듭니다. 생성은 `http://127.0.0.1:11434`입니다. 태그가 없으면 다른 모델로 대신하지 않습니다.

## 원칙

- Experience는 사실이고, 자소서 문장이 아닙니다.
- AI는 사용자가 입력·선택한 Experience만 사용합니다.
- 클라우드 생성 LLM은 제품 경로가 아닙니다.
- 화면은 좌측 내비, 중앙 작업, 우측 코칭 패널입니다. 설정에는 코칭 패널이 없습니다.

## 관련 문서

- `00_PROJECT_BRIEF.md` ~ `06_PRIVACY_ARCHITECTURE.md`
- `RELEASE_CHECKLIST.md`, `SMOKE_CHECKLIST.md`
