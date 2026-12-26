from abc import ABC, abstractmethod
from typing import Any, Dict, List, Optional
from pydantic import BaseModel


class ProviderResponse(BaseModel):
    text: str
    provider: str
    model: str
    tool_call: Optional[Dict[str, Any]] = None
    error: Optional[str] = None


class AIProvider(ABC):
    name: str

    @abstractmethod
    async def health_check(self) -> Dict[str, Any]:
        """Check whether the provider is reachable and ready."""

    @abstractmethod
    async def generate(
        self,
        messages: List[Dict[str, str]],
        tools: Optional[List[Dict[str, Any]]] = None,
        temperature: float = 0.3,
    ) -> ProviderResponse:
        """Generate a response or structured tool call."""
