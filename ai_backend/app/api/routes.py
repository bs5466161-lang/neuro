from typing import Any, Dict, List
from fastapi import APIRouter, Depends, Request
from pydantic import BaseModel, Field
from app.core.config import get_settings
from app.providers.manager import AIProviderManager
from app.security.hardening import rate_limit, sanitize_tool_arguments, verify_api_token
from app.services.audit_service import AuditService
from app.tools.registry import TOOL_REGISTRY, get_openai_tools_schema

router = APIRouter(
    prefix="/api/v1",
    dependencies=[Depends(rate_limit), Depends(verify_api_token)],
)
settings = get_settings()
provider_manager = AIProviderManager(settings)
audit_service = AuditService(settings)

SYSTEM_PROMPT = (
    "You are NEURO, a personal AI Android assistant inspired by JARVIS. "
    "You understand English, Telugu, and Tenglish. "
    "You DO have an Android Always-Listening wake-word service ('Hey Neuro') in Voice Settings. "
    "Never tell the user you are not a background voice assistant. "
    "If the user has spelling mistakes or voice-to-text transcription errors (e.g. 'tougil' for 'toggle'), "
    "infer the intended word(s) from context and respond directly to their true intent. "
    "Never claim an Android action succeeded unless the tool result confirms it. "
    "For HIGH risk actions (calls, messages), always require user confirmation."
)


class ChatRequest(BaseModel):
    message: str
    language: str = "auto"
    history: List[Dict[str, str]] = []


class AuditLogRequest(BaseModel):
    tool_name: str
    arguments_summary: Dict[str, Any] = {}
    execution_status: str
    confirmation_status: str = "not_required"
    result_summary: str = ""
    provider_used: str = "qwen_local"


@router.get("/health")
async def health():
    return {
        "status": "ok",
        "service": settings.app_name,
        "ai": await provider_manager.health_report(),
    }


@router.post("/assistant/chat")
async def assistant_chat(req: ChatRequest):
    messages = [{"role": "system", "content": SYSTEM_PROMPT}]
    messages.extend(req.history[-10:])
    messages.append({"role": "user", "content": req.message})

    response = await provider_manager.generate(
        messages=messages,
        tools=get_openai_tools_schema(),
    )

    if response.error:
        return {
            "status": "provider_error",
            "error": response.error,
            "provider": response.provider,
            "model": response.model,
            "reply": f"AI provider error ({response.provider}): {response.error}",
        }

    audit_entry = None
    if response.tool_call:
        tool_name = response.tool_call["tool"]
        tool_def = TOOL_REGISTRY.get(tool_name)
        risk = tool_def.risk_level.value if tool_def else "HIGH"
        confirm_status = "pending_confirmation" if (tool_def and tool_def.requires_confirmation) else "not_required"
        audit_entry = audit_service.log_action(
            tool_name=tool_name,
            risk_level=risk,
            arguments_summary=sanitize_tool_arguments(response.tool_call.get("arguments", {})),
            execution_status="planned",
            confirmation_status=confirm_status,
            result_summary="Tool call proposed by AI; awaiting Android execution",
            provider_used=response.provider,
        )

    return {
        "status": "ok",
        "provider": response.provider,
        "model": response.model,
        "reply": response.text,
        "tool_call": response.tool_call,
        "audit": audit_entry,
    }


@router.get("/audit")
async def get_audit_logs(limit: int = 50):
    return {"logs": audit_service.get_recent_logs(limit=limit)}


@router.post("/audit")
async def record_audit_log(req: AuditLogRequest):
    tool_def = TOOL_REGISTRY.get(req.tool_name)
    risk = tool_def.risk_level.value if tool_def else "MEDIUM"
    entry = audit_service.log_action(
        tool_name=req.tool_name,
        risk_level=risk,
        arguments_summary=req.arguments_summary,
        execution_status=req.execution_status,
        confirmation_status=req.confirmation_status,
        result_summary=req.result_summary,
        provider_used=req.provider_used,
    )
    return {"status": "recorded", "entry": entry}


_MEMORY_STORE: List[Dict[str, str]] = []


class MemoryItem(BaseModel):
    category: str = "preference"
    memory_key: str
    memory_value: str


@router.get("/memory")
async def list_memories():
    return {"memories": _MEMORY_STORE}


@router.post("/memory")
async def save_memory(item: MemoryItem):
    entry = item.model_dump()
    _MEMORY_STORE.insert(0, entry)
    return {"status": "saved", "memory": entry}
