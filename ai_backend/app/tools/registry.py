from enum import Enum
from typing import Any, Dict, List
from pydantic import BaseModel


class RiskLevel(str, Enum):
    LOW = "LOW"
    MEDIUM = "MEDIUM"
    HIGH = "HIGH"


class ToolDefinition(BaseModel):
    name: str
    description: str
    risk_level: RiskLevel
    requires_confirmation: bool
    required_permissions: List[str]
    parameters: Dict[str, Any]


TOOL_REGISTRY: Dict[str, ToolDefinition] = {
    "open_application": ToolDefinition(
        name="open_application",
        description="Open an installed Android application by name.",
        risk_level=RiskLevel.LOW,
        requires_confirmation=False,
        required_permissions=[],
        parameters={
            "type": "object",
            "properties": {"application_name": {"type": "string"}},
            "required": ["application_name"],
        },
    ),
    "toggle_flashlight": ToolDefinition(
        name="toggle_flashlight",
        description="Turn the device flashlight on or off.",
        risk_level=RiskLevel.LOW,
        requires_confirmation=False,
        required_permissions=["CAMERA"],
        parameters={
            "type": "object",
            "properties": {"enabled": {"type": "boolean"}},
            "required": ["enabled"],
        },
    ),
    "get_battery_status": ToolDefinition(
        name="get_battery_status",
        description="Read current battery percentage and charging state.",
        risk_level=RiskLevel.LOW,
        requires_confirmation=False,
        required_permissions=[],
        parameters={"type": "object", "properties": {}},
    ),
    "create_alarm": ToolDefinition(
        name="create_alarm",
        description="Create an alarm for a given hour and minute.",
        risk_level=RiskLevel.MEDIUM,
        requires_confirmation=False,
        required_permissions=["SCHEDULE_EXACT_ALARM"],
        parameters={
            "type": "object",
            "properties": {
                "hour": {"type": "integer", "minimum": 0, "maximum": 23},
                "minute": {"type": "integer", "minimum": 0, "maximum": 59},
                "label": {"type": "string"},
            },
            "required": ["hour", "minute"],
        },
    ),
    "read_notifications": ToolDefinition(
        name="read_notifications",
        description="Read recent permitted notifications.",
        risk_level=RiskLevel.MEDIUM,
        requires_confirmation=False,
        required_permissions=["BIND_NOTIFICATION_LISTENER_SERVICE"],
        parameters={
            "type": "object",
            "properties": {"limit": {"type": "integer", "default": 5}},
        },
    ),
    "search_contacts": ToolDefinition(
        name="search_contacts",
        description="Search contacts by name or alias.",
        risk_level=RiskLevel.MEDIUM,
        requires_confirmation=False,
        required_permissions=["READ_CONTACTS"],
        parameters={
            "type": "object",
            "properties": {"query": {"type": "string"}},
            "required": ["query"],
        },
    ),
    "dial_contact": ToolDefinition(
        name="dial_contact",
        description="Open dialer or place a call to a contact (requires confirmation).",
        risk_level=RiskLevel.HIGH,
        requires_confirmation=True,
        required_permissions=["READ_CONTACTS"],
        parameters={
            "type": "object",
            "properties": {
                "contact_name": {"type": "string"},
                "phone_number": {"type": "string"},
            },
            "required": ["contact_name"],
        },
    ),
    "send_message": ToolDefinition(
        name="send_message",
        description="Prepare an SMS or WhatsApp message (requires user confirmation).",
        risk_level=RiskLevel.HIGH,
        requires_confirmation=True,
        required_permissions=["READ_CONTACTS"],
        parameters={
            "type": "object",
            "properties": {
                "recipient": {"type": "string"},
                "message": {"type": "string"},
                "channel": {"type": "string", "enum": ["sms", "whatsapp"], "default": "sms"},
            },
            "required": ["recipient", "message"],
        },
    ),
}


def get_openai_tools_schema() -> List[Dict[str, Any]]:
    return [
        {
            "type": "function",
            "function": {
                "name": tool.name,
                "description": tool.description,
                "parameters": tool.parameters,
            },
        }
        for tool in TOOL_REGISTRY.values()
    ]
