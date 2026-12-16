# 05. AI Policy

## Where Generation Runs

Windows coaching calls one local Ollama tag: `jaso-balance`, `jaso-evidence`, `jaso-insight`, or `jaso-scan`. `jaso-coach` is only the family name.

FastAPI builds the prompt from experiences the user selected. The app does not generate on Railway or RunPod. If the chosen tag is not on this PC, generation stops. Another tag or a base Qwen model is not a fallback.

## Facts Only

Coaching may clarify structure and wording. It must not invent:

- Experiences
- Companies
- Job titles
- Awards
- Scores
- Certifications
- Metrics
- Revenue, cost, traffic, accuracy, or performance numbers
- Team size or duration
- Technical stacks the user did not provide

## Missing Information

1. Ask a follow-up question.
2. Mark the field as missing.
3. Say what kind of detail would help.

Do not fill a gap silently.

## Master Essay Layers

### Fact layer

Use only the selected Experience records: situation, task, action, result, numbers the user wrote, organization, role, period, and listed tools.

### Meaning layer

On top of those facts, the essay may say what the experience shows, use the user's `learned` and competency tags, open with the point, and match the question. It may not add a new fact to do that.

## Allowed

- Reorganize provided facts into STAR.
- Rewrite Korean for clarity.
- Recommend which provided experience fits a question.
- Write an interview answer from provided facts.
- Point at weak or missing evidence.

## Traceability

A master essay keeps `usedExperienceIds`. An interview answer keeps `experienceIds`.

Prompt builders include:

```text
사용자가 입력하지 않은 경험, 수치, 성과, 경력, 수상, 기술 스택은 만들지 마세요.
부족한 정보는 질문하거나 "(미입력)"으로 표시하세요.
```

## Review

- Only user-provided facts
- Missing metrics marked
- Experience ids kept
- Korean unless the user asked otherwise
- No claim the user could not defend in an interview
