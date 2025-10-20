# src/models.py
from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime

class ChatMessage(BaseModel):
    """Chat message model"""
    role: str  # "user" or "assistant"
    content: str

class ChatRequest(BaseModel):
    """Request to chat endpoint"""
    message: str = Field(..., min_length=1, max_length=5000)
    session_id: str
    user_id: str
    context: Optional[Dict[str, Any]] = None

class ChatResponse(BaseModel):
    """Response from chat endpoint"""
    reply: str
    session_id: str
    confidence: Optional[float] = None
    metadata: Optional[Dict[str, Any]] = None
    timestamp: datetime = Field(default_factory=datetime.utcnow)

class AppointmentRequest(BaseModel):
    """Request to schedule appointment"""
    preferred_date: str  # YYYY-MM-DD
    preferred_time: str  # HH:MM
    service_type: str  # "cleaning", "checkup", "filling", etc.
    notes: Optional[str] = None

class AppointmentResponse(BaseModel):
    """Appointment booking response"""
    success: bool
    appointment_id: Optional[str] = None
    message: str
    available_slots: Optional[List[str]] = None

class SessionMessage(BaseModel):
    """Message in session history"""
    id: str
    role: str
    content: str
    timestamp: datetime

class SessionHistory(BaseModel):
    """Session history response"""
    session_id: str
    messages: List[SessionMessage]
    count: int

class HealthResponse(BaseModel):
    """Health check response"""
    status: str
    version: str
    timestamp: datetime = Field(default_factory=datetime.utcnow)
    dependencies: Optional[Dict[str, str]] = None

class ErrorResponse(BaseModel):
    """Error response"""
    error: str
    code: str
    timestamp: datetime = Field(default_factory=datetime.utcnow)
