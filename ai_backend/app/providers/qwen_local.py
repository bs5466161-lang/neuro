import json
from typing import Any, Dict, List, Optional
import httpx
from app.providers.base import AIProvider, ProviderResponse


class QwenLocalProvider(AIProvider):
    """Local Qwen AI brain via Ollama or llama.cpp OpenAI-compatible API."""

    name = "qwen_local"

    def __init__(self, base_url: str, model: str, api_key: str = "ollama", timeout: float = 30.0):
        self.base_url = base_url.rstrip("/")
        self.model = model
        self.api_key = api_key
        self.timeout = timeout

    async def health_check(self) -> Dict[str, Any]:
        try:
            async with httpx.AsyncClient(timeout=5.0) as client:
                resp = await client.get(f"{self.base_url}/models")
                if resp.status_code == 200:
                    data = resp.json()
                    models = [m.get("id") for m in data.get("data", [])]
                    return {
                        "provider": self.name,
                        "status": "healthy",
                        "configured_model": self.model,
                        "available_models": models,
                    }
                return {
                    "provider": self.name,
                    "status": "unhealthy",
                    "error": f"HTTP {resp.status_code} from {self.base_url}/models",
                }
        except Exception as exc:
            return {
                "provider": self.name,
                "status": "unreachable",
                "error": f"Local Qwen server not reachable at {self.base_url}: {exc}",
            }

    async def generate(
        self,
        messages: List[Dict[str, str]],
        tools: Optional[List[Dict[str, Any]]] = None,
        temperature: float = 0.3,
    ) -> ProviderResponse:
        payload: Dict[str, Any] = {
            "model": self.model,
            "messages": messages,
            "temperature": temperature,
        }
        if tools:
            payload["tools"] = tools
            payload["tool_choice"] = "auto"

        headers = {"Authorization": f"Bearer {self.api_key}", "Content-Type": "application/json"}
        try:
            async with httpx.AsyncClient(timeout=self.timeout) as client:
                resp = await client.post(f"{self.base_url}/chat/completions", json=payload, headers=headers)
                resp.raise_for_status()
                data = resp.json()

            choice = data["choices"][0]["message"]
            tool_call = None
            if choice.get("tool_calls"):
                tc = choice["tool_calls"][0]["function"]
                args = tc.get("arguments", "{}")
                if isinstance(args, str):
                    args = json.loads(args)
                tool_call = {"tool": tc["name"], "arguments": args}

            return ProviderResponse(
                text=choice.get("content") or "",
                provider=self.name,
                model=self.model,
                tool_call=tool_call,
            )
        except Exception as exc:
            return ProviderResponse(
                text="",
                provider=self.name,
                model=self.model,
                error=f"Local Qwen inference failed: {exc}",
            )
