"""Tool-related schemas."""
from typing import Any, Literal, Optional

from pydantic import BaseModel, Field


class ToolFieldValidation(BaseModel):
    """Field validation rules."""

    min_len: Optional[int] = None
    max_len: Optional[int] = None
    min: Optional[float] = None
    max: Optional[float] = None
    regex: Optional[str] = None


class ToolFieldUI(BaseModel):
    """Field UI hints."""

    step: Optional[float] = None
    multiline: Optional[bool] = None
    helper_text: Optional[str] = None


class ToolField(BaseModel):
    """Tool input field definition."""

    key: str
    label: str
    type: Literal["text", "textarea", "dropdown", "toggle", "slider", "file"]
    required: bool = True
    default: Optional[Any] = None
    placeholder: Optional[str] = None
    options: Optional[list[str]] = None
    validation: Optional[ToolFieldValidation] = None
    ui: Optional[ToolFieldUI] = None


class ToolDefinition(BaseModel):
    """Tool definition schema."""

    id: str
    name: str
    description: str
    category: str
    icon: str
    fields: list[ToolField]
    output_type: Literal["text", "list", "json", "file"]
    ui_hints: Optional[dict[str, Any]] = None


class RunRequest(BaseModel):
    """Tool run request."""

    input: dict[str, Any] = Field(..., description="Input values keyed by field key")


class OutputValue(BaseModel):
    """Output value with type discrimination."""

    type: Literal["text", "list", "json", "file"]
    value: Any


class RunMeta(BaseModel):
    """Run metadata."""

    model: Optional[str] = None
    tokens_in: Optional[int] = None
    tokens_out: Optional[int] = None
    duration_ms: Optional[int] = None


class RunError(BaseModel):
    """Run error information."""

    code: str
    message: str


class RunResponse(BaseModel):
    """Tool run response."""

    run_id: str
    status: Literal["completed", "failed"]
    output: Optional[OutputValue] = None
    error: Optional[RunError] = None
    meta: Optional[RunMeta] = None

