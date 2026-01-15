"""Run history schemas."""
from datetime import datetime
from typing import Any, Optional

from pydantic import BaseModel

from app.schemas.tools import OutputValue, RunMeta


class RunRecord(BaseModel):
    """Run record for history."""

    id: str
    tool_id: str
    tool_name: str
    status: str
    created_at: datetime
    completed_at: Optional[datetime] = None
    meta: Optional[RunMeta] = None

