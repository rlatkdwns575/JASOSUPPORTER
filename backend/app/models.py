"""요청/응답 스키마. Flutter 도메인 모델과 camelCase JSON 필드를 1:1로 맞춘다.

- Experience: lib/domain/models/experience.dart 와 동일
- 그 외 커리어 엔티티는 유연하게 dict 로 저장하므로 라우터에서 직접 다룬다.
"""

from typing import Optional

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator
from pydantic.alias_generators import to_camel


class CamelModel(BaseModel):
    model_config = ConfigDict(
        alias_generator=to_camel,
        populate_by_name=True,
        extra="ignore",
    )


class DateRange(CamelModel):
    start: Optional[str] = None
    end: Optional[str] = None


class Experience(CamelModel):
    id: str = ""
    title: str = ""
    type: str = "other"
    period: DateRange = DateRange()
    organization: str = ""
    role: str = ""
    situation: str = ""
    task: str = ""
    action: str = ""
    result: str = ""
    learned: str = ""
    tech_stacks: list[str] = []
    competency_tags: list[str] = []
    evidence_links: list[str] = []
    created_at: str = ""
    updated_at: str = ""


class ChatMessageIn(CamelModel):
    role: str = "user"  # "user" | "assistant"
    text: str = Field(default="", max_length=20_000)

    @field_validator("role")
    @classmethod
    def _known_role(cls, value: str) -> str:
        if value not in ("user", "assistant"):
            return "user"
        return value


class ChatAttachment(CamelModel):
    name: str = Field(default="", max_length=200)
    mime_type: str = Field(default="", max_length=100)
    data_base64: str = Field(default="", max_length=2_000_000)


class ChatRequest(CamelModel):
    mode: str = "experienceSpec"  # experienceSpec | masterResume | interview | jobApplication
    messages: list[ChatMessageIn] = []
    attachment_text: str = Field(default="", max_length=20_000)
    target_job: str = Field(default="", max_length=200)
    selected_experience_ids: list[str] = []
    attachments: list[ChatAttachment] = []
    # 선택 Ollama 모델. 비어 있거나 허용 목록 밖이면 서버 기본값 사용.
    model: str = Field(default="", max_length=80)
    # jaso-coach 출력 형식 id. 비어 있거나 모르는 값이면 jaso-balance.
    coach_style: str = Field(default="", max_length=40)

    @model_validator(mode="after")
    def _bound_lists(self) -> "ChatRequest":
        if len(self.messages) > 40:
            raise ValueError("메시지가 너무 많습니다.")
        if len(self.attachments) > 3:
            raise ValueError("첨부가 너무 많습니다.")
        if len(self.selected_experience_ids) > 30:
            raise ValueError("선택한 경험이 너무 많습니다.")
        return self


class CoachMessage(CamelModel):
    """Ollama /api/chat 메시지. role/content 턴이다."""

    role: str
    content: str


class ChatPromptResponse(CamelModel):
    """경험 맥락이 붙은 프롬프트. 생성은 호출한 기기의 Ollama가 한다."""

    prompt: str
    model: str = ""
    messages: list[CoachMessage] = []


class ChatToolRequest(CamelModel):
    """코칭 생성 중 멈춘 뒤 호출하는 도구."""

    tool: str = Field(default="", max_length=40)
    mode: str = "experienceSpec"
    messages: list[ChatMessageIn] = []
    target_job: str = Field(default="", max_length=200)
    selected_experience_ids: list[str] = []

    @model_validator(mode="after")
    def _bound_lists(self) -> "ChatToolRequest":
        if len(self.messages) > 40:
            raise ValueError("메시지가 너무 많습니다.")
        if len(self.selected_experience_ids) > 30:
            raise ValueError("선택한 경험이 너무 많습니다.")
        return self


class ChatToolResponse(CamelModel):
    tool: str
    result: str


class ChatGroundRequest(CamelModel):
    """생성 뒤 선택 경험과 지원 기록으로 답을 검사한다."""

    answer: str = Field(default="", max_length=20_000)
    mode: str = "experienceSpec"
    messages: list[ChatMessageIn] = []
    selected_experience_ids: list[str] = []
    tool_results: list[str] = []
    coach_style: str = Field(default="", max_length=40)
    attachment_text: str = Field(default="", max_length=20_000)

    @model_validator(mode="after")
    def _bound_lists(self) -> "ChatGroundRequest":
        if len(self.messages) > 40:
            raise ValueError("메시지가 너무 많습니다.")
        if len(self.selected_experience_ids) > 30:
            raise ValueError("선택한 경험이 너무 많습니다.")
        if len(self.tool_results) > 8:
            raise ValueError("도구 결과가 너무 많습니다.")
        return self


class ChatGroundResponse(CamelModel):
    answer: str
    changed: bool = False
    questions: list[str] = []


class EssayDraftRequest(CamelModel):
    index0_based: int = 0
    user_draft: str = ""
    target_job: str = ""
    selected_experience_ids: list[str] = []
    messages: list[ChatMessageIn] = []
    attachment_text: str = ""


class EssayFullReviewRequest(CamelModel):
    full_draft: str = ""
    target_job: str = ""
    messages: list[ChatMessageIn] = []
    attachment_text: str = ""
