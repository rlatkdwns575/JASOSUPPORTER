"""지원 기록 컨텍스트. 저장된 필드만 읽고 없는 값은 (미입력)으로 둔다."""

from .. import store
from ..security import fence_untrusted


def _fact(value: object) -> str:
    text = str(value or "").strip()
    if not text:
        return "(미입력)"
    return fence_untrusted(text)


def _id_list(value: object) -> str:
    if not isinstance(value, list) or not value:
        return "(미입력)"
    items = [fence_untrusted(str(item).strip()) for item in value if str(item).strip()]
    if not items:
        return "(미입력)"
    return ", ".join(items)


def _deadline(value: object) -> str:
    if value is None:
        return "(미입력)"
    text = str(value).strip()
    if not text:
        return "(미입력)"
    return fence_untrusted(text)


def _application_facts(doc: dict) -> str:
    lines = [
        f"- id: {_fact(doc.get('id'))}",
        f"  회사: {_fact(doc.get('companyName'))}",
        f"  직무: {_fact(doc.get('position'))}",
        f"  상태: {_fact(doc.get('status'))}",
        f"  공고 링크: {_fact(doc.get('jobPostingUrl'))}",
        f"  마감: {_deadline(doc.get('deadline'))}",
        f"  메모: {_fact(doc.get('notes'))}",
        f"  연결 경험: {_id_list(doc.get('linkedExperienceIds'))}",
        f"  연결 자소서: {_id_list(doc.get('submittedEssayVersionIds'))}",
        f"  연결 면접: {_id_list(doc.get('linkedInterviewAnswerIds'))}",
    ]
    return "\n".join(lines)


def build_application_context(*, user_id: str) -> str:
    docs = store.list_docs(store.KIND_APPLICATION, user_id)
    if not docs:
        return ""
    docs.sort(key=lambda doc: str(doc.get("updatedAt") or ""), reverse=True)
    facts = [_application_facts(doc) for doc in docs]
    return "[저장된 지원 기록 — 사실만 인용할 것]\n" + "\n".join(facts)


_COACH_REQUEST_MARKERS = (
    "정리해 주세요",
    "정리해줘",
    "골라 주세요",
    "골라줘",
    "질문해 주세요",
    "질문해줘",
    "만들어 주세요",
    "만들어줘",
)
_POSTING_MARKERS = (
    "자격요건",
    "자격 요건",
    "담당업무",
    "담당 업무",
    "주요업무",
    "주요 업무",
    "우대사항",
    "우대 사항",
    "지원자격",
    "지원 자격",
    "모집부문",
    "모집 부문",
    "모집요강",
    "채용공고",
    "전형절차",
    "전형 절차",
    "근무지",
    "접수기간",
    "접수 기간",
    "마감일",
    "지원 마감",
    "Job Description",
    "Qualifications",
    "Responsibilities",
)


def _candidate_paste(text: str) -> str:
    raw = (text or "").strip()
    if "[추가 요청]" in raw:
        raw = raw.split("[추가 요청]", 1)[1].strip()
    return raw


def looks_like_pasted_posting(text: str) -> bool:
    """채팅 요청문이 아니라 사용자가 붙인 공고 문장인지 본다."""
    raw = _candidate_paste(text)
    if len(raw) < 40:
        return False
    if not any(marker in raw for marker in _POSTING_MARKERS):
        return False
    lines = [line.strip() for line in raw.splitlines() if line.strip()]
    if any(marker in raw for marker in _COACH_REQUEST_MARKERS) and len(lines) <= 2:
        return False
    return True


def pasted_posting_from_messages(messages: list) -> str:
    chunks: list[str] = []
    for message in messages:
        role = getattr(message, "role", None)
        text = getattr(message, "text", None)
        if isinstance(message, dict):
            role = message.get("role", role)
            text = message.get("text", text)
        if role != "user":
            continue
        candidate = _candidate_paste(str(text or ""))
        if looks_like_pasted_posting(candidate):
            chunks.append(candidate)
    return "\n\n".join(chunks)


def lookup_application(*, user_id: str, pasted_text: str = "", messages: list | None = None) -> str:
    """도구 lookup_application. 저장된 지원 기록과 사용자가 붙인 문장만 읽는다."""
    blocks: list[str] = []
    context = build_application_context(user_id=user_id)
    if context:
        blocks.append(context)
    pasted = pasted_posting_from_messages(messages or [])
    if not pasted:
        pasted = pasted_text if looks_like_pasted_posting(pasted_text) else ""
    pasted = (pasted or "").strip()
    if pasted:
        blocks.append("[사용자가 붙인 공고 문장 — 사실만 인용할 것]\n" + fence_untrusted(pasted))
    if not blocks:
        return "저장된 지원 기록이 없습니다. 없는 회사·마감·자격요건은 질문한다."
    return "\n\n".join(blocks)
