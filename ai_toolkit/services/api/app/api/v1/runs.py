"""Runs history API endpoints."""
from typing import List, Optional

from fastapi import APIRouter, Depends, HTTPException, Header

from app.core.security import get_user_id_from_token
from app.schemas.runs import RunRecord
from app.services.run_service import RunService

router = APIRouter()


def get_current_user_id(authorization: Optional[str] = Header(None, alias="Authorization")) -> str:
    """Extract user ID from Authorization header."""
    if not authorization or not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Missing or invalid authorization")
    token = authorization.replace("Bearer ", "")
    return get_user_id_from_token(token)


@router.get("", response_model=List[RunRecord])
async def list_runs(
    user_id: str = Depends(get_current_user_id),
    limit: int = 50,
    offset: int = 0,
):
    """Get user's run history."""
    service = RunService()
    return await service.get_user_runs(user_id, limit=limit, offset=offset)


@router.get("/{run_id}", response_model=RunRecord)
async def get_run(
    run_id: str,
    user_id: str = Depends(get_current_user_id),
):
    """Get run by ID."""
    service = RunService()
    run = await service.get_run_by_id(run_id, user_id)
    if not run:
        raise HTTPException(status_code=404, detail="Run not found")
    return run

