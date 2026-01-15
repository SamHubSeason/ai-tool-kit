"""OpenAI API client."""
import json
from typing import Any

import httpx

from app.core.config import settings
from app.core.logging import get_logger

logger = get_logger(__name__)


class OpenAIClient:
    """Client for OpenAI API."""

    def __init__(self):
        self.api_key = settings.openai_api_key
        self.model = settings.openai_model
        self.base_url = "https://api.openai.com/v1"

    async def complete(
        self, prompt: str, output_type: str = "text"
    ) -> dict[str, Any]:
        """
        Complete a prompt using OpenAI.

        Args:
            prompt: The prompt to complete
            output_type: Expected output type

        Returns:
            Dict with 'content' and optional 'tokens_in', 'tokens_out'
        """
        if not self.api_key:
            logger.warning("OpenAI API key not set, returning stub response")
            return self._stub_response(prompt, output_type)

        try:
            async with httpx.AsyncClient(timeout=30.0) as client:
                response = await client.post(
                    f"{self.base_url}/chat/completions",
                    headers={
                        "Authorization": f"Bearer {self.api_key}",
                        "Content-Type": "application/json",
                    },
                    json={
                        "model": self.model,
                        "messages": [
                            {"role": "system", "content": "Je bent een behulpzame assistent."},
                            {"role": "user", "content": prompt},
                        ],
                        "temperature": 0.7,
                    },
                )
                response.raise_for_status()
                data = response.json()

                content = data["choices"][0]["message"]["content"]
                usage = data.get("usage", {})

                return {
                    "content": content,
                    "tokens_in": usage.get("prompt_tokens"),
                    "tokens_out": usage.get("completion_tokens"),
                }

        except Exception as e:
            logger.error(f"OpenAI API error: {e}")
            # Return stub on error for MVP
            return self._stub_response(prompt, output_type)

    def _stub_response(self, prompt: str, output_type: str) -> dict[str, Any]:
        """Return stub response when API key is missing."""
        if "samenvat" in prompt.lower():
            return {
                "content": "[STUB] Dit is een voorbeeld samenvatting van de tekst. In productie wordt dit gegenereerd door OpenAI.",
                "tokens_in": 100,
                "tokens_out": 50,
            }
        elif "email" in prompt.lower():
            return {
                "content": "[STUB] Onderwerp: Voorbeeld Email\n\nBeste,\n\nDit is een voorbeeld email gegenereerd door de AI Toolkit. In productie wordt dit gegenereerd door OpenAI.\n\nMet vriendelijke groet,\nAI Toolkit",
                "tokens_in": 150,
                "tokens_out": 80,
            }
        else:
            return {
                "content": "[STUB] Voorbeeld output. Configureer OPENAI_API_KEY voor echte AI resultaten.",
                "tokens_in": 50,
                "tokens_out": 30,
            }

