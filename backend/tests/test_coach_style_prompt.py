"""작성 관점 블록. 사실 정책은 관점과 별도로 남는다."""

from app.models import ChatMessageIn
from app.services.prompt_builder import AI_POLICY, build_chat_prompt


def _prompt(style: str) -> str:
    return build_chat_prompt(
        mode="masterResume",
        messages=[ChatMessageIn(role="user", text="초안을 써 주세요")],
        attachment_text="",
        target_job="백엔드",
        binary_file_names=[],
        experience_context="",
        coach_style=style,
    )


def test_evidence_style_keeps_fact_policy() -> None:
    prompt = _prompt("jaso-evidence")
    assert "[작성 관점: 사실·수치]" in prompt
    assert "(미입력)" in prompt
    assert AI_POLICY in prompt
    policy_at = prompt.index("[AI 사실성 정책]")
    style_at = prompt.index("[작성 관점: 사실·수치]")
    assert policy_at < style_at


def test_scan_style_asks_for_outline() -> None:
    prompt = _prompt("jaso-scan")
    assert "[작성 관점: 독해·개조]" in prompt
    assert "개조식" in prompt


def test_prompt_locks_korean_before_the_role() -> None:
    prompt = _prompt("jaso-balance")
    assert prompt.startswith("[언어]")
    assert "중국어" in prompt
    assert prompt.index("[언어]") < prompt.index("[시스템 역할 및 형식 규칙]")


def test_unknown_style_matches_balance() -> None:
    balance = _prompt("jaso-balance")
    assert _prompt("") == balance
    assert _prompt("not-a-style") == balance
    assert "[작성 관점: 균형]" in balance
