from typing import Any, Dict, List, Optional
from app.core.config import Settings
from app.providers.base import AIProvider, ProviderResponse
from app.providers.gemini_provider import GeminiProvider
from app.providers.groq_provider import GroqProvider


class AIProviderManager:
    """Manages Groq and Gemini AI providers."""

    def __init__(self, settings: Settings):
        self.settings = settings
        self.providers: Dict[str, AIProvider] = {
            "groq": GroqProvider(
                api_key=settings.groq_api_key,
                model=settings.groq_model,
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
        provider = self.providers.get(target) or self.providers["groq"]
        return await provider.generate(messages=messages, tools=tools)
