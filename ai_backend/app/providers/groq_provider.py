import json
from typing import Any, Dict, List, Optional
import httpx
from app.providers.base import AIProvider, ProviderResponse


class GroqProvider(AIProvider):
    """Groq OpenAI-compatible fast inference provider."""

    name = "groq"

    def __init__(self, api_key: str, model: str = "llama-3.3-70b-versatile", timeout: float = 30.0):
        self.api_key = api_key
        self.model = model
        self.timeout = timeout
        self.base_url = "https://api.groq.com/openai/v1"

    async def health_check(self) -> Dict[str, Any]:
        if not self.api_key:
            return {"provider": self.name, "status": "unconfigured", "error": "GROQ_API_KEY is not set"}
        return {"provider": self.name, "status": "healthy", "configured_model": self.model}

    async def generate(
        self,
        messages: List[Dict[str, str]],
        tools: Optional[List[Dict[str, Any]]] = None,
        temperature: float = 0.3,
    ) -> ProviderResponse:
        if not self.api_key:
            return ProviderResponse(text="", provider=self.name, model=self.model, error="GROQ_API_KEY is not set")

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
            return ProviderResponse(text="", provider=self.name, model=self.model, error=f"Groq error: {exc}")
