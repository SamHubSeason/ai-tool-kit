"""Tool runner service for executing tools."""
import time
from typing import Any

from app.core.config import settings
from app.core.exceptions import NotFoundError, RateLimitError, ValidationError
from app.core.logging import get_logger
from app.core.rate_limit import rate_limiter
from app.integrations.openai_client import OpenAIClient
from app.repositories.run_repository import RunRepository
from app.schemas.tools import OutputValue, RunError, RunMeta, RunResponse
from app.services.tool_service import ToolService

logger = get_logger(__name__)


class ToolRunnerService:
    """Service for running tools."""

    def __init__(self):
        self.tool_service = ToolService()
        self.openai_client = OpenAIClient()
        self.run_repository = RunRepository()

    async def run_tool(
        self, tool_id: str, input_data: dict[str, Any], user_id: str
    ) -> RunResponse:
        """
        Run a tool with given input.

        Args:
            tool_id: Tool identifier
            input_data: Input values
            user_id: User identifier

        Returns:
            RunResponse with results
        """
        # Check rate limit
        try:
            rate_limiter.check_rate_limit(user_id)
        except RateLimitError:
            raise

        # Get tool definition
        tool = await self.tool_service.get_tool_by_id(tool_id)
        if not tool:
            raise NotFoundError("Tool", tool_id)

        # Validate input
        self._validate_input(tool, input_data)

        # Create run record
        run_id = await self.run_repository.create_run(
            user_id=user_id,
            tool_id=tool_id,
            input_data=input_data,
        )

        start_time = time.time()

        try:
            # Build prompt
            prompt = self._build_prompt(tool, input_data)

            # Call AI
            result = await self.openai_client.complete(prompt, tool.output_type)

            duration_ms = int((time.time() - start_time) * 1000)

            # Store output
            await self.run_repository.complete_run(
                run_id=run_id,
                status="completed",
                output_data=result,
                meta={
                    "model": settings.openai_model,
                    "tokens_in": result.get("tokens_in"),
                    "tokens_out": result.get("tokens_out"),
                    "duration_ms": duration_ms,
                },
            )

            return RunResponse(
                run_id=run_id,
                status="completed",
                output=OutputValue(type=tool.output_type, value=result["content"]),
                meta=RunMeta(
                    model=settings.openai_model,
                    tokens_in=result.get("tokens_in"),
                    tokens_out=result.get("tokens_out"),
                    duration_ms=duration_ms,
                ),
            )

        except Exception as e:
            logger.error(f"Tool execution failed: {e}", exc_info=True)
            duration_ms = int((time.time() - start_time) * 1000)

            await self.run_repository.complete_run(
                run_id=run_id,
                status="failed",
                output_data=None,
                meta={"duration_ms": duration_ms},
            )

            return RunResponse(
                run_id=run_id,
                status="failed",
                error=RunError(code="EXECUTION_ERROR", message=str(e)),
                meta=RunMeta(duration_ms=duration_ms),
            )

    def _validate_input(self, tool, input_data: dict[str, Any]) -> None:
        """Validate input against tool field definitions."""
        errors = []

        for field in tool.fields:
            value = input_data.get(field.key)

            # Check required
            if field.required and (value is None or value == ""):
                errors.append(f"{field.label} is verplicht")

            if value is None or value == "":
                continue

            # Type-specific validation
            if field.validation:
                if field.validation.min_len and len(str(value)) < field.validation.min_len:
                    errors.append(
                        f"{field.label} moet minimaal {field.validation.min_len} tekens zijn"
                    )
                if field.validation.max_len and len(str(value)) > field.validation.max_len:
                    errors.append(
                        f"{field.label} mag maximaal {field.validation.max_len} tekens zijn"
                    )

        if errors:
            raise ValidationError("Input validatie gefaald", {"errors": errors})

    def _build_prompt(self, tool, input_data: dict[str, Any]) -> str:
        """Build prompt for AI based on tool and input."""
        if tool.id == "summarize":
            text = input_data.get("text", "")
            tone = input_data.get("tone", "Kort")
            return f"""Je bent een assistent die teksten samenvat.

Tekst om samen te vatten:
{text}

Stijl: {tone}

Geef een samenvatting in de gevraagde stijl. Antwoord alleen met de samenvatting, zonder extra uitleg."""

        elif tool.id == "email_writer":
            goal = input_data.get("goal", "")
            context = input_data.get("context", "")
            tone = input_data.get("tone", "Zakelijk")
            language = input_data.get("language", "Nederlands")

            return f"""Je bent een professionele email assistent.

Doel: {goal}
Context: {context}
Toon: {tone}
Taal: {language}

Schrijf een professionele email die het doel bereikt. Gebruik de juiste toon en taal. Antwoord alleen met de email, zonder extra uitleg."""

        else:
            return f"Verwerk de volgende input: {input_data}"

