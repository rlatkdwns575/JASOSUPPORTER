# 01. Product Requirements

## Product Goal

Help a user keep one structured experience and reuse it across essays, interviews, and applications.

## Primary Users

- People preparing Korean self-introduction essays and interviews
- People who need to organize scattered experiences
- People applying to more than one company with the same facts and a different emphasis

## Platform

Windows desktop only. `flutter run -d windows`. Other Flutter platform folders are not part of the product.

## Core Jobs

1. Enter experiences and specs.
2. Keep them as STAR-like records.
3. Draft master-essay answers from selected experiences.
4. Prepare interview answers from those same experiences.
5. Track each application and the essays and experiences it used.
6. Export TXT, PDF, or simple DOCX.

## Modes

- `experienceSpec`: structure experiences and specs.
- `masterResume`: Q1–Q6 master essay.
- `interview`: interview questions and answers from selected experiences.
- Application tracker.
- Settings. No coach panel on Settings.

## Coaching

The coach panel calls this PC's Ollama at `http://127.0.0.1:11434`.

The selectable tags are `jaso-balance`, `jaso-evidence`, `jaso-insight`, and `jaso-scan`. Training happens in the sibling repo `jasosupporter-ml`. After training, register those tags on this PC. Do not copy the weight files into this repo.

FastAPI `POST /chat/prompt` builds the prompt from selected experiences. Generation stays on this PC. If the selected tag is missing, the app stops and does not call another model.

A bare `flutter run` talks to the local API (`http://localhost:8000`, SQLite). A Railway build is a separate `API_BASE_URL` for accounts and career records. Railway does not host these four weights.

## Out of Scope

- Portfolio mode, portfolio visuals, Figma MCP frames
- Long-form project or README generation
- Social login until provider credentials exist
- Putting GGUF or QLoRA files in the app
- RunPod as the Windows coaching path
