from datetime import date, time, datetime
from pydantic import BaseModel, EmailStr, Field, ConfigDict

class UserCreate(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)

class UserOut(BaseModel):
    id: int
    email: EmailStr
    model_config = ConfigDict(from_attributes=True)

class TokenOut(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserOut

class ActivityIn(BaseModel):
    title: str = Field(min_length=1, max_length=160)
    category: str = "Personal"
    activity_date: date
    start_time: time
    end_time: time
    priority: str = "Medium"
    notes: str | None = None
    repeat_until: date | None = None

class ActivityUpdate(BaseModel):
    title: str | None = None
    category: str | None = None
    activity_date: date | None = None
    start_time: time | None = None
    end_time: time | None = None
    priority: str | None = None
    status: str | None = None
    notes: str | None = None

class ActivityOut(BaseModel):
    id: int
    series_id: str
    title: str
    category: str
    activity_date: date
    start_time: time
    end_time: time
    priority: str
    status: str
    notes: str | None
    model_config = ConfigDict(from_attributes=True)

class SleepIn(BaseModel):
    sleep_date: date
    bedtime: datetime
    wake_time: datetime
    quality: int = Field(ge=1, le=10)
    notes: str | None = None

class SleepOut(BaseModel):
    id: int
    sleep_date: date
    bedtime: datetime
    wake_time: datetime
    quality: int
    notes: str | None
    duration_minutes: int
    model_config = ConfigDict(from_attributes=True)

class StatusIn(BaseModel):
    status: str
