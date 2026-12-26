from typing import Any, Dict, List, Optional
import httpx
from app.providers.base import AIProvider, ProviderResponse


class GeminiProvider(AIProvider):
    """Google Gemini REST API provider."""

    name = "gemini"

    def __init__(self, api_key: str, model: str = "gemini-2.5-flash", timeout: float = 30.0):
        self.api_key = api_key
        self.model = model
        self.timeout = timeout

    async def health_check(self) -> Dict[str, Any]:
        if not self.api_key:
            return {"provider": self.name, "status": "unconfigured", "error": "GEMINI_API_KEY is not set"}
        return {"provider": self.name, "status": "healthy", "configured_model": self.model}

    async def generate(
        self,
        messages: List[Dict[str, str]],
        tools: Optional[List[Dict[str, Any]]] = None,
        temperature: float = 0.3,
    ) -> ProviderResponse:
        if not self.api_key:
            return ProviderResponse(text="", provider=self.name, model=self.model, error="GEMINI_API_KEY is not set")

        prompt_parts = [f"{m['role']}: {m['content']}" for m in messages]
        if self.api_key.startswith("AQ."):
            url = f"https://aiplatform.googleapis.com/v1/publishers/google/models/{self.model}:generateContent?key={self.api_key}"
        else:
            url = f"https://generativelanguage.googleapis.com/v1beta/models/{self.model}:generateContent?key={self.api_key}"
        payload = {
            "contents": [{"parts": [{"text": "\n".join(prompt_parts)}]}],
            "generationConfig": {"temperature": temperature},
        }
        try:
            async with httpx.AsyncClient(timeout=self.timeout) as client:
                resp = await client.post(url, json=payload)
                resp.raise_for_status()
                data = resp.json()
            text = data["candidates"][0]["content"]["parts"][0]["text"]
            return ProviderResponse(text=text, provider=self.name, model=self.model)
        except Exception as exc:
            return ProviderResponse(text="", provider=self.name, model=self.model, error=f"Gemini error: {exc}")
