"""Run history service."""
from typing import List, Optional

from app.repositories.run_repository import RunRepository
from app.schemas.runs import RunMeta, RunRecord
from app.services.tool_service import ToolService


class RunService:
    """Service for managing run history."""

    def __init__(self):
        self.run_repository = RunRepository()
        self.tool_service = ToolService()

    async def get_user_runs(
        self, user_id: str, limit: int = 50, offset: int = 0
    ) -> List[RunRecord]:
        """Get user's run history."""
        runs = await self.run_repository.get_user_runs(user_id, limit, offset)
        tool_cache = {}

        result = []
        for run in runs:
            # Get tool name
            if run.tool_id not in tool_cache:
                tool = await self.tool_service.get_tool_by_id(run.tool_id)
                tool_cache[run.tool_id] = tool.name if tool else run.tool_id
            tool_name = tool_cache[run.tool_id]

            # Parse meta
            meta = None
            if run.meta_json:
                meta = RunMeta(**run.meta_json)

            result.append(
                RunRecord(
                    id=str(run.id),
                    tool_id=run.tool_id,
                    tool_name=tool_name,
                    status=run.status,
                    created_at=run.created_at,
                    completed_at=run.completed_at,
                    meta=meta,
                )
            )

        return result

    async def get_run_by_id(self, run_id: str, user_id: str) -> Optional[RunRecord]:
        """Get run by ID."""
        run = await self.run_repository.get_run_by_id(run_id, user_id)
        if not run:
            return None

        tool = await self.tool_service.get_tool_by_id(run.tool_id)
        tool_name = tool.name if tool else run.tool_id

        # Parse meta
        meta = None
        if run.meta_json:
            meta = RunMeta(**run.meta_json)

        return RunRecord(
            id=str(run.id),
            tool_id=run.tool_id,
            tool_name=tool_name,
            status=run.status,
            created_at=run.created_at,
            completed_at=run.completed_at,
            meta=meta,
        )

