# 01. Product Requirements

## Product Goal

Help users build a reusable career content system from structured experiences.

## Primary Users

- Job seekers preparing Korean resumes, self-introduction essays, and interviews
- Early-career users who need to organize scattered experiences
- Users applying to multiple companies and reusing the same experience with different emphasis

## Core User Jobs

1. Enter experiences and specs in a structured way.
2. Turn experiences into STAR-based records.
3. Use selected experiences to draft master essays.
4. Prepare interview answers grounded in real experiences.
5. Track company-specific applications and submitted content.
6. Export outputs as TXT, PDF, or simple DOCX.

## Existing Modes To Preserve

- `experienceSpec`: structure raw experiences/specs.
- `masterResume`: write and improve Q1-Q6 master essay answers.
- `interview`: generate defensible interview Q&A from selected experiences.

## Out Of Scope

- `portfolio` mode / PortfolioProject cards
- Portfolio visual generation via Figma MCP
- Long-form project or README auto-generation

## Future Feature Areas

### Experience Cards

Each experience should become a persistent card with STAR fields, tags, evidence links, and reusable metadata.

### Master Essays

Master essays should reference one or more experience cards. AI should recommend relevant experiences before drafting.

### Interview Answers

Interview answers should be generated from selected experiences using STAR format, with concise and long-form variants.

### Application Records

Application records should track company, role, status, deadline, selected experiences, submitted essay versions, and notes.
