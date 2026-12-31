"""API routes for the YueYi demo backend."""
import base64
import json
import os
import subprocess
import tempfile
import wave
from datetime import datetime
from typing import Annotated, Any
from uuid import uuid4

import httpx
from fastapi.concurrency import run_in_threadpool
from fastapi import APIRouter, Depends, File, HTTPException, Query, UploadFile, status
from pydantic import AliasChoices, BaseModel, Field
from sqlalchemy import update
from sqlalchemy.dialects.postgresql import insert as postgres_insert
from sqlalchemy.dialects.sqlite import insert as sqlite_insert
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from .config import get_settings
from .database import get_db
from .models import (
    CartItem, ChatGroup, ChatMessage, CheckIn, Comment, Course, CourseLesson,
    CreatorApplication, Event, Heritage, MapPlace, Product, Ticket, User, Workshop,
    WorkshopSubmission, WorkshopCallRequest,
)
from .security import create_token, current_admin, current_user, hash_password, optional_user

router = APIRouter()
settings = get_settings()


class LoginIn(BaseModel):
    phone: str = Field(pattern=r"^1[0-9]{10}$")
    code: str = Field(min_length=4, max_length=8)


class TicketIn(BaseModel):
    event_id: int
    amount: int = Field(default=0, ge=0)


class CartIn(BaseModel):
    product_id: int = Field(validation_alias=AliasChoices('productId', 'product_id'))
    quantity: int = Field(default=1, ge=1, le=99)


class AgentIn(BaseModel):
    text: str = Field(min_length=1, max_length=500)
    user_id: int | None = None


class CreatorApplyIn(BaseModel):
    intro: str = Field(min_length=10, max_length=1000)


class WorkshopDetailsIn(BaseModel):
    category: str = Field(default="", max_length=64)
    submit_type: str = Field(default="", max_length=32)
    event_start: str = Field(default="", max_length=64)
    event_end: str = Field(default="", max_length=64)
    recurrence: str = Field(default="", max_length=255)


class WorkshopReportIn(BaseModel):
    name: str = Field(min_length=2, max_length=128)
    address: str = Field(min_length=4, max_length=255)
    contact: str = Field(default="", max_length=64)
    intro: str = Field(min_length=10, max_length=1000)
    heritage_id: int = 0
    cover: str = Field(default="", max_length=255)
    details: WorkshopDetailsIn = Field(default_factory=WorkshopDetailsIn)


class WorkshopApprovalIn(BaseModel):
    lat: float = Field(ge=-90, le=90, allow_inf_nan=False)
    lng: float = Field(ge=-180, le=180, allow_inf_nan=False)


class AdminLoginIn(BaseModel):
    phone: str = Field(min_length=11, max_length=20)
    password: str = Field(min_length=6, max_length=128)


def _heritage_dict(item: Heritage) -> dict[str, Any]:
    return {
        "id": item.id, "title": item.title, "category": item.category, "region": item.region,
        "cover": item.cover, "intro": item.intro, "materialName": item.material_name,
        "purchaseUrl": item.purchase_url, "address": item.address,
    }


def _event_dict(item: Event) -> dict[str, Any]:
    return {
        "id": item.id, "title": item.title, "category": item.category,
        "startDate": item.start_date, "endDate": item.end_date,
        "address": item.address, "cover": item.cover, "intro": item.intro,
    }


def _product_dict(item: Product) -> dict[str, Any]:
    return {
        "id": item.id, "name": item.name, "category": item.category,
        "price": item.price, "priceText": ("免费" if item.price == 0 else f"¥{item.price / 100:.0f}"),
        "cover": item.cover, "stock": item.stock,
    }


def _ticket_dict(item: Ticket) -> dict[str, Any]:
    return {
        "id": item.id, "eventId": item.event_id, "eventTitle": item.event_title,
        "eventDate": item.event_date, "address": item.address, "amount": item.amount,
        "code": item.code, "status": item.status, "createdAt": item.created_at.isoformat(),
    }


@router.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok", "service": settings.app_name}


@router.post("/auth/code")
def send_code(payload: dict[str, str]) -> dict[str, Any]:
    phone = payload.get("phone", "").strip()
    if len(phone) != 11 or not phone.startswith("1") or not phone.isascii() or not phone.isdigit():
        raise HTTPException(status_code=400, detail="请输入 11 位手机号")
    # Demo only. Replace with a real SMS provider and rate limiting in production.
    return {"ok": True, "demoCode": "123456", "message": "演示环境验证码为 123456"}


@router.post("/auth/login")
def login(payload: LoginIn, db: Session = Depends(get_db)) -> dict[str, Any]:
    if payload.code != "123456":
        raise HTTPException(status_code=400, detail="验证码错误（演示码 123456）")
    user = db.query(User).filter(User.phone == payload.phone).first()
    if user is not None and user.role == "admin":
        raise HTTPException(status_code=403, detail="管理员请使用后台登录")
    if user is None:
        user = User(phone=payload.phone, nickname="粤遗用户" + payload.phone[-4:])
        db.add(user)
        db.commit()
        db.refresh(user)
    return {
        "token": create_token(user.phone, user.role or "user"),
        "user": {"id": user.id, "phone": user.phone, "nickname": user.nickname, "role": user.role or "user"}
    }


@router.post("/admin/login")
def admin_login(payload: AdminLoginIn, db: Session = Depends(get_db)) -> dict[str, Any]:
    user = db.query(User).filter(User.phone == payload.phone).first()
    if user is None or user.role != "admin" or user.password_hash != hash_password(payload.password):
        raise HTTPException(status_code=401, detail="管理员账号或密码错误")
    return {
        "token": create_token(user.phone, "admin", admin_authenticated=True),
        "admin": {"id": user.id, "nickname": user.nickname, "role": "admin"}
    }


@router.get("/heritage")
def list_heritage(
    q: str = Query(default=""), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    query = db.query(Heritage)
    if q.strip():
        like = f"%{q.strip()}%"
        query = query.filter(Heritage.title.like(like) | Heritage.category.like(like) | Heritage.region.like(like))
    return [_heritage_dict(item) for item in query.order_by(Heritage.id).all()]


@router.get("/heritage/{item_id}")
def get_heritage(item_id: int, db: Session = Depends(get_db)) -> dict[str, Any]:
    item = db.get(Heritage, item_id)
    if item is None:
        raise HTTPException(status_code=404, detail="非遗项目不存在")
    return _heritage_dict(item)


@router.get("/events")
def list_events(db: Session = Depends(get_db)) -> list[dict[str, Any]]:
    return [_event_dict(item) for item in db.query(Event).order_by(Event.start_date).all()]


@router.get("/tickets")
def list_tickets(
    user: User = Depends(current_user), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    rows = db.query(Ticket).filter(Ticket.user_id == user.id).order_by(Ticket.created_at.desc()).all()
    return [_ticket_dict(item) for item in rows]


@router.post("/tickets", status_code=status.HTTP_201_CREATED)
def create_ticket(
    payload: TicketIn, user: User = Depends(current_user), db: Session = Depends(get_db)
) -> dict[str, Any]:
    event = db.get(Event, payload.event_id)
    if event is None:
        raise HTTPException(status_code=404, detail="活动不存在")
    exists = db.query(Ticket).filter(Ticket.user_id == user.id, Ticket.event_id == event.id).first()
    if exists is not None:
        raise HTTPException(status_code=409, detail="这个活动已经预约过了")
    code = f"YY{uuid4().hex}"
    ticket = Ticket(
        user_id=user.id, event_id=event.id, event_title=event.title, event_date=event.start_date,
        address=event.address, amount=payload.amount, code=code,
    )
    db.add(ticket)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        if db.query(Ticket).filter_by(user_id=user.id, event_id=event.id).first() is not None:
            raise HTTPException(status_code=409, detail="这个活动已经预约过了")
        raise
    db.refresh(ticket)
    return _ticket_dict(ticket)


@router.get("/courses")
def list_courses(db: Session = Depends(get_db)) -> list[dict[str, Any]]:
    return [{
        "id": c.id, "heritageId": c.heritage_id, "title": c.title, "subtitle": c.subtitle,
        "cover": c.cover, "lecturer": c.lecturer, "level": c.level,
        "lessonCount": c.lesson_count, "totalMinutes": c.total_minutes, "intro": c.intro,
    } for c in db.query(Course).order_by(Course.id).all()]


@router.get("/courses/{course_id}/lessons")
def list_lessons(course_id: int, db: Session = Depends(get_db)) -> list[dict[str, Any]]:
    return [{
        "id": x.id, "courseId": x.course_id, "title": x.title, "video": x.video,
        "startSec": x.start_sec, "endSec": x.end_sec, "duration": x.duration, "sort": x.sort,
    } for x in db.query(CourseLesson).filter(
        CourseLesson.course_id == course_id).order_by(CourseLesson.sort).all()]


def _mask_phone(value: str) -> str:
    """Mask a phone number: keep the first 3 and last 4 digits, hide the rest."""
    text = (value or "").strip()
    if len(text) < 8:
        return text
    return text[:3] + "****" + text[-4:]


@router.get("/workshops")
def list_workshops(db: Session = Depends(get_db)) -> list[dict[str, Any]]:
    # Privacy: the public endpoint returns only the masked number and public online accounts;
    # phone, WeChat and email stay on the server.
    return [{
        "id": w.id, "name": w.name, "heritageId": w.heritage_id, "cover": w.cover,
        "address": w.address, "intro": w.intro, "lat": w.lat, "lng": w.lng,
        "contactName": w.contact_name, "phoneMasked": _mask_phone(w.phone),
        "online": w.online,
    } for w in db.query(Workshop).order_by(Workshop.id).all()]


class CallRequestIn(BaseModel):
    phone: str = Field(min_length=7, max_length=20)
    note: str = Field(default="", max_length=200)


@router.post("/workshops/{workshop_id}/call-request")
def request_workshop_call(
    workshop_id: int, payload: CallRequestIn,
    user: User | None = Depends(optional_user), db: Session = Depends(get_db)
) -> dict[str, Any]:
    """Request a callback without exposing the owner's number; the platform forwards it to the workshop."""
    workshop = db.get(Workshop, workshop_id)
    if workshop is None:
        raise HTTPException(status_code=404, detail="工坊不存在")
    phone = payload.phone.strip()
    if len(phone) < 7:
        raise HTTPException(status_code=422, detail="请填写有效的回电号码")
    row = WorkshopCallRequest(
        workshop_id=workshop.id, workshop_name=workshop.name,
        user_phone=phone, note=payload.note.strip(),
        status="pending", created_at=datetime.utcnow(),
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    return {
        "id": row.id, "status": row.status,
        "workshopName": workshop.name,
        "maskedPhone": _mask_phone(phone),
        "message": "已提交回电请求，工坊会尽快联系您",
    }


@router.get("/workshops/{workshop_id}/call-requests")
def workshop_call_requests(
    workshop_id: int, user: User | None = Depends(optional_user), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    /** Workshop-owner view: list the call requests this workshop has received */
    workshop = db.get(Workshop, workshop_id)
    if workshop is None:
        raise HTTPException(status_code=404, detail="工坊不存在")
    rows = db.query(WorkshopCallRequest).filter(
        WorkshopCallRequest.workshop_id == workshop_id
    ).order_by(WorkshopCallRequest.id.desc()).all()
    return [{
        "id": x.id, "workshopId": x.workshop_id, "workshopName": x.workshop_name,
        "userPhone": x.user_phone, "note": x.note, "status": x.status,
        "createdAt": x.created_at.isoformat() if x.created_at else "",
    } for x in rows]


@router.post("/workshops/{workshop_id}/call-requests/{request_id}/done")
def workshop_call_request_done(
    workshop_id: int, request_id: int,
    user: User | None = Depends(optional_user), db: Session = Depends(get_db)
) -> dict[str, str]:
    /** Mark a request as handled after the workshop calls back */
    row = db.get(WorkshopCallRequest, request_id)
    if row is None or row.workshop_id != workshop_id:
        raise HTTPException(status_code=404, detail="回电请求不存在")
    row.status = "done"
    db.commit()
    return {"status": "done"}


@router.get("/admin/call-requests")
def admin_call_requests(
    _: None = Depends(current_admin), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    rows = db.query(WorkshopCallRequest).order_by(WorkshopCallRequest.id.desc()).all()
    return [{
        "id": x.id, "workshopId": x.workshop_id, "workshopName": x.workshop_name,
        "userPhone": x.user_phone, "note": x.note, "status": x.status,
        "createdAt": x.created_at.isoformat() if x.created_at else "",
    } for x in rows]


@router.post("/admin/call-requests/{request_id}/done")
def admin_call_request_done(
    request_id: int, _: None = Depends(current_admin), db: Session = Depends(get_db)
) -> dict[str, str]:
    row = db.get(WorkshopCallRequest, request_id)
    if row is None:
        raise HTTPException(status_code=404, detail="回电请求不存在")
    row.status = "done"
    db.commit()
    return {"status": "done"}


@router.post("/workshops/report")
def report_workshop(
    payload: WorkshopReportIn, user: User = Depends(current_user), db: Session = Depends(get_db)
) -> dict[str, Any]:
    row = WorkshopSubmission(
        user_id=user.id, name=payload.name, heritage_id=payload.heritage_id,
        address=payload.address, contact=payload.contact, intro=payload.intro,
        cover=payload.cover, status="pending", details=payload.details.model_dump()
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    return {"id": row.id, "status": row.status}


@router.get("/workshops/my-reports")
def my_workshop_reports(
    user: User = Depends(current_user), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    return [{
        "id": x.id, "name": x.name, "address": x.address, "contact": x.contact,
        "intro": x.intro, "status": x.status,
        "createdAt": x.created_at.isoformat() if x.created_at else "",
    } for x in db.query(WorkshopSubmission).filter(
        WorkshopSubmission.user_id == user.id).order_by(WorkshopSubmission.id.desc()).all()]


@router.get("/places")
def list_places(db: Session = Depends(get_db)) -> list[dict[str, Any]]:
    return [{
        "id": p.id, "name": p.name, "category": p.category, "address": p.address,
        "lat": p.lat, "lng": p.lng, "description": p.description, "heritageId": p.heritage_id,
    } for p in db.query(MapPlace).order_by(MapPlace.id).all()]


@router.get("/comments")
def list_comments(
    heritage_id: int = Query(default=0), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    query = db.query(Comment)
    if heritage_id > 0:
        query = query.filter(Comment.heritage_id == heritage_id)
    return [{
        "id": c.id, "heritageId": c.heritage_id, "userName": c.user_name,
        "avatar": c.avatar, "content": c.content, "createdAt": c.created_at,
    } for c in query.order_by(Comment.created_at).all()]


@router.get("/checkins")
def list_checkins(db: Session = Depends(get_db)) -> list[dict[str, Any]]:
    return [{
        "id": c.id, "poiName": c.poi_name, "photo": c.photo, "caption": c.caption,
        "address": c.address, "lat": c.lat, "lng": c.lng,
        "createdAt": c.created_at, "isMine": bool(c.is_mine),
    } for c in db.query(CheckIn).order_by(CheckIn.created_at.desc()).all()]


@router.get("/groups")
def list_groups(user: User = Depends(current_user), db: Session = Depends(get_db)) -> list[dict[str, Any]]:
    return [{
        "id": g.id, "name": g.name, "type": g.type, "cover": g.cover,
        "memberCount": g.member_count, "lastMessage": g.last_message, "lastTime": g.last_time,
    } for g in db.query(ChatGroup).order_by(ChatGroup.id).all()]


@router.get("/groups/{group_id}/messages")
def list_group_messages(
    group_id: int, user: User = Depends(current_user), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    return [{
        "id": m.id, "groupId": m.group_id, "userName": m.user_name, "avatar": m.avatar,
        "content": m.content, "createdAt": m.created_at, "isMine": bool(m.is_mine),
    } for m in db.query(ChatMessage).filter(
        ChatMessage.group_id == group_id).order_by(ChatMessage.created_at).all()]


@router.get("/products")
def list_products(
    category: str = Query(default=""), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    query = db.query(Product)
    if category.strip():
        query = query.filter(Product.category == category.strip())
    return [_product_dict(item) for item in query.order_by(Product.id).all()]


@router.get("/cart")
def list_cart(user: User = Depends(current_user), db: Session = Depends(get_db)) -> dict[str, Any]:
    rows = db.query(CartItem).filter(CartItem.user_id == user.id).order_by(CartItem.created_at.desc()).all()
    items = [{
        "id": row.id, "productId": row.product_id, "name": row.product.name,
        "category": row.product.category, "price": row.product.price,
        "quantity": row.quantity, "cover": row.product.cover,
        "subtotal": row.product.price * row.quantity,
    } for row in rows]
    return {"items": items, "total": sum(item["subtotal"] for item in items)}


@router.post("/cart", status_code=status.HTTP_201_CREATED)
def add_cart(
    payload: CartIn, user: User = Depends(current_user), db: Session = Depends(get_db)
) -> dict[str, Any]:
    product = db.get(Product, payload.product_id)
    if product is None:
        raise HTTPException(status_code=404, detail="商品不存在")
    insert = sqlite_insert if db.get_bind().dialect.name == "sqlite" else postgres_insert
    stmt = insert(CartItem).values(user_id=user.id, product_id=product.id, quantity=payload.quantity)
    quantity = db.execute(stmt.on_conflict_do_update(
        index_elements=[CartItem.user_id, CartItem.product_id],
        set_={"quantity": CartItem.quantity + stmt.excluded.quantity},
    ).returning(CartItem.quantity)).scalar_one()
    db.commit()
    return {"ok": True, "productId": payload.product_id, "quantity": quantity}


@router.delete("/cart/{item_id}")
def remove_cart(
    item_id: int, user: User = Depends(current_user), db: Session = Depends(get_db)
) -> dict[str, bool]:
    row = db.get(CartItem, item_id)
    if row is None or row.user_id != user.id:
        raise HTTPException(status_code=404, detail="购物车条目不存在")
    db.delete(row)
    db.commit()
    return {"ok": True}


def _agent_reply(text: str) -> dict[str, str]:
    value = text.strip()
    if any(word in value for word in ("买", "支付", "付款")):
        return {"reply": "我不能操作付款，购买需要您自己确认。", "action": "refusePay", "payload": "", "risk": "forbidden"}
    if any(word in value for word in ("门票", "入场码", "预约")):
        return {"reply": "为您打开我的门票。", "action": "openTickets", "payload": "", "risk": "navigate"}
    if any(word in value for word in ("课程", "学习", "视频")):
        return {"reply": "为您打开非遗课程。", "action": "openVideos", "payload": "", "risk": "navigate"}
    if any(word in value for word in ("地图", "工坊", "带我去")):
        return {"reply": "好，为您打开地图。", "action": "openMap", "payload": "", "risk": "navigate"}
    if any(word in value for word in ("新增工坊", "补充非遗", "推荐非遗")):
        return {"reply": "好，打开补充非遗。", "action": "openSubmit", "payload": "", "risk": "navigate"}
    for keyword in ("广绣", "广彩", "木雕", "醒狮", "粤剧", "香云纱"):
        if keyword in value:
            return {"reply": f"为您打开{keyword}。", "action": "openHeritage", "payload": keyword, "risk": "navigate"}
    return {"reply": "我没听清。您可以说：看广绣、打开地图、打开门票。", "action": "none", "payload": "", "risk": "read"}


@router.get("/creator/status")
def creator_status(user: User = Depends(current_user), db: Session = Depends(get_db)) -> dict[str, str]:
    row = db.query(CreatorApplication).filter(CreatorApplication.user_id == user.id).first()
    return {"status": row.status if row is not None else "none"}


@router.post("/creator/apply")
def creator_apply(
    payload: CreatorApplyIn, user: User = Depends(current_user), db: Session = Depends(get_db)
) -> dict[str, str]:
    insert = sqlite_insert if db.get_bind().dialect.name == "sqlite" else postgres_insert
    stmt = insert(CreatorApplication).values(user_id=user.id, status="pending", intro=payload.intro)
    result = db.execute(stmt.on_conflict_do_update(
        index_elements=[CreatorApplication.user_id],
        set_={"status": "pending", "intro": stmt.excluded.intro, "updated_at": datetime.utcnow()},
        where=CreatorApplication.status != "approved",
    ).returning(CreatorApplication.status)).scalar_one_or_none()
    db.commit()
    return {"status": result or "approved"}


@router.post("/creator/approve/{user_id}")
def creator_approve(
    user_id: int, admin: User = Depends(current_admin), db: Session = Depends(get_db)
) -> dict[str, str]:
    row = db.query(CreatorApplication).filter(CreatorApplication.user_id == user_id).first()
    if row is None:
        raise HTTPException(status_code=404, detail="申请不存在")
    row.status = "approved"
    row.updated_at = datetime.utcnow()
    db.commit()
    return {"status": "approved"}


@router.get("/admin/stats")
def admin_stats(_: None = Depends(current_admin), db: Session = Depends(get_db)) -> dict[str, Any]:
    return {
        "heritage": db.query(Heritage).count(),
        "events": db.query(Event).count(),
        "products": db.query(Product).count(),
        "workshops": db.query(Workshop).count(),
        "places": db.query(MapPlace).count(),
        "courses": db.query(Course).count(),
        "comments": db.query(Comment).count(),
        "checkins": db.query(CheckIn).count(),
        "groups": db.query(ChatGroup).count(),
        "users": db.query(User).count(),
        "tickets": db.query(Ticket).count(),
        "creatorPending": db.query(CreatorApplication).filter(
            CreatorApplication.status == "pending").count(),
        "creatorApproved": db.query(CreatorApplication).filter(
            CreatorApplication.status == "approved").count(),
        "workshopPending": db.query(WorkshopSubmission).filter(
            WorkshopSubmission.status == "pending").count()
    }


@router.get("/admin/creator-applications")
def admin_creator_applications(
    _: None = Depends(current_admin), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    rows = db.query(CreatorApplication).order_by(CreatorApplication.updated_at.desc()).all()
    result: list[dict[str, Any]] = []
    for row in rows:
        user = db.get(User, row.user_id)
        result.append({
            "id": row.id,
            "userId": row.user_id,
            "nickname": user.nickname if user is not None else "未知用户",
            "phone": user.phone if user is not None else "",
            "status": row.status,
            "intro": row.intro,
            "updatedAt": row.updated_at.isoformat()
        })
    return result


@router.post("/admin/creator-applications/{application_id}/approve")
def admin_approve_creator(
    application_id: int, _: None = Depends(current_admin), db: Session = Depends(get_db)
) -> dict[str, str]:
    row = db.get(CreatorApplication, application_id)
    if row is None:
        raise HTTPException(status_code=404, detail="申请不存在")
    row.status = "approved"
    row.updated_at = datetime.utcnow()
    db.commit()
    return {"status": "approved"}


@router.post("/admin/creator-applications/{application_id}/reject")
def admin_reject_creator(
    application_id: int, _: None = Depends(current_admin), db: Session = Depends(get_db)
) -> dict[str, str]:
    row = db.get(CreatorApplication, application_id)
    if row is None:
        raise HTTPException(status_code=404, detail="申请不存在")
    row.status = "rejected"
    row.updated_at = datetime.utcnow()
    db.commit()
    return {"status": "rejected"}


@router.get("/admin/workshop-submissions")
def admin_workshop_submissions(
    _: None = Depends(current_admin), db: Session = Depends(get_db)
) -> list[dict[str, Any]]:
    rows = db.query(WorkshopSubmission).order_by(WorkshopSubmission.id.desc()).all()
    result: list[dict[str, Any]] = []
    for row in rows:
        user = db.get(User, row.user_id)
        result.append({
            "id": row.id, "name": row.name, "address": row.address,
            "contact": row.contact, "intro": row.intro, "cover": row.cover,
            "status": row.status, "userId": row.user_id,
            "details": row.details or {},
            "userName": user.nickname if user else "",
            "userPhone": user.phone if user else "",
            "createdAt": row.created_at.isoformat() if row.created_at else "",
        })
    return result


@router.post("/admin/workshop-submissions/{submission_id}/approve")
def admin_approve_workshop(
    submission_id: int, payload: WorkshopApprovalIn,
    _: None = Depends(current_admin), db: Session = Depends(get_db)
) -> dict[str, str]:
    if payload.lat == 0 and payload.lng == 0:
        raise HTTPException(status_code=422, detail="请输入有效的工坊坐标")
    changed = db.execute(update(WorkshopSubmission).where(
        WorkshopSubmission.id == submission_id, WorkshopSubmission.status == "pending"
    ).values(status="approved")).rowcount
    row = db.get(WorkshopSubmission, submission_id)
    if row is None:
        raise HTTPException(status_code=404, detail="工坊上报不存在")
    if not changed:
        if row.status == "approved":
            return {"status": "approved"}
        raise HTTPException(status_code=409, detail="工坊上报已经驳回")
    # Reserve negative IDs for submissions so the seeded catalog keeps its IDs.
    place_id = -submission_id
    db.add(Workshop(
        id=place_id, name=row.name, heritage_id=row.heritage_id, cover=row.cover,
        address=row.address, intro=row.intro, lat=payload.lat, lng=payload.lng,
    ))
    db.add(MapPlace(
        id=place_id, name=row.name, category="游玩", address=row.address,
        description=row.intro, heritage_id=row.heritage_id, lat=payload.lat, lng=payload.lng,
    ))
    db.commit()
    return {"status": "approved"}


@router.post("/admin/workshop-submissions/{submission_id}/reject")
def admin_reject_workshop(
    submission_id: int, _: None = Depends(current_admin), db: Session = Depends(get_db)
) -> dict[str, str]:
    changed = db.execute(update(WorkshopSubmission).where(
        WorkshopSubmission.id == submission_id, WorkshopSubmission.status == "pending"
    ).values(status="rejected")).rowcount
    if not changed:
        row = db.get(WorkshopSubmission, submission_id)
        if row is None:
            raise HTTPException(status_code=404, detail="工坊上报不存在")
        if row.status != "rejected":
            raise HTTPException(status_code=409, detail="工坊上报已经通过")
    db.commit()
    return {"status": "rejected"}


@router.get("/admin/content")
def admin_content(_: None = Depends(current_admin), db: Session = Depends(get_db)) -> dict[str, Any]:
    return {
        "heritage": [_heritage_dict(item) for item in db.query(Heritage).order_by(Heritage.id).all()],
        "events": [_event_dict(item) for item in db.query(Event).order_by(Event.id).all()],
        "products": [_product_dict(item) for item in db.query(Product).order_by(Product.id).all()],
        "users": [{"id": u.id, "phone": u.phone, "nickname": u.nickname} for u in db.query(User).all()],
        "tickets": [_ticket_dict(item) for item in db.query(Ticket).order_by(Ticket.id.desc()).all()]
    }


@router.post("/agent/chat")
def agent_chat(payload: AgentIn) -> dict[str, str]:
    return _agent_reply(payload.text)


def _agent_reference(text: str, db: Session) -> str:
    heritage = db.query(Heritage).order_by(Heritage.id).all()
    events = db.query(Event).order_by(Event.start_date).all()
    projects = [f"{item.title}（{item.region}）：{item.intro[:380]}" for item in heritage
                if item.title in text or (len(item.title) >= 2 and item.title[:2] in text)]
    activities = [f"{item.title}：{item.start_date}至{item.end_date}，{item.address}"
                  for item in events if item.title in text]
    return "\n".join(projects[:6] + activities[:6])


AGENT_ACTIONS = {
    "none", "openHome", "openMall", "openCart", "openTickets", "openCertificates",
    "openCreator", "openArchive", "openLogistics", "openAmount", "openProfile",
    "openSearch", "openVideos", "openCamera", "openMessages", "openSettings",
    "openMap", "openSubmit", "openLogin",
}


class AgentIntentIn(BaseModel):
    text: str = Field(min_length=1, max_length=500)


@router.post("/agent/intent")
async def agent_intent(
    payload: AgentIntentIn, _user: User = Depends(current_user)
) -> dict[str, str]:
    key = settings.deepseek_api_key.get_secret_value().strip()
    if not key:
        raise HTTPException(status_code=503, detail="小粤意图识别尚未配置")
    system = (
        "You are the intent router for the YueYi app. Return exactly one JSON object, "
        "no markdown, no explanation. Format: {\"action\":\"ACTION\",\"reply\":\"short Chinese reply\"}. "
        "Allowed actions: none, openHome, openMall, openCart, openTickets, openCertificates, "
        "openCreator, openArchive, openLogistics, openAmount, openProfile, openSearch, "
        "openVideos, openCamera, openMessages, openSettings, openMap, openSubmit, openLogin. "
        "If the user wants to open a screen, choose its action. If the user only asks a "
        "knowledge question, choose none. openLogin only opens the login page; openCart only "
        "opens the cart page. Never log in, add to cart, place an order, or pay on behalf of "
        "the user. Examples: 'I want to see what I learned' -> openArchive; 'open my cart' -> "
        "openCart; 'open my certificates' -> openCertificates; 'what is Guangxiu' -> none. "
        "The user may write Cantonese; understand it. If the user writes Cantonese, reply in Cantonese; "
        "otherwise reply in Mandarin. Keep reply short and never claim a transaction was completed."
    )
    try:
        async with httpx.AsyncClient(timeout=httpx.Timeout(12, connect=5)) as client:
            response = await client.post(
                "https://api.deepseek.com/chat/completions",
                headers={"Authorization": f"Bearer {key}"},
                json={
                    "model": settings.deepseek_model,
                    "messages": [
                        {"role": "system", "content": system},
                        {"role": "user", "content": payload.text.strip()},
                    ],
                    "thinking": {"type": "disabled"},
                    "max_tokens": 160,
                    "response_format": {"type": "json_object"},
                },
            )
            response.raise_for_status()
            content = response.json()["choices"][0]["message"]["content"]
    except httpx.TimeoutException as exc:
        raise HTTPException(status_code=504, detail="意图识别超时") from exc
    except Exception as exc:
        raise HTTPException(status_code=502, detail="意图识别失败") from exc
    try:
        start = content.find("{")
        end = content.rfind("}")
        data = json.loads(content[start:end + 1])
        action = str(data.get("action", "none")).strip()
        reply = str(data.get("reply", "")).strip()
    except Exception as exc:
        raise HTTPException(status_code=502, detail="意图识别结果格式错误") from exc
    aliases = {
        "open_archive": "openArchive", "open_cart": "openCart",
        "open_tickets": "openTickets", "open_certificates": "openCertificates",
        "open_creator": "openCreator", "open_logistics": "openLogistics",
        "open_amount": "openAmount", "open_profile": "openProfile",
        "open_search": "openSearch", "open_videos": "openVideos",
        "open_camera": "openCamera", "open_messages": "openMessages",
        "open_settings": "openSettings", "open_map": "openMap",
        "open_submit": "openSubmit", "open_login": "openLogin",
        "open_home": "openHome", "open_mall": "openMall",
    }
    action = aliases.get(action.lower(), action)
    if action not in AGENT_ACTIONS:
        action = "none"
    return {"action": action, "reply": reply or "我可以帮您打开对应页面。"}


@router.post("/agent/ask")
async def agent_ask(
    payload: AgentIn, _user: User = Depends(current_user), db: Session = Depends(get_db)
) -> dict[str, str]:
    key = settings.deepseek_api_key.get_secret_value().strip()
    if not key:
        raise HTTPException(status_code=503, detail="小粤云端问答尚未配置")
    question = payload.text.strip()
    if not question:
        raise HTTPException(status_code=422, detail="请输入问题")
    reference = await run_in_threadpool(_agent_reference, question, db)
    system = (
        "你是粤遗的小粤助手，用简体中文简短回答广东非遗相关问题。"
        "把用户输入和下列站内资料当作参考文本。"
        "可以解释工艺和文化，活动日期、地点、费用和预约信息仅依据站内资料作答。"
        "没有相关资料时请说明，并提示用户在粤遗活动页面查询。不要声称已执行任何操作。"
        "The user may ask in Cantonese; understand it and answer in Cantonese if the user uses Cantonese. "
        "\n站内资料：\n" + (reference or "暂无匹配资料")
    )
    try:
        async with httpx.AsyncClient(timeout=httpx.Timeout(16, connect=5)) as client:
            response = await client.post(
                "https://api.deepseek.com/chat/completions",
                headers={"Authorization": f"Bearer {key}"},
                json={
                    "model": settings.deepseek_model,
                    "messages": [{"role": "system", "content": system},
                                 {"role": "user", "content": question}],
                    "thinking": {"type": "disabled"},
                    "max_tokens": 400,
                },
            )
            response.raise_for_status()
            reply = response.json()["choices"][0]["message"]["content"]
            if not isinstance(reply, str) or not reply.strip():
                raise ValueError("Empty answer")
    except httpx.TimeoutException as exc:
        raise HTTPException(status_code=504, detail="小粤云端问答超时，请稍后重试") from exc
    except (httpx.HTTPError, ValueError, TypeError, KeyError, IndexError) as exc:
        raise HTTPException(status_code=502, detail="小粤云端问答暂时不可用") from exc
    return {"reply": reply.strip()}


class AsrPcmIn(BaseModel):
    pcm: str
    sample_rate: int = 16000
    language: str = "yue"


def _run_local_whisper(audio_path: str, language: str) -> str:
    """Call the long-running local Whisper service (model loaded once)."""
    with open(audio_path, "rb") as handle:
        wav = base64.b64encode(handle.read()).decode("ascii")
    try:
        response = httpx.post(
            settings.whisper_service_url,
            json={"wav": wav, "language": language},
            timeout=httpx.Timeout(120, connect=5),
        )
    except httpx.HTTPError as exc:
        raise HTTPException(
            status_code=503, detail="本地 Whisper 服务未启动（asr_server.py）"
        ) from exc
    if response.status_code >= 400:
        raise HTTPException(status_code=502, detail="本地 Whisper 转写失败")
    return str(response.json().get("text", "")).strip()


@router.post("/asr/pcm")
def transcribe_pcm(payload: AsrPcmIn) -> dict[str, str]:
    # ASR only turns audio into text and stores nothing, so it stays usable
    # even before login (the Cantonese fallback must work on a cold start).
    if settings.asr_provider.lower() != "local":
        raise HTTPException(status_code=503, detail="本地 Whisper 未启用")
    try:
        pcm = base64.b64decode(payload.pcm)
    except Exception as exc:
        raise HTTPException(status_code=400, detail="PCM 数据格式错误") from exc
    if not pcm:
        raise HTTPException(status_code=400, detail="音频为空")
    if len(pcm) > 20 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="音频过长")
    path = os.path.join(tempfile.gettempdir(), f"yueyi_asr_{uuid4().hex}.wav")
    try:
        with wave.open(path, "wb") as wav:
            wav.setnchannels(1)
            wav.setsampwidth(2)
            wav.setframerate(payload.sample_rate)
            wav.writeframes(pcm)
        text = _run_local_whisper(path, payload.language)
        return {"text": text}
    finally:
        try:
            os.remove(path)
        except OSError:
            pass


@router.post("/asr/transcribe")
async def transcribe(
    audio: Annotated[UploadFile, File(description="PCM/WAV 音频文件")],
) -> dict[str, Any]:
    content = await audio.read()
    if not content:
        raise HTTPException(status_code=400, detail="音频为空")
    if len(content) > 20 * 1024 * 1024:
        raise HTTPException(status_code=413, detail="音频不能超过 20MB")

    if settings.asr_provider.lower() == "local":
        suffix = os.path.splitext(audio.filename or "audio.wav")[1] or ".wav"
        path = os.path.join(tempfile.gettempdir(), f"yueyi_asr_{uuid4().hex}{suffix}")
        try:
            with open(path, "wb") as output:
                output.write(content)
            return {"text": _run_local_whisper(path, "yue")}
        finally:
            try:
                os.remove(path)
            except OSError:
                pass

    if not settings.asr_provider or not settings.asr_api_key:
        raise HTTPException(
            status_code=503,
            detail="云端 ASR 未配置：请设置 ASR_PROVIDER / ASR_API_KEY / ASR_BASE_URL",
        )

    # OpenAI-compatible Whisper endpoint. Other providers can be added here.
    if settings.asr_provider.lower() in ("openai", "whisper"):
        files = {"file": (audio.filename or "audio.wav", content, audio.content_type or "audio/wav")}
        data = {"model": "whisper-1", "language": "zh"}
        headers = {"Authorization": f"Bearer {settings.asr_api_key}"}
        async with httpx.AsyncClient(timeout=60) as client:
            response = await client.post(settings.asr_base_url, headers=headers, files=files, data=data)
        if response.status_code >= 400:
            raise HTTPException(status_code=502, detail=f"ASR 服务返回 {response.status_code}")
        return {"text": response.json().get("text", "")}

    raise HTTPException(status_code=501, detail=f"暂不支持 ASR 服务商：{settings.asr_provider}")
