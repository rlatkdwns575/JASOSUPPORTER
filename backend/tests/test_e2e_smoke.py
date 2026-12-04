"""E2E 스모크: 로그인 → 경험 CRUD → 챗 SSE → Pod/AI 헬스 계약.

외부 RunPod/Ollama가 꺼져 있어도 API 계약은 통과해야 한다.
실제 GPU Start/Stop는 수동 체크리스트(docs/SMOKE_CHECKLIST.md)로 남긴다.
"""

from __future__ import annotations

from fastapi.testclient import TestClient


def _experience(exp_id: str = "exp_e2e_1") -> dict:
    return {
        "id": exp_id,
        "title": "E2E 스모크 프로젝트",
        "type": "project",
        "period": {
            "start": "2025-01-01T00:00:00.000",
            "end": "2025-02-01T00:00:00.000",
        },
        "organization": "JasoSupporter",
        "role": "개발",
        "situation": "스모크 상황",
        "task": "스모크 과제",
        "action": "스모크 행동",
        "result": "스모크 결과",
        "learned": "스모크 학습",
        "techStacks": ["Flutter", "FastAPI"],
        "competencyTags": ["자동화"],
        "evidenceLinks": [],
        "createdAt": "2025-02-02T00:00:00.000",
        "updatedAt": "2025-02-02T00:00:00.000",
    }


def test_e2e_smoke_login_experience_chat_health(client: TestClient) -> None:
    # 1) health — Pod Stop 시에도 API는 ok, ollamaReachable만 별도
    health = client.get("/health")
    assert health.status_code == 200
    body = health.json()
    assert body["status"] == "ok"
    assert "ollamaReachable" in body
    assert isinstance(body["ollamaReachable"], bool)
    assert isinstance(body["jwtSecretConfigured"], bool)
    assert isinstance(body["corsOpen"], bool)

    # 2) 회원가입·로그인
    email = "e2e_smoke@example.com"
    password = "password123"
    registered = client.post(
        "/auth/register",
        json={"email": email, "password": password},
    )
    assert registered.status_code == 200, registered.text
    token = registered.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    me = client.get("/auth/me", headers=headers)
    assert me.status_code == 200
    assert me.json()["email"] == email

    login = client.post("/auth/login", json={"email": email, "password": password})
    assert login.status_code == 200
    token = login.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    # 3) 경험 CRUD
    exp = _experience()
    assert client.post("/experiences", json=exp, headers=headers).status_code == 200
    listed = client.get("/experiences", headers=headers)
    assert listed.status_code == 200
    assert any(item["id"] == exp["id"] for item in listed.json())

    got = client.get(f"/experiences/{exp['id']}", headers=headers)
    assert got.status_code == 200
    assert got.json()["title"] == exp["title"]

    # 4) 챗 SSE (Ollama 꺼져 있어도 스트림/안내 메시지 형태)
    chat_body = {
        "mode": "experienceSpec",
        "messages": [{"role": "user", "text": "STAR로 짧게 정리해 주세요"}],
        "targetJob": "",
        "selectedExperienceIds": [exp["id"]],
    }
    with client.stream("POST", "/chat", json=chat_body, headers=headers) as response:
        assert response.status_code == 200
        collected = "".join(chunk for chunk in response.iter_text())
    assert "data:" in collected

    # 5) 삭제
    assert client.delete(f"/experiences/{exp['id']}", headers=headers).status_code == 200
    assert not any(
        item["id"] == exp["id"]
        for item in client.get("/experiences", headers=headers).json()
    )
