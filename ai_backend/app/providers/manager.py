from typing import Any, Dict, List, Optional
from app.core.config import Settings
from app.providers.base import AIProvider, ProviderResponse
from app.providers.gemini_provider import GeminiProvider
from app.providers.qwen_local import QwenLocalProvider


class AIProviderManager:
    """Manages local Qwen brain and optional cloud fallbacks."""

    def __init__(self, settings: Settings):
        self.settings = settings
        self.providers: Dict[str, AIProvider] = {
            "qwen_local": QwenLocalProvider(
                base_url=settings.qwen_base_url,
                model=settings.qwen_model,
                api_key=settings.qwen_api_key,
            ),
            "gemini": GeminiProvider(
                api_key=settings.gemini_api_key,
                model=settings.gemini_model,
            ),
        }

    async def health_report(self) -> Dict[str, Any]:
        results = {}
        for name, provider in self.providers.items():
            results[name] = await provider.health_check()
        return {
            "primary_provider": self.settings.primary_provider,
            "providers": results,
        }

    async def generate(
        self,
        messages: List[Dict[str, str]],
        tools: Optional[List[Dict[str, Any]]] = None,
        provider_override: Optional[str] = None,
    ) -> ProviderResponse:
        target = provider_override or self.settings.primary_provider
        provider = self.providers.get(target) or self.providers["qwen_local"]
        return await provider.generate(messages=messages, tools=tools)
