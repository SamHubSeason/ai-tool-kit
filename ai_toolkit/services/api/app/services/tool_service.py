"""Tool service for managing tool definitions."""
from typing import List, Optional

from app.schemas.tools import ToolDefinition, ToolField

# Hardcoded tool definitions for MVP
TOOL_DEFINITIONS: dict[str, dict] = {
    "summarize": {
        "id": "summarize",
        "name": "Samenvatten",
        "description": "Samenvat een tekst in verschillende stijlen",
        "category": "Tekst",
        "icon": "summarize",
        "fields": [
            {
                "key": "text",
                "label": "Tekst",
                "type": "textarea",
                "required": True,
                "placeholder": "Plak hier de tekst die je wilt samenvatten...",
                "validation": {"min_len": 30, "max_len": 8000},
                "ui": {"multiline": True, "helper_text": "Minimaal 30 tekens"},
            },
            {
                "key": "tone",
                "label": "Stijl",
                "type": "dropdown",
                "required": True,
                "default": "Kort",
                "options": ["Kort", "Uitgebreid", "Actiepunten"],
            },
        ],
        "output_type": "text",
        "ui_hints": {},
    },
    "email_writer": {
        "id": "email_writer",
        "name": "Email schrijven",
        "description": "Schrijf een professionele email op basis van je doel en context",
        "category": "Communicatie",
        "icon": "email",
        "fields": [
            {
                "key": "goal",
                "label": "Doel",
                "type": "text",
                "required": True,
                "placeholder": "Wat wil je bereiken met deze email?",
                "validation": {"max_len": 200},
            },
            {
                "key": "context",
                "label": "Context",
                "type": "textarea",
                "required": True,
                "placeholder": "Geef relevante achtergrondinformatie...",
                "validation": {"max_len": 4000},
                "ui": {"multiline": True},
            },
            {
                "key": "tone",
                "label": "Toon",
                "type": "dropdown",
                "required": True,
                "default": "Zakelijk",
                "options": ["Zakelijk", "Vriendelijk", "Direct"],
            },
            {
                "key": "language",
                "label": "Taal",
                "type": "dropdown",
                "required": True,
                "default": "Nederlands",
                "options": ["Nederlands", "Engels"],
            },
        ],
        "output_type": "text",
        "ui_hints": {},
    },
    "audio_notes": {
        "id": "audio_notes",
        "name": "Audio Notities",
        "description": "Maak notities door audio op te nemen en te laten transcriberen",
        "category": "Notities",
        "icon": "mic",
        "fields": [],
        "output_type": "text",
        "ui_hints": {"custom_screen": "audio_recorder"},
    },
}


class ToolService:
    """Service for managing tool definitions."""

    _cache: Optional[List[ToolDefinition]] = None

    async def get_all_tools(self) -> List[ToolDefinition]:
        """Get all available tools."""
        if self._cache is None:
            self._cache = [
                ToolDefinition(**defn) for defn in TOOL_DEFINITIONS.values()
            ]
        return self._cache

    async def get_tool_by_id(self, tool_id: str) -> Optional[ToolDefinition]:
        """Get tool by ID."""
        if tool_id not in TOOL_DEFINITIONS:
            return None
        return ToolDefinition(**TOOL_DEFINITIONS[tool_id])

