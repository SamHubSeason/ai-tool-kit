"""Tool run database models."""
import uuid
from datetime import datetime
from typing import Any, Optional

from sqlalchemy import JSON, Column, DateTime, ForeignKey, String, Text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import declarative_base, relationship

Base = declarative_base()


class ToolRun(Base):
    """Tool run record."""

    __tablename__ = "tool_runs"

    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(String, nullable=False, index=True)
    tool_id = Column(String, nullable=False, index=True)
    input_json = Column(JSON, nullable=False)
    status = Column(String, nullable=False, default="running")
    created_at = Column(DateTime, nullable=False, default=datetime.utcnow, index=True)
    completed_at = Column(DateTime, nullable=True)
    meta_json = Column(JSON, nullable=True)

    # Relationship
    output = relationship("ToolRunOutput", back_populates="run", uselist=False)


class ToolRunOutput(Base):
    """Tool run output."""

    __tablename__ = "run_outputs"

    run_id = Column(
        UUID(as_uuid=True),
        ForeignKey("tool_runs.id", ondelete="CASCADE"),
        primary_key=True,
    )
    output_json = Column(JSON, nullable=False)

    # Relationship
    run = relationship("ToolRun", back_populates="output")

