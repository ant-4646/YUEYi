"""Minimal HMAC bearer tokens for the demo backend."""
import base64
import hashlib
import hmac
import json
import time
from typing import Any

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy.orm import Session

from .config import get_settings
from .database import get_db
from .models import User

bearer = HTTPBearer(auto_error=False)
settings = get_settings()


def _sign(payload: bytes) -> str:
    return hmac.new(settings.secret_key.encode(), payload, hashlib.sha256).hexdigest()


def hash_password(password: str) -> str:
    return hashlib.sha256(("yueyi:" + password).encode()).hexdigest()


def create_token(phone: str, role: str = "user", *, admin_authenticated: bool = False) -> str:
    payload = json.dumps({
        "phone": phone, "role": role, "admin_authenticated": admin_authenticated,
        "exp": int(time.time()) + settings.token_ttl_seconds
    }, separators=(",", ":")).encode()
    body = base64.urlsafe_b64encode(payload).decode().rstrip("=")
    return f"{body}.{_sign(payload)}"


def decode_token(token: str) -> dict[str, Any]:
    try:
        body, signature = token.split(".", 1)
        padded = body + "=" * (-len(body) % 4)
        payload = base64.urlsafe_b64decode(padded)
        if not hmac.compare_digest(signature, _sign(payload)):
            raise ValueError("bad signature")
        data: dict[str, Any] = json.loads(payload)
        if int(data["exp"]) < int(time.time()):
            raise ValueError("expired")
        return data
    except Exception as exc:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="登录已失效") from exc


def current_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer),
    db: Session = Depends(get_db),
) -> User:
    if credentials is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="请先登录")
    data = decode_token(credentials.credentials)
    user = db.query(User).filter(User.phone == str(data["phone"])).first()
    if user is None:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="用户不存在")
    return user


def optional_user(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer),
    db: Session = Depends(get_db),
) -> User | None:
    """Allow guests: resolve the user when a token is present, otherwise treat the caller as anonymous."""
    if credentials is None:
        return None
    try:
        data = decode_token(credentials.credentials)
    except HTTPException:
        return None
    return db.query(User).filter(User.phone == str(data["phone"])).first()


def current_admin(
    user: User = Depends(current_user),
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer),
) -> User:
    if credentials is None or user.role != "admin":
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="需要管理员权限")
    if decode_token(credentials.credentials).get("admin_authenticated") is not True:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="需要管理员权限")
    return user
