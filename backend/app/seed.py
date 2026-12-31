"""Seed content imported from the HarmonyOS local database."""
import json
from pathlib import Path

from sqlalchemy.orm import Session

from .models import (
    ChatGroup, ChatMessage, CheckIn, Comment, Course, CourseLesson, Event,
    Heritage, MapPlace, Product, User, Workshop,
)
from .config import get_settings
from .security import hash_password

DATA_PATH = Path(__file__).parent / "data" / "seed_content.json"
DATA = json.loads(DATA_PATH.read_text(encoding="utf-8"))

PRODUCTS = [
    {"id": 1, "name": "广彩瓷盘 · 成品", "category": "成品", "price": 16800, "cover": "images/covers/guangcai.png", "stock": 10},
    {"id": 2, "name": "广绣团扇 · 成品", "category": "成品", "price": 12800, "cover": "images/covers/guangxiu.png", "stock": 10},
    {"id": 3, "name": "广绣绣绷 · 半成品", "category": "半成品", "price": 6800, "cover": "images/covers/guangxiu.png", "stock": 20},
    {"id": 4, "name": "狮头扎作 · 半成品", "category": "半成品", "price": 9800, "cover": "images/covers/lionhead.png", "stock": 8},
    {"id": 5, "name": "广绣绣绷 + 绷架", "category": "工具共享", "price": 0, "cover": "images/icons/tool_line.png", "stock": 5},
    {"id": 6, "name": "拉坯机", "category": "工具共享", "price": 0, "cover": "images/icons/tool_line.png", "stock": 2},
]


def seed(db: Session) -> None:
    for item in DATA.get("SEED_HERITAGE", []):
        db.merge(Heritage(
            id=item["id"], title=item["title"], category=item.get("category", ""),
            region=item.get("region", ""), cover=item.get("cover", ""),
            intro=item.get("intro", ""), material_name=item.get("materialName", ""),
            purchase_url=item.get("purchaseUrl", ""), address=item.get("address", ""),
        ))
    for item in DATA.get("SEED_EVENTS", []):
        db.merge(Event(
            id=item["id"], title=item["title"], category=item.get("category", ""),
            start_date=item.get("startDate", ""), end_date=item.get("endDate", ""),
            address=item.get("address", ""), cover=item.get("cover", ""),
            intro=item.get("description", ""),
        ))
    for item in DATA.get("SEED_WORKSHOPS", []):
        db.merge(Workshop(
            id=item["id"], name=item["name"], heritage_id=item.get("heritageId", 0),
            cover=item.get("cover", ""), address=item.get("address", ""),
            intro=item.get("intro", ""), lat=item.get("lat", 0), lng=item.get("lng", 0),
        ))
    for item in DATA.get("SEED_PLACES", []):
        db.merge(MapPlace(
            id=item["id"], name=item["name"], category=item.get("category", ""),
            address=item.get("address", ""), lat=item.get("lat", 0), lng=item.get("lng", 0),
            description=item.get("description", ""), heritage_id=item.get("heritageId", 0),
        ))
    for item in DATA.get("SEED_COURSES", []):
        db.merge(Course(
            id=item["id"], heritage_id=item.get("heritageId", 0), title=item["title"],
            subtitle=item.get("subtitle", ""), cover=item.get("cover", ""),
            lecturer=item.get("lecturer", ""), level=item.get("level", ""),
            lesson_count=item.get("lessonCount", 0), total_minutes=item.get("totalMinutes", 0),
            intro=item.get("intro", ""),
        ))
    for item in DATA.get("SEED_COURSE_LESSONS", []):
        db.merge(CourseLesson(
            id=item["id"], course_id=item.get("courseId", 0), title=item["title"],
            video=item.get("video", ""), start_sec=item.get("startSec", 0),
            end_sec=item.get("endSec", 0), duration=item.get("duration", ""),
            sort=item.get("sort", 0),
        ))
    for item in DATA.get("SEED_COMMENTS", []):
        db.merge(Comment(
            id=item["id"], heritage_id=item.get("heritageId", 0),
            user_name=item.get("userName", ""), avatar=item.get("avatar", ""),
            content=item.get("content", ""), created_at=item.get("createdAt", 0),
        ))
    for item in DATA.get("SEED_CHECKINS", []):
        db.merge(CheckIn(
            id=item["id"], poi_name=item.get("poiName", ""), photo=item.get("photo", ""),
            caption=item.get("caption", ""), address=item.get("address", ""),
            lat=item.get("lat", 0), lng=item.get("lng", 0),
            created_at=item.get("createdAt", 0), is_mine=1 if item.get("isMine") else 0,
        ))
    for item in DATA.get("SEED_GROUPS", []):
        db.merge(ChatGroup(
            id=item["id"], name=item["name"], type=item.get("type", ""),
            cover=item.get("cover", ""), member_count=item.get("memberCount", 0),
            last_message=item.get("lastMessage", ""), last_time=item.get("lastTime", ""),
        ))
    for item in DATA.get("SEED_CHAT_MESSAGES", []):
        db.merge(ChatMessage(
            id=item["id"], group_id=item.get("groupId", 0), user_name=item.get("userName", ""),
            avatar=item.get("avatar", ""), content=item.get("content", ""),
            created_at=item.get("createdAt", 0), is_mine=1 if item.get("isMine") else 0,
        ))
    for item in PRODUCTS:
        db.merge(Product(**item))

    password = get_settings().admin_password
    admin = db.query(User).filter(User.phone == "13900000000").first()
    if password and (len(password) < 12 or password == "admin123"):
        raise ValueError("ADMIN_PASSWORD must be at least 12 characters")
    if admin is None:
        db.add(User(phone="13900000000", nickname="粤遗管理员", role="admin",
                    password_hash=hash_password(password) if password else ""))
    elif admin.role == "admin":
        if password:
            admin.password_hash = hash_password(password)
        elif admin.password_hash == hash_password("admin123"):
            admin.password_hash = ""
    elif password:
        raise ValueError("Reserved admin phone already belongs to a non-admin user")
    db.commit()
