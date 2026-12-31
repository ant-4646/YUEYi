"""FastAPI application entrypoint."""
from contextlib import asynccontextmanager
from collections.abc import AsyncIterator

from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import RedirectResponse
from fastapi.staticfiles import StaticFiles
from sqlalchemy import inspect, text

from .api import router
from .config import get_settings
from .database import Base, SessionLocal, engine
from .seed import seed

settings = get_settings()


@asynccontextmanager
async def lifespan(_: FastAPI) -> AsyncIterator[None]:
    Base.metadata.create_all(bind=engine)
    # Lightweight compatibility migration for existing demo databases.
    with engine.begin() as conn:
        columns = {column["name"] for column in inspect(conn).get_columns("users")}
        if "role" not in columns:
            conn.execute(text("ALTER TABLE users ADD COLUMN role VARCHAR(32) DEFAULT 'user'"))
        if "password_hash" not in columns:
            conn.execute(text("ALTER TABLE users ADD COLUMN password_hash VARCHAR(128) DEFAULT ''"))
        if "details" not in {column["name"] for column in inspect(conn).get_columns("workshop_submissions")}:
            conn.execute(text("ALTER TABLE workshop_submissions ADD COLUMN details JSON"))
        # Workshop contact and privacy columns (contact-workshop / callback feature)
        workshop_columns = {column["name"] for column in inspect(conn).get_columns("workshops")}
        if "contact_name" not in workshop_columns:
            conn.execute(text("ALTER TABLE workshops ADD COLUMN contact_name VARCHAR(64) DEFAULT ''"))
        if "phone" not in workshop_columns:
            conn.execute(text("ALTER TABLE workshops ADD COLUMN phone VARCHAR(32) DEFAULT ''"))
        if "online" not in workshop_columns:
            conn.execute(text("ALTER TABLE workshops ADD COLUMN online VARCHAR(255) DEFAULT ''"))
        if "wechat" not in workshop_columns:
            conn.execute(text("ALTER TABLE workshops ADD COLUMN wechat VARCHAR(64) DEFAULT ''"))
        if "email" not in workshop_columns:
            conn.execute(text("ALTER TABLE workshops ADD COLUMN email VARCHAR(128) DEFAULT ''"))
        conn.execute(text(
            "CREATE UNIQUE INDEX IF NOT EXISTS uq_tickets_user_event ON tickets (user_id, event_id)"
        ))
    with SessionLocal() as db:
        seed(db)
    yield


app = FastAPI(title=settings.app_name, version="0.1.0", lifespan=lifespan)
origins = [item.strip() for item in settings.cors_origins.split(",") if item.strip()]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins or ["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(router, prefix=settings.api_prefix)

static_dir = Path(__file__).parent / "static"
app.mount("/admin", StaticFiles(directory=static_dir, html=True), name="admin")


@app.get("/")
def root() -> dict[str, str]:
    return {"name": settings.app_name, "docs": "/docs", "api": settings.api_prefix, "admin": "/admin/"}


@app.get("/admin")
def admin_redirect() -> RedirectResponse:
    return RedirectResponse(url="/admin/")
