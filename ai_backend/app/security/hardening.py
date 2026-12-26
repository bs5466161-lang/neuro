import re
import time
from collections import defaultdict
from typing import Any, Dict
from fastapi import Header, HTTPException, Request, status
from app.core.config import get_settings

_RATE_BUCKETS: Dict[str, list[float]] = defaultdict(list)


def rate_limit(request: Request, max_requests: int = 30, window_seconds: int = 60) -> None:
    """Simple sliding-window per-IP rate limiter."""
    client_ip = request.client.host if request.client else "unknown"
    now = time.time()
    bucket = [ts for ts in _RATE_BUCKETS[client_ip] if now - ts < window_seconds]
    if len(bucket) >= max_requests:
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Rate limit exceeded. Please slow down.",
        )
    bucket.append(now)
    _RATE_BUCKETS[client_ip] = bucket


def verify_api_token(x_neuro_token: str | None = Header(default=None)) -> None:
    """Require X-Neuro-Token when NEURO_API_SECRET is configured."""
    settings = get_settings()
    secret = getattr(settings, "neuro_api_secret", "")
    if secret and x_neuro_token != secret:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or missing X-Neuro-Token.",
        )


def sanitize_tool_arguments(args: Dict[str, Any]) -> Dict[str, Any]:
    """Strip dangerous characters and redact sensitive PII for audit logs."""
    sanitized: Dict[str, Any] = {}
    for key, value in args.items():
        if isinstance(value, str):
            cleaned = re.sub(r"[;&|`$<>]", "", value).strip()[:200]
            if key in {"phone_number", "number"} and len(cleaned) >= 4:
                cleaned = "***" + cleaned[-4:]
            elif key == "message" and len(cleaned) > 20:
                cleaned = cleaned[:20] + "...[REDACTED]"
            sanitized[key] = cleaned
        else:
            sanitized[key] = value
    return sanitized
