# 04. UI/UX Guide

Windows desktop, Korean UI, ProductSans. The shell is three regions that do not overlap:

1. Left navigation, 240px
2. Center work area
3. Right coach panel, 360px, on work screens

Settings has no coach panel. Frame reference is 1440×1024. The window minimum is 1280×800.

## Navigation

홈 · 경험 정리 · 마스터 자소서 · 면접 대비 · 지원 관리 · 설정

## Color and Shape

Tokens live in `lib/core/theme/app_colors.dart`.

| Role | Hex |
|------|-----|
| Scaffold | `#F7F9FC` |
| Surface | `#FFFFFF` |
| Text | `#101828` |
| Muted | `#364153` |
| Outline | `#E5E7EB` |
| Primary | `#1D74F8` |
| Selected background | `#E8F1FE` |
| Selected text | `#1D4ED8` |

Cards use radius 16. Buttons and nav items use radius 12. Outline is 1px. Experience, essay, interview, and application icons stay in the same ink. Only the selected item uses the blue.

## Experience

Guide the user from a short form to a reusable card: situation, task, action, result, and what they learned. Optional groups start collapsed. Empty categories do not require the user to type `없음`.

## Master Essay

The page is a document, not a dashboard. The job picker is wrap chips. Question text and the answer area stay visually separate. Q1 length hint is `600~700자`.

## Coach Panel

Each work screen shows a mode label, the thread, quick-action chips, and an input. Results can be saved onto an experience card, applied to an essay, stored as a new version, or turned into interview questions.

The coach panel keeps four output-format chips: `jaso-balance`, `jaso-evidence`, `jaso-insight`, and `jaso-scan`. Choosing one does not download a public model. Generation stays on `qwen3.8:27b`. If that model is absent, say so. Do not offer a substitute model.

## Export

Label the source: experience summary, essay version, interview answer, or application record.
