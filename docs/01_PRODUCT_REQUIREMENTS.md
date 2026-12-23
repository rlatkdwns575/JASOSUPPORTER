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
- `jobApplication`: organize saved application records and pasted posting text.
- Application tracker and job postings.
- Settings. No coach panel on Settings.

## Coaching

The coach panel calls this PC's Ollama at `http://127.0.0.1:11434`.

The generation model is `qwen3.8:27b`. The work screen chooses the ART program. The chat panel selects an output format: `jaso-balance`, `jaso-evidence`, `jaso-insight`, or `jaso-scan`. Those names are not separate weight files.

FastAPI `POST /chat/prompt` builds the prompt from selected experiences and, on the jobs and applications screens, saved application records. `POST /chat/tool` reads stored facts when generation pauses on `[lookup_experience]` or `[lookup_application]`. Generation stays on this PC. If the base model is missing, the app stops and does not call another model.

A bare `flutter run` talks to the local API (`http://localhost:8000`, SQLite). A Railway build is a separate `API_BASE_URL` for accounts and career records. Railway does not host the coaching model.

## Out of Scope

- Portfolio mode, portfolio visuals, Figma MCP frames
- Long-form project or README generation
- Social login until provider credentials exist
- Putting GGUF or QLoRA files in the app
- RunPod as the Windows coaching path
