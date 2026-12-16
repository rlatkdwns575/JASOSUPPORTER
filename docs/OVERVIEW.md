# JasoSupporter 프로젝트 개요

## 한 줄 요약

사실 기반 Experience → 마스터 자소서 · 면접 · 지원 기록을 **Ollama `jaso-coach`**(FastAPI)로 돕는 Flutter 앱과, 그 모델을 만드는 ML 레포.

## 레포 역할

| 레포 | 역할 |
|------|------|
| `JASOSUPPORTER` | 제품 UI/API. JWT·CRUD·RAG·SSE 채팅 |
| `jasosupporter-ml` | Gold 합성, QLoRA 학습, `ollama create jaso-coach` |

## 핵심 데이터 흐름

```text
Experience
→ MasterEssay / EssayVersion
→ InterviewAnswer
→ ApplicationRecord
```

포트폴리오 개요/시각물은 제품 비범위.

## 제품 원칙

- Experience ≠ 자소서 초안 (사실만)
- AI는 사용자가 입력·선택한 Experience만 근거로 답한다
- 클라우드 생성 LLM(Gemini 등)은 제품 경로에서 사용하지 않음
- Chat-first: 좌측 내비 · 중앙 작업 · 우측 AI 패널
- Windows 로컬 코칭 모델은 `qwen3.8:27b`입니다. 메모리 32GB 이상 또는 외장 GPU VRAM 16GB 이상을 권장하고, 내장 그래픽은 발열과 끊김이 큽니다.

## 관련 문서

- `00_PROJECT_BRIEF.md` ~ `06_PRIVACY_ARCHITECTURE.md`
- `RELEASE_CHECKLIST.md`, `SMOKE_CHECKLIST.md`
