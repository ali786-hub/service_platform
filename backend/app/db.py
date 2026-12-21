from contextlib import contextmanager
from typing import Iterator, Optional

from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

from .config import settings

_pool: Optional[ConnectionPool] = None


def init_pool() -> None:
    """Initialize the PostgreSQL connection pool if DATABASE_URL is configured."""
    global _pool
    if settings.database_url and _pool is None:
        _pool = ConnectionPool(
            conninfo=settings.database_url,
            min_size=1,
            max_size=4,
            timeout=8,
            kwargs={"row_factory": dict_row, "options": f"-c search_path={settings.database_schema}"},
            open=True,
        )


def close_pool() -> None:
    global _pool
    if _pool is not None:
        _pool.close()
        _pool = None


@contextmanager
def get_db() -> Iterator:
    if _pool is None:
        raise RuntimeError(
            "DATABASE_URL is not configured. Copy backend/.env.example to backend/.env "
            "and set your PostgreSQL connection string."
        )
    with _pool.connection() as conn:
        yield conn
