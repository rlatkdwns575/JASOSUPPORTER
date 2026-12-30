"""선택 경험 ID와 지원 기록만으로 코치 답을 근거 검증한다.

사용자 요청에만 있는 숫자·역할·성과·도구는 허용하지 않는다.
"""

from __future__ import annotations

import re

from . import application_context, prompt_builder, rag

_NUMBER = re.compile(r"\d+(?:[.,]\d+)?%?")
_ENUM = re.compile(r"(?m)^\s*\d+\.\s+")
_COUNT_LINE = re.compile(r"\(공백 포함 \d+자\.[^)]*\)")
_LENGTH_RANGE = re.compile(r"\d+\s*~\s*\d+\s*자")
_CLAIM = re.compile(
    r"(역할|성과|결과|도구|기술(?: 스택)?)\s*(?:은|는|:|：)\s*([^\n]+)",
)


def _normalize_number(value: str) -> str:
    return value.replace(",", "").replace("%", "")


def _protected_spans(text: str) -> list[tuple[int, int]]:
    spans: list[tuple[int, int]] = []
    for pattern in (_ENUM, _COUNT_LINE, _LENGTH_RANGE):
        spans.extend((match.start(), match.end()) for match in pattern.finditer(text))
    return spans


def _in_spans(index: int, spans: list[tuple[int, int]]) -> bool:
    return any(start <= index < end for start, end in spans)


def allowed_numbers(text: str) -> set[str]:
    cleaned = _COUNT_LINE.sub("", text)
    cleaned = _LENGTH_RANGE.sub("", cleaned)
    cleaned = _ENUM.sub("", cleaned)
    found = {_normalize_number(match.group(0)) for match in _NUMBER.finditer(cleaned)}
    allowed = set(found)
    for token in found:
        if "." not in token:
            continue
        whole, fraction = token.split(".", 1)
        allowed.add(whole)
        allowed.add(fraction)
        if fraction.isdigit():
            allowed.add(str(int(fraction)))
    return allowed


def sanitize_numbers(answer: str, allowed_text: str) -> tuple[str, bool]:
    allowed = allowed_numbers(allowed_text)
    spans = _protected_spans(answer)
    changed = False

    def replace(match: re.Match[str]) -> str:
        nonlocal changed
        if _in_spans(match.start(), spans):
            return match.group(0)
        raw = match.group(0)
        if _normalize_number(raw) in allowed:
            return raw
        changed = True
        return "(미입력)"

    return _NUMBER.sub(replace, answer), changed


def _claim_allowed(claim: str, allowed_text: str) -> bool:
    cleaned = " ".join(claim.split()).strip(" .")
    if not cleaned or cleaned == "(미입력)":
        return True
    haystack = " ".join(allowed_text.split())
    if cleaned in haystack:
        return True
    parts = [part.strip() for part in re.split(r"[,/]| 및 | 그리고 ", cleaned) if part.strip()]
    return bool(parts) and all(part in haystack for part in parts)


def _topic_particle(label: str) -> str:
    last = label.strip()[-1]
    code = ord(last)
    if 0xAC00 <= code <= 0xD7A3 and (code - 0xAC00) % 28:
        return "은"
    return "는"


def sanitize_claims(answer: str, allowed_text: str) -> tuple[str, list[str]]:
    questions: list[str] = []

    def replace(match: re.Match[str]) -> str:
        label = match.group(1)
        claim = match.group(2).strip()
        if _claim_allowed(claim, allowed_text):
            return match.group(0)
        question = (
            f"{label}{_topic_particle(label)} 선택한 카드나 지원 기록에 없습니다. "
            "저장된 사실만 알려 주세요."
        )
        if question not in questions:
            questions.append(question)
        return f"{label}: (미입력)"

    return _CLAIM.sub(replace, answer), questions


def build_allowed_text(
    *,
    user_id: str,
    mode: str,
    messages: list,
    selected_experience_ids: list[str],
    tool_results: list[str] | None = None,
    attachment_text: str = "",
) -> str:
    """허용 출처. 사용자 요청 문장은 넣지 않고, 붙인 공고만 예외로 둔다."""
    blocks: list[str] = []
    if selected_experience_ids:
        context = rag.build_selected_experience_context(
            user_id=user_id,
            selected_experience_ids=selected_experience_ids,
        )
    else:
        context = rag.build_experience_context(
            user_id=user_id,
            query="",
            selected_experience_ids=[],
        )
    if context:
        blocks.append(context)
    coach_mode = prompt_builder.coach_mode_key(mode)
    if coach_mode == "jobApplication":
        application_block = application_context.build_application_context(user_id=user_id)
        if application_block:
            blocks.append(application_block)
        pasted = application_context.pasted_posting_from_messages(messages)
        if pasted:
            blocks.append("[사용자가 붙인 공고 문장 — 사실만 인용할 것]\n" + pasted)
        attachment = (attachment_text or "").strip()
        if attachment and application_context.looks_like_pasted_posting(attachment):
            blocks.append("[사용자가 붙인 공고 문장 — 사실만 인용할 것]\n" + attachment)
    for result in tool_results or []:
        text = str(result or "").strip()
        if text:
            blocks.append(text)
    return "\n\n".join(blocks)


def ground_coach_answer(answer: str, allowed_text: str) -> dict[str, object]:
    numbered, number_changed = sanitize_numbers(answer, allowed_text)
    claimed, questions = sanitize_claims(numbered, allowed_text)
    if number_changed:
        note = "카드와 지원 기록에 없는 숫자는 (미입력)으로 두었습니다. 확인된 값만 알려 주세요."
        if note not in questions:
            questions.append(note)
    grounded = claimed
    if questions:
        grounded = claimed.rstrip() + "\n\n확인이 필요합니다.\n" + "\n".join(
            f"{index}. {question}" for index, question in enumerate(questions, 1)
        )
    return {
        "answer": grounded,
        "changed": grounded != answer,
        "questions": questions,
    }
