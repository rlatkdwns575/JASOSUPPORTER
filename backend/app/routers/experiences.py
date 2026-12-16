"""Experience CRUD — 로컬 store만 사용."""

from fastapi import APIRouter, Depends, HTTPException

from .. import store
from ..deps import get_user_id
from ..models import Experience
from ..security import RejectedInput, checked_doc_id

router = APIRouter(prefix="/experiences", tags=["experiences"])


@router.get("")
def list_experiences(user_id: str = Depends(get_user_id)) -> list[dict]:
    return store.list_docs(store.KIND_EXPERIENCE, user_id)


@router.get("/{experience_id}")
def get_experience(experience_id: str, user_id: str = Depends(get_user_id)) -> dict:
    doc = store.get_doc(store.KIND_EXPERIENCE, user_id, experience_id)
    if doc is None:
        raise HTTPException(status_code=404, detail="Experience not found")
    return doc


@router.post("")
def save_experience(payload: Experience, user_id: str = Depends(get_user_id)) -> dict:
    if not payload.id.strip():
        raise HTTPException(status_code=400, detail="Experience id is required")
    try:
        doc_id = checked_doc_id(payload.id)
    except RejectedInput as exc:
        raise HTTPException(status_code=400, detail=exc.detail) from exc
    data = payload.model_dump(by_alias=True)
    return store.upsert(store.KIND_EXPERIENCE, user_id, doc_id, data)


@router.delete("/{experience_id}")
def delete_experience(experience_id: str, user_id: str = Depends(get_user_id)) -> dict:
    store.delete_doc(store.KIND_EXPERIENCE, user_id, experience_id)
    return {"ok": True}
