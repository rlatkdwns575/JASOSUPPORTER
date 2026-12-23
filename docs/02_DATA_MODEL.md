# 02. Data Model

UI and prompts read and write these models. Do not rename the fields.

## Experience

Required fields:

- `id`
- `title`
- `type`
- `period`
- `organization`
- `role`
- `situation`
- `task`
- `action`
- `result`
- `learned`
- `techStacks`
- `competencyTags`
- `evidenceLinks`
- `createdAt`
- `updatedAt`

`role` is the user's role in that experience. It is not an account role.

## SpecItem

Certificates, language scores, school, GPA, and other non-experience specs.

## MasterEssay

One essay question. `usedExperienceIds` is the product name. The stored field is `linkedExperienceIds`, exposed through the `usedExperienceIds` getter.

Also stored: `id`, `questionId`, `questionText`, `targetJob`, `currentVersionId`, `createdAt`, `updatedAt`.

## EssayVersion

A saved draft or revision of a `MasterEssay`.

## InterviewAnswer

Interview Q&A linked with `experienceIds`.

## ApplicationRecord

One company application. Product names `usedExperienceIds` and `usedEssayIds` are getters over `linkedExperienceIds` and `submittedEssayVersionIds`.

Also stored: `id`, `companyName`, `position`, `status`, `jobPostingUrl`, `deadline`, `notes`, `linkedInterviewAnswerIds`, `createdAt`, `updatedAt`.

## ChatMessage / ChatRoom

Mode-scoped chat stored through the API. Chat text is not the source of truth for an experience or an essay.

## Removed

`PortfolioProject` and portfolio outlines are out of the product. Do not add them back.

## Relationships

```text
Experience
→ MasterEssay / EssayVersion
→ InterviewAnswer
→ ApplicationRecord
```

AI output is saved as a version or a linked artifact. The original experience stays the fact source.

Local development stores these records in SQLite. A Railway deployment stores accounts and career documents in PostgreSQL. The vector index, when used, stores Experience ids only. Full essays are not vector-indexed.
