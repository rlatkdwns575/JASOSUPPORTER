"""경험 컨텍스트 구성.

벡터 DB 없이 로컬 store만 사용한다.
- selected_experience_ids: 사용자가 문항에 고른 경험(정확 주입)
- 미선택 시: 로컬 저장소의 최근 경험 top-k(폴백)
"""

from .. import store
from ..config import get_settings
from ..logging_config import get_logger
from ..models import Experience
from ..security import fence_untrusted

logger = get_logger(__name__)


def _fact(value: str) -> str:
    text = (value or "").strip()
    if not text:
        return "(미입력)"
    return fence_untrusted(text)


def _period(exp: Experience) -> str:
    start = (exp.period.start or "").strip()
    end = (exp.period.end or "").strip()
    if start and end:
        return f"{start} ~ {end}"
    if start:
        return start
    if end:
        return end
    return "(미입력)"


def _experience_facts(exp: Experience) -> str:
    lines = [
        f"- id: {fence_untrusted(exp.id)}",
        f"  제목: {_fact(exp.title)}",
        f"  유형: {_fact(exp.type)}",
        f"  기간: {_period(exp) if _period(exp) == '(미입력)' else fence_untrusted(_period(exp))}",
        f"  기관/소속: {_fact(exp.organization)}",
        f"  역할: {_fact(exp.role)}",
        f"  상황: {_fact(exp.situation)}",
        f"  과제: {_fact(exp.task)}",
        f"  행동: {_fact(exp.action)}",
        f"  성과: {_fact(exp.result)}",
        f"  배운 점: {_fact(exp.learned)}",
    ]
    if exp.tech_stacks:
        lines.append("  기술 스택: " + ", ".join(fence_untrusted(item) for item in exp.tech_stacks))
    else:
        lines.append("  기술 스택: (미입력)")
    if exp.competency_tags:
        lines.append("  역량: " + ", ".join(fence_untrusted(item) for item in exp.competency_tags))
    if exp.evidence_links:
        lines.append("  근거 링크: " + ", ".join(fence_untrusted(item) for item in exp.evidence_links))
    return "\n".join(lines)


def build_selected_experience_context(
    *,
    user_id: str,
    selected_experience_ids: list[str],
) -> str:
    """선택 경험만 주입한다."""
    if not selected_experience_ids:
        return ""
    selected_docs = store.get_many(store.KIND_EXPERIENCE, user_id, selected_experience_ids)
    if not selected_docs:
        return ""
    facts = [_experience_facts(Experience.model_validate(doc)) for doc in selected_docs]
    return "[선택한 Experience 카드 — 사실만 인용할 것]\n" + "\n".join(facts)


def build_experience_context(
    *,
    user_id: str,
    query: str,
    selected_experience_ids: list[str],
) -> str:
    """선택 경험 + (없을 때) 최근 경험 폴백."""
    _ = query  # 향후 로컬 키워드 필터용; 현재는 미사용
    settings = get_settings()
    blocks: list[str] = []
    used_ids: set[str] = set()

    if selected_experience_ids:
        selected_docs = store.get_many(store.KIND_EXPERIENCE, user_id, selected_experience_ids)
        if selected_docs:
            facts = [_experience_facts(Experience.model_validate(doc)) for doc in selected_docs]
            used_ids.update(str(doc.get("id")) for doc in selected_docs)
            blocks.append("[선택한 Experience 카드 — 사실만 인용할 것]\n" + "\n".join(facts))

    retrieved: list[str] = []
    if not blocks:
        logger.info("rag local recent fallback user_id=%s", user_id)
        all_docs = store.list_docs(store.KIND_EXPERIENCE, user_id)
        all_docs.sort(key=lambda d: str(d.get("updatedAt") or ""), reverse=True)
        for doc in all_docs:
            exp_id = str(doc.get("id"))
            if exp_id in used_ids:
                continue
            used_ids.add(exp_id)
            retrieved.append(_experience_facts(Experience.model_validate(doc)))
            if len(retrieved) >= settings.rag_top_k:
                break

    if retrieved:
        blocks.append("[최근 경험 — 사실만 인용할 것]\n" + "\n".join(retrieved))

    return "\n\n".join(blocks).strip()


def lookup_experience(
    *,
    user_id: str,
    selected_experience_ids: list[str],
    query: str = "",
) -> str:
    """도구 lookup_experience. 선택 카드가 있으면 그 사실만, 없으면 최근 경험을 읽는다."""
    context = build_experience_context(
        user_id=user_id,
        query=query,
        selected_experience_ids=selected_experience_ids,
    )
    if not context:
        return "선택한 경험 카드가 없습니다. 없는 사실은 질문한다."
    return context
