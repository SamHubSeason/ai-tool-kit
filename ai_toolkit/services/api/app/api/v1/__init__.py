"""API v1 router."""
from fastapi import APIRouter

from app.api.v1 import tools, runs

router = APIRouter()

router.include_router(tools.router, prefix="/tools", tags=["tools"])
router.include_router(runs.router, prefix="/runs", tags=["runs"])

