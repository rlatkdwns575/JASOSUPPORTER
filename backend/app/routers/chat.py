"""채팅 엔드포인트. 시스템 프롬프트 + 경험 컨텍스트 → Ollama SSE."""

import base64
import json
from typing import Iterator

from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import StreamingResponse

from ..config import get_settings
from ..deps import get_user_id
from ..models import (
    ChatGroundRequest,
    ChatGroundResponse,
    ChatMessageIn,
    ChatPromptResponse,
    ChatRequest,
    ChatToolRequest,
    ChatToolResponse,
    CoachMessage,
)
from ..services import application_context, fact_grounding, prompt_builder, rag
from ..services.llm.router import resolve_provider_for_request
from ..services.prompt_sanitizer import sanitize_experience_context, sanitize_prompt

router = APIRouter(tags=["chat"])


def _decode_attachments(request: ChatRequest) -> list[dict]:
    decoded: list[dict] = []
    for attachment in request.attachments:
        if not attachment.data_base64:
            continue
        try:
            raw = base64.b64decode(attachment.data_base64)
        except Exception:
            continue
        if len(raw) > 1_500_000:
            raise HTTPException(status_code=413, detail="첨부가 너무 큽니다.")
        decoded.append({"mime_type": attachment.mime_type or "application/octet-stream", "data": raw})
    return decoded


def _latest_user_text(messages: list[ChatMessageIn]) -> str:
    for message in reversed(messages):
        if message.role == "user" and message.text.strip():
            return message.text.strip()
    return ""


def _sse_from_chunks(chunks: Iterator[str]) -> Iterator[bytes]:
    for chunk in chunks:
        if not chunk:
            continue
        payload = json.dumps({"t": chunk}, ensure_ascii=False)
        yield f"data: {payload}\n\n".encode("utf-8")
    yield b'data: {"done": true}\n\n'


def _experience_context(
    *,
    user_id: str,
    mode: str,
    messages: list[ChatMessageIn],
    target_job: str,
    selected_experience_ids: list[str],
) -> str:
    if selected_experience_ids:
        context = rag.build_selected_experience_context(
            user_id=user_id,
            selected_experience_ids=selected_experience_ids,
        )
    else:
        query = " ".join(part for part in [_latest_user_text(messages), target_job] if part).strip()
        context = rag.build_experience_context(
            user_id=user_id,
            query=query,
            selected_experience_ids=selected_experience_ids,
        )
    return sanitize_experience_context(context)


def build_coach_bundle(
    *,
    user_id: str,
    mode: str,
    messages: list[ChatMessageIn],
    attachment_text: str,
    target_job: str,
    selected_experience_ids: list[str],
    binary_file_names: list[str],
    coach_style: str = "",
) -> tuple[str, list[dict[str, str]]]:
    """평문 프롬프트와 Jaso-Coach 채팅 턴을 함께 만든다."""
    experience_context = _experience_context(
        user_id=user_id,
        mode=mode,
        messages=messages,
        target_job=target_job,
        selected_experience_ids=selected_experience_ids,
    )
    if mode == "jobApplication":
        application_block = application_context.build_application_context(user_id=user_id)
        if application_block:
            experience_context = "\n\n".join(
                part for part in (experience_context, application_block) if part
            )
    prompt = prompt_builder.build_chat_prompt(
        mode=mode,
        messages=messages,
        attachment_text=attachment_text,
        target_job=target_job,
        binary_file_names=binary_file_names,
        experience_context=experience_context,
        coach_style=coach_style,
    )
    turns = prompt_builder.build_coach_messages(
        mode=mode,
        messages=messages,
        attachment_text=attachment_text,
        target_job=target_job,
        experience_context=experience_context,
        coach_style=coach_style,
    )
    return sanitize_prompt(prompt), turns


def build_chat_prompt_text(
    *,
    user_id: str,
    mode: str,
    messages: list[ChatMessageIn],
    attachment_text: str,
    target_job: str,
    selected_experience_ids: list[str],
    binary_file_names: list[str],
    coach_style: str = "",
) -> str:
    """경험 맥락이 붙은 평문 프롬프트. Ollama를 호출하지 않는다."""
    prompt, _turns = build_coach_bundle(
        user_id=user_id,
        mode=mode,
        messages=messages,
        attachment_text=attachment_text,
        target_job=target_job,
        selected_experience_ids=selected_experience_ids,
        binary_file_names=binary_file_names,
        coach_style=coach_style,
    )
    return prompt


def build_and_stream(
    *,
    user_id: str,
    mode: str,
    messages: list[ChatMessageIn],
    attachment_text: str,
    target_job: str,
    selected_experience_ids: list[str],
    attachments: list[dict],
    binary_file_names: list[str],
    model_name: str | None = None,
    coach_style: str = "",
) -> StreamingResponse:
    _prompt, turns = build_coach_bundle(
        user_id=user_id,
        mode=mode,
        messages=messages,
        attachment_text=attachment_text,
        target_job=target_job,
        selected_experience_ids=selected_experience_ids,
        binary_file_names=binary_file_names,
        coach_style=coach_style,
    )
    provider = resolve_provider_for_request(attachments=attachments)
    return StreamingResponse(
        _sse_from_chunks(provider.stream_messages(turns, attachments, model_name=model_name)),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )


@router.get("/models")
def list_models() -> dict:
    settings = get_settings()
    return {
        "provider": "ollama",
        "defaultModel": settings.ollama_model,
        "models": settings.allowed_ollama_models,
        "cloudAiEnabled": False,
    }


@router.post("/chat/prompt", response_model=ChatPromptResponse)
def chat_prompt(request: ChatRequest, user_id: str = Depends(get_user_id)) -> ChatPromptResponse:
    """Windows 앱이 이 PC의 Ollama로 생성할 때 쓰는 프롬프트."""
    binary_file_names = [a.name for a in request.attachments if a.data_base64]
    prompt, turns = build_coach_bundle(
        user_id=user_id,
        mode=request.mode,
        messages=request.messages,
        attachment_text=request.attachment_text,
        target_job=request.target_job,
        selected_experience_ids=request.selected_experience_ids,
        binary_file_names=binary_file_names,
        coach_style=request.coach_style,
    )
    settings = get_settings()
    model = (request.model or "").strip()
    if model not in settings.allowed_ollama_models:
        model = settings.ollama_model
    return ChatPromptResponse(
        prompt=prompt,
        model=model,
        messages=[CoachMessage(role=turn["role"], content=turn["content"]) for turn in turns],
    )


@router.post("/chat/tool", response_model=ChatToolResponse)
def chat_tool(request: ChatToolRequest, user_id: str = Depends(get_user_id)) -> ChatToolResponse:
    """생성 중 멈춘 코칭이 경험 카드나 지원 기록을 다시 읽는다."""
    tool = (request.tool or "").strip()
    if tool not in ("lookup_experience", "lookup_application"):
        raise HTTPException(status_code=400, detail="지원하지 않는 도구입니다.")
    mode = prompt_builder.coach_mode_key(request.mode)
    if tool == "lookup_application" and mode != "jobApplication":
        raise HTTPException(status_code=400, detail="이 화면에서는 지원 기록을 조회하지 않습니다.")
    query = " ".join(part for part in [_latest_user_text(request.messages), request.target_job] if part).strip()
    if tool == "lookup_application":
        result = application_context.lookup_application(
            user_id=user_id,
            pasted_text=_latest_user_text(request.messages),
            messages=request.messages,
        )
    else:
        result = rag.lookup_experience(
            user_id=user_id,
            selected_experience_ids=request.selected_experience_ids,
            query=query,
        )
    return ChatToolResponse(tool=tool, result=sanitize_experience_context(result))


@router.post("/chat/ground", response_model=ChatGroundResponse)
def chat_ground(request: ChatGroundRequest, user_id: str = Depends(get_user_id)) -> ChatGroundResponse:
    """선택 경험 ID와 지원 기록에 없는 숫자·역할·성과·도구를 답에서 뺀다."""
    allowed = fact_grounding.build_allowed_text(
        user_id=user_id,
        mode=request.mode,
        messages=request.messages,
        selected_experience_ids=request.selected_experience_ids,
        tool_results=request.tool_results,
        attachment_text=request.attachment_text,
    )
    grounded = fact_grounding.ground_coach_answer(request.answer, allowed)
    return ChatGroundResponse(
        answer=str(grounded["answer"]),
        changed=bool(grounded["changed"]),
        questions=[str(item) for item in grounded["questions"]],
    )


@router.post("/chat")
def chat(request: ChatRequest, user_id: str = Depends(get_user_id)) -> StreamingResponse:
    attachments = _decode_attachments(request)
    binary_file_names = [a.name for a in request.attachments if a.data_base64]
    return build_and_stream(
        user_id=user_id,
        mode=request.mode,
        messages=request.messages,
        attachment_text=request.attachment_text,
        target_job=request.target_job,
        selected_experience_ids=request.selected_experience_ids,
        attachments=attachments,
        binary_file_names=binary_file_names,
        model_name=request.model or None,
        coach_style=request.coach_style,
    )
