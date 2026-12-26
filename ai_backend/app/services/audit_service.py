from datetime import datetime, timezone
from typing import Any, Dict, List, Optional
from app.core.config import Settings

try:
    from supabase import Client, create_client
except ImportError:
    Client = Any  # type: ignore
    create_client = None  # type: ignore


class AuditService:
    """Audits every AI action/tool call to Supabase action_history and local memory."""

    def __init__(self, settings: Settings):
        self._local_logs: List[Dict[str, Any]] = []
        self._supabase: Optional[Client] = None
        if create_client is not None and settings.supabase_url and settings.supabase_key:
            try:
                self._supabase = create_client(settings.supabase_url, settings.supabase_key)
            except Exception:
                self._supabase = None

    def log_action(
        self,
        tool_name: str,
        risk_level: str,
        arguments_summary: Dict[str, Any],
        execution_status: str,
        confirmation_status: str = "not_required",
        result_summary: str = "",
        provider_used: str = "qwen_local",
    ) -> Dict[str, Any]:
        entry = {
            "tool_name": tool_name,
            "risk_level": risk_level,
            "arguments_summary": arguments_summary,
            "execution_status": execution_status,
            "confirmation_status": confirmation_status,
            "result_summary": result_summary,
            "provider_used": provider_used,
            "created_at": datetime.now(timezone.utc).isoformat(),
        }
        self._local_logs.insert(0, entry)
        self._local_logs = self._local_logs[:200]

        if self._supabase is not None:
            try:
                self._supabase.table("action_history").insert(entry).execute()
            except Exception as exc:
                entry["supabase_sync_error"] = str(exc)

        return entry

    def get_recent_logs(self, limit: int = 50) -> List[Dict[str, Any]]:
        if self._supabase is not None:
            try:
                res = (
                    self._supabase.table("action_history")
                    .select("*")
                    .order("created_at", desc=True)
                    .limit(limit)
                    .execute()
                )
                if res.data:
                    return res.data
            except Exception:
                pass
        return self._local_logs[:limit]
