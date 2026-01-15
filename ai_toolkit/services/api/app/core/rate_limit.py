"""Simple in-memory rate limiting."""
from collections import defaultdict
from datetime import datetime, timedelta
from typing import Optional

from app.core.exceptions import RateLimitError


class RateLimiter:
    """In-memory rate limiter per user."""

    def __init__(self, max_requests: int = 30, window_seconds: int = 600):
        """
        Initialize rate limiter.

        Args:
            max_requests: Maximum requests per window
            window_seconds: Time window in seconds (default 10 minutes)
        """
        self.max_requests = max_requests
        self.window_seconds = window_seconds
        self._requests: dict[str, list[datetime]] = defaultdict(list)

    def check_rate_limit(self, user_id: str) -> None:
        """
        Check if user has exceeded rate limit.

        Args:
            user_id: User identifier

        Raises:
            RateLimitError: If rate limit exceeded
        """
        now = datetime.utcnow()
        cutoff = now - timedelta(seconds=self.window_seconds)

        # Clean old requests
        user_requests = self._requests[user_id]
        user_requests[:] = [req for req in user_requests if req > cutoff]

        # Check limit
        if len(user_requests) >= self.max_requests:
            raise RateLimitError(
                f"Rate limit exceeded: {self.max_requests} requests per {self.window_seconds} seconds"
            )

        # Record this request
        user_requests.append(now)

    def reset(self, user_id: Optional[str] = None) -> None:
        """Reset rate limit for user or all users."""
        if user_id:
            self._requests.pop(user_id, None)
        else:
            self._requests.clear()


# Global rate limiter instance
rate_limiter = RateLimiter()

