"""Run repository for database access."""
import uuid
from datetime import datetime
from typing import Any, Optional

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.models.tool_runs import ToolRun, ToolRunOutput
from app.db.session import AsyncSessionLocal
from app.schemas.tools import RunMeta


class RunRepository:
    """Repository for tool runs."""

    async def _get_session(self) -> AsyncSession:
        """Get database session."""
        return AsyncSessionLocal()

    async def create_run(
        self, user_id: str, tool_id: str, input_data: dict[str, Any]
    ) -> str:
        """
        Create a new run record.

        Returns:
            Run ID as string
        """
        async with AsyncSessionLocal() as session:
            run = ToolRun(
                user_id=user_id,
                tool_id=tool_id,
                input_json=input_data,
                status="running",
            )
            session.add(run)
            await session.commit()
            await session.refresh(run)
            return str(run.id)

    async def complete_run(
        self,
        run_id: str,
        status: str,
        output_data: Optional[dict[str, Any]],
        meta: Optional[dict[str, Any]],
    ) -> None:
        """Complete a run with output and metadata."""
        async with AsyncSessionLocal() as session:
            # Get run
            result = await session.execute(
                select(ToolRun).where(ToolRun.id == uuid.UUID(run_id))
            )
            run = result.scalar_one_or_none()

            if not run:
                return

            # Update run
            run.status = status
            run.completed_at = datetime.utcnow()
            run.meta_json = meta

            # Store output if provided
            if output_data:
                output = ToolRunOutput(
                    run_id=run.id,
                    output_json=output_data,
                )
                session.add(output)

            await session.commit()

    async def get_user_runs(
        self, user_id: str, limit: int = 50, offset: int = 0
    ) -> list[ToolRun]:
        """Get user's runs."""
        async with AsyncSessionLocal() as session:
            result = await session.execute(
                select(ToolRun)
                .where(ToolRun.user_id == user_id)
                .order_by(ToolRun.created_at.desc())
                .limit(limit)
                .offset(offset)
            )
            return list(result.scalars().all())

    async def get_run_by_id(self, run_id: str, user_id: str) -> Optional[ToolRun]:
        """Get run by ID (user-scoped)."""
        async with AsyncSessionLocal() as session:
            result = await session.execute(
                select(ToolRun).where(
                    ToolRun.id == uuid.UUID(run_id),
                    ToolRun.user_id == user_id,
                )
            )
            return result.scalar_one_or_none()

