# 00. Project Brief

## Product Name

JasoSupporter. Package name `jasosupporter`. Window title **JasoSupporter**.

## One-Line Summary

Windows-only workspace where a job seeker structures experiences once and reuses them in master essays, interview answers, and application records.

## Product Positioning

This is not a ghostwriting app and not a portfolio generator. Experience cards are the source. Coaching only uses facts the user entered.

```text
Experience
→ MasterEssay / EssayVersion
→ InterviewAnswer
→ ApplicationRecord
```

Coaching runs on this PC. FastAPI builds the prompt and stores the records. The Windows app calls one frozen Ollama model, `qwen3.8:27b`.

`jaso-coach` is the coach name. The work screen chooses the ART program: experience, essay, interview, or jobs and applications.

These four names are output formats on that same model:

- `jaso-balance`
- `jaso-evidence`
- `jaso-insight`
- `jaso-scan`

If the model asks for `[lookup_experience]` or `[lookup_application]`, the app reads the stored facts and resumes generation. A missing base model is not replaced with another model.

## Current App

- Experience and spec hub
- Master essay Q1–Q6
- Interview prep
- Application records
- Chat-first shell: nav, work area, coach panel
- TXT / PDF / simple DOCX export
- PDF and image attachments
- Korean UI

## Out of Scope

- Android, iOS, Linux, macOS, and web clients
- Packaging the model inside the app
- Portfolio outline or visual generation
- Long-form project or README auto-writing
- Invented companies, metrics, roles, or experiences

## Direction

1. Capture an experience once.
2. Reuse its id in essays, interviews, and applications.
3. Keep coaching on the user's facts.
4. Save outputs as versions linked to those ids.
