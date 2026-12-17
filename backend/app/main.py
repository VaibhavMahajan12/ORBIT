from datetime import date, datetime, timedelta
from uuid import uuid4
from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from sqlalchemy import select, extract
from .config import settings
from .database import Base, engine, get_db
from . import models, schemas

Base.metadata.create_all(bind=engine)
app = FastAPI(title=settings.app_name, version="0.1.0")
origins = [x.strip() for x in settings.cors_origins.split(",") if x.strip()]
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_credentials=False, allow_methods=["*"], allow_headers=["*"])

@app.get("/health")
def health():
    return {"status": "ok", "app": "ORBIT"}

def local_user(db: Session = Depends(get_db)) -> models.User:
    """Single-device/local mode: use one local profile without login."""
    user = db.scalar(select(models.User).where(models.User.email == "local@orbit.app"))
    if user is None:
        user = models.User(email="local@orbit.app", password_hash="disabled-local-mode")
        db.add(user)
        db.commit()
        db.refresh(user)
    return user

@app.get("/activities", response_model=list[schemas.ActivityOut])
def list_activities(start: date, end: date, db: Session = Depends(get_db), user: models.User = Depends(local_user)):
    if end < start or (end - start).days > 4000: raise HTTPException(400, "Choose a date range up to ten years")
    return list(db.scalars(select(models.Activity).where(models.Activity.user_id == user.id, models.Activity.activity_date >= start, models.Activity.activity_date <= end).order_by(models.Activity.activity_date, models.Activity.start_time)))

@app.post("/activities", response_model=list[schemas.ActivityOut])
def create_activity(payload: schemas.ActivityIn, db: Session = Depends(get_db), user: models.User = Depends(local_user)):
    if payload.end_time <= payload.start_time: raise HTTPException(400, "End time must be after start time")
    until = payload.repeat_until or payload.activity_date
    if until < payload.activity_date or (until - payload.activity_date).days > 366: raise HTTPException(400, "Invalid repeat end date")
    series = str(uuid4())
    rows, day = [], payload.activity_date
    while day <= until:
        row = models.Activity(user_id=user.id, series_id=series, title=payload.title.strip(), category=payload.category, activity_date=day, start_time=payload.start_time, end_time=payload.end_time, priority=payload.priority, notes=payload.notes)
        rows.append(row); day += timedelta(days=1)
    db.add_all(rows); db.commit()
    for row in rows: db.refresh(row)
    return rows

@app.patch("/activities/{activity_id}", response_model=schemas.ActivityOut)
def update_activity(activity_id: int, payload: schemas.ActivityUpdate, db: Session = Depends(get_db), user: models.User = Depends(local_user)):
    row = db.scalar(select(models.Activity).where(models.Activity.id == activity_id, models.Activity.user_id == user.id))
    if not row: raise HTTPException(404, "Activity not found")
    data = payload.model_dump(exclude_unset=True)
    if "status" in data and data["status"] not in {"pending", "done", "not_done", "skipped"}: raise HTTPException(400, "Invalid status")
    for key, value in data.items(): setattr(row, key, value)
    db.commit(); db.refresh(row); return row

@app.delete("/activities/{activity_id}")
def delete_activity(activity_id: int, series: bool = False, db: Session = Depends(get_db), user: models.User = Depends(local_user)):
    row = db.scalar(select(models.Activity).where(models.Activity.id == activity_id, models.Activity.user_id == user.id))
    if not row: raise HTTPException(404, "Activity not found")
    stmt = select(models.Activity).where(models.Activity.user_id == user.id, models.Activity.series_id == row.series_id) if series else select(models.Activity).where(models.Activity.id == activity_id, models.Activity.user_id == user.id)
    rows = list(db.scalars(stmt))
    for item in rows: db.delete(item)
    db.commit()
    return {"deleted": len(rows)}

@app.get("/sleep", response_model=list[schemas.SleepOut])
def list_sleep(start: date, end: date, db: Session = Depends(get_db), user: models.User = Depends(local_user)):
    rows = list(db.scalars(select(models.SleepLog).where(models.SleepLog.user_id == user.id, models.SleepLog.sleep_date >= start, models.SleepLog.sleep_date <= end).order_by(models.SleepLog.sleep_date)))
    return [{ "id": r.id, "sleep_date": r.sleep_date, "bedtime": r.bedtime, "wake_time": r.wake_time, "quality": r.quality, "notes": r.notes, "duration_minutes": max(0, int((r.wake_time-r.bedtime).total_seconds()/60)) } for r in rows]

@app.post("/sleep", response_model=schemas.SleepOut)
def add_sleep(payload: schemas.SleepIn, db: Session = Depends(get_db), user: models.User = Depends(local_user)):
    if payload.wake_time <= payload.bedtime: raise HTTPException(400, "Wake time must be after bedtime")
    row = models.SleepLog(user_id=user.id, **payload.model_dump())
    db.add(row); db.commit(); db.refresh(row)
    return { "id": row.id, "sleep_date": row.sleep_date, "bedtime": row.bedtime, "wake_time": row.wake_time, "quality": row.quality, "notes": row.notes, "duration_minutes": int((row.wake_time-row.bedtime).total_seconds()/60) }

@app.delete("/sleep/{sleep_id}")
def delete_sleep(sleep_id: int, db: Session = Depends(get_db), user: models.User = Depends(local_user)):
    row = db.scalar(select(models.SleepLog).where(models.SleepLog.id == sleep_id, models.SleepLog.user_id == user.id))
    if not row: raise HTTPException(404, "Sleep record not found")
    db.delete(row); db.commit(); return {"deleted": 1}

@app.get("/analytics")
def analytics(month: int, year: int, db: Session = Depends(get_db), user: models.User = Depends(local_user)):
    if month < 1 or month > 12: raise HTTPException(400, "Invalid month")
    start = date(year, month, 1)
    end = date(year+1, 1, 1) - timedelta(days=1) if month == 12 else date(year, month+1, 1) - timedelta(days=1)
    acts = list(db.scalars(select(models.Activity).where(models.Activity.user_id == user.id, models.Activity.activity_date >= start, models.Activity.activity_date <= end)))
    sleeps = list(db.scalars(select(models.SleepLog).where(models.SleepLog.user_id == user.id, models.SleepLog.sleep_date >= start, models.SleepLog.sleep_date <= end)))
    done = sum(a.status == "done" for a in acts)
    decided = sum(a.status in {"done", "not_done", "skipped"} for a in acts)
    sleep_minutes = [int((s.wake_time-s.bedtime).total_seconds()/60) for s in sleeps]
    by_day = {}
    for a in acts:
        key = a.activity_date.isoformat()
        by_day.setdefault(key, {"date": key, "total": 0, "done": 0})
        by_day[key]["total"] += 1
        by_day[key]["done"] += int(a.status == "done")
    return {
        "month": month, "year": year, "activities_total": len(acts), "completed": done,
        "not_done": sum(a.status == "not_done" for a in acts), "skipped": sum(a.status == "skipped" for a in acts),
        "completion_rate": round(done / decided * 100, 1) if decided else 0,
        "daily": list(by_day.values()), "sleep_entries": len(sleeps),
        "average_sleep_minutes": round(sum(sleep_minutes)/len(sleep_minutes)) if sleep_minutes else 0,
        "sleep": [{"date": s.sleep_date.isoformat(), "minutes": m} for s, m in zip(sleeps, sleep_minutes)]
    }
