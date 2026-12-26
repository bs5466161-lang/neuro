from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_health_endpoint():
    resp = client.get("/api/v1/health")
    assert resp.status_code == 200
    data = resp.json()
    assert data["status"] == "ok"
    assert "ai" in data
    assert data["ai"]["primary_provider"] == "qwen_local"


def test_audit_log_roundtrip():
    payload = {
        "tool_name": "open_application",
        "arguments_summary": {"application_name": "WhatsApp"},
        "execution_status": "success",
        "confirmation_status": "not_required",
        "result_summary": "Opened WhatsApp",
        "provider_used": "qwen_local",
    }
    post_resp = client.post("/api/v1/audit", json=payload)
    assert post_resp.status_code == 200
    assert post_resp.json()["status"] == "recorded"

    get_resp = client.get("/api/v1/audit?limit=10")
    assert get_resp.status_code == 200
    logs = get_resp.json()["logs"]
    assert len(logs) >= 1
    assert logs[0]["tool_name"] == "open_application"
