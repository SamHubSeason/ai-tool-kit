"""Tools API endpoints."""
from typing import List, Optional

from fastapi import APIRouter, Depends, HTTPException, Header

from app.core.exceptions import NotFoundError
from app.core.security import get_user_id_from_token
from app.schemas.tools import RunRequest, RunResponse, ToolDefinition
from app.services.tool_runner import ToolRunnerService
from app.services.tool_service import ToolService

router = APIRouter()


def get_current_user_id(authorization: Optional[str] = Header(None, alias="Authorization")) -> str:
    """Extract user ID from Authorization header."""
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Missing or invalid authorization")
    token = authorization.replace("Bearer ", "")
    return get_user_id_from_token(token)


@router.get("", response_model=List[ToolDefinition])
async def list_tools():
    """Get all available tools."""
    service = ToolService()
    return await service.get_all_tools()


@router.get("/{tool_id}", response_model=ToolDefinition)
async def get_tool(tool_id: str):
    """Get tool by ID."""
    service = ToolService()
    tool = await service.get_tool_by_id(tool_id)
    if not tool:
        raise NotFoundError("Tool", tool_id)
    return tool


@router.post("/{tool_id}/run", response_model=RunResponse)
async def run_tool(
    tool_id: str,
    request: RunRequest,
    user_id: str = Depends(get_current_user_id),
):
    """Run a tool with given input."""
    runner = ToolRunnerService()
    return await runner.run_tool(tool_id, request.input, user_id)

