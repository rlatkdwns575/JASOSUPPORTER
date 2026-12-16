# 04. UI/UX Guide

## Design Direction

JasoSupporter should feel practical, calm, and trustworthy. Preserve ProductSans and a low-chroma steel-blue / indigo palette with linear (2–6px) corners.

## Color Direction

Use shared tokens in `lib/core/theme/app_colors.dart` (Notion steel blue + Linear indigo, light reinterpretation).

| Role | Hex |
|------|-----|
| Scaffold | `#F5F7FB` |
| Surface | `#FFFFFF` |
| Text / Muted | `#1E293B` / `#64748B` |
| Primary / Experience | `#2F6BBE` / tint `#EAF1FA` |
| Master essay | `#5A63C7` / tint `#EEF0FB` |
| Interview / AI | `#6B5F9A` / tint `#F1EFF7` |
| Applications | `#A67C3D` / tint `#F7F1E6` |

Prefer 1px outline over soft card shadows. Card / chip radius: 2–6.

## Language

Keep UI text in Korean by default.

Tone:

- Clear
- Practical
- Employment-oriented
- Not exaggerated

## Experience-Centered UX

The app should guide users from raw inputs to reusable cards:

1. Add an experience.
2. Structure it into STAR fields.
3. Tag competencies and evidence.
4. Reuse it in essays, interviews, and applications.

## Form Behavior

- Optional sections should start collapsed or empty with an add button.
- Repeated items such as certificates, club activities, contests, internships, projects, and training should support multiple entries.
- Empty categories should not force users to type `없음`.

## Master Essay UX

- Set **지원 희망 직무** once; afterward show a read-only summary at the top with an edit action.
- Question tabs stay focused on draft / version / experience selection.

## AI Action UX

AI actions should make it clear what will happen:

- Organize into a table
- Build STAR structure
- Draft essay from selected experiences
- Prepare interview answer

AI output should be easy to apply back to a structured artifact, not only copied from chat.

## Layout Guidance

Chat-first shell: left nav (240) · center work · right AI panel (360).

- Keep split-pane behavior for productivity.
- Avoid overlay panels that block writing.
- Prefer side panels for tips and references.
- Keep chat visible as a support area, not the only workspace.

## Export UX

Exports should clearly indicate source:

- Experience summary
- Master essay version
- Interview answer
- Application record
