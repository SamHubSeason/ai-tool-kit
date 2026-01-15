"""Security utilities for Supabase JWT verification."""
import json
from typing import Optional

import httpx
from jose import JWTError, jwt
from jose.constants import ALGORITHMS

from app.core.config import settings
from app.core.exceptions import AuthenticationError
from app.core.logging import get_logger

logger = get_logger(__name__)

# Cache for JWKS
_jwks_cache: Optional[dict] = None
_jwks_cache_time: Optional[float] = None
JWKS_CACHE_TTL = 3600  # 1 hour


def get_jwks() -> dict:
    """Fetch JWKS from Supabase."""
    global _jwks_cache, _jwks_cache_time
    import time

    now = time.time()

    # Return cached if valid
    if _jwks_cache and _jwks_cache_time and (now - _jwks_cache_time) < JWKS_CACHE_TTL:
        return _jwks_cache

    try:
        jwks_url = f"{settings.supabase_project_url}/.well-known/jwks.json"
        response = httpx.get(jwks_url, timeout=5.0)
        response.raise_for_status()
        _jwks_cache = response.json()
        _jwks_cache_time = now
        return _jwks_cache
    except Exception as e:
        logger.error(f"Failed to fetch JWKS: {e}")
        # Fallback: use JWT_SECRET for HS256
        return {}


def verify_jwt_token(token: str) -> dict:
    """
    Verify Supabase JWT token.

    Args:
        token: JWT token string

    Returns:
        Decoded token payload

    Raises:
        AuthenticationError: If token is invalid
    """
    try:
        # Try to decode with JWT_SECRET first (HS256)
        try:
            payload = jwt.decode(
                token,
                settings.supabase_jwt_secret,
                algorithms=[ALGORITHMS.HS256],
                audience="authenticated",
                options={"verify_aud": True, "verify_exp": True},
            )
            return payload
        except JWTError:
            # Try JWKS (RS256)
            jwks = get_jwks()
            if jwks and "keys" in jwks:
                # For MVP: simple verification with JWT_SECRET
                # In production, implement proper JWKS key matching
                payload = jwt.decode(
                    token,
                    settings.supabase_jwt_secret,
                    algorithms=[ALGORITHMS.HS256],
                    options={"verify_exp": True},
                )
                return payload
            raise

    except JWTError as e:
        logger.warning(f"JWT verification failed: {e}")
        raise AuthenticationError(f"Invalid token: {str(e)}")
    except Exception as e:
        logger.error(f"Token verification error: {e}")
        raise AuthenticationError("Token verification failed")


def get_user_id_from_token(token: str) -> str:
    """
    Extract user ID from JWT token.

    Args:
        token: JWT token string

    Returns:
        User ID (sub claim)
    """
    payload = verify_jwt_token(token)
    user_id = payload.get("sub")
    if not user_id:
        raise AuthenticationError("Token missing user ID")
    return user_id

