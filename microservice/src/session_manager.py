# src/session_manager.py
from typing import List, Dict, Tuple, Optional
from datetime import datetime, timedelta
import json
from src.logger import logger

class ConversationSession:
    """In-memory conversation session"""
    
    def __init__(self, session_id: str, user_id: str):
        self.session_id = session_id
        self.user_id = user_id
        self.messages: List[Tuple[str, str]] = []  # (role, content)
        self.created_at = datetime.utcnow()
        self.last_activity = datetime.utcnow()
        self.metadata: Dict = {}
    
    def add_message(self, role: str, content: str):
        """Add message to session"""
        self.messages.append((role, content))
        self.last_activity = datetime.utcnow()
        logger.debug(f"Message added to session {self.session_id}")
    
    def get_messages(self, limit: Optional[int] = None) -> List[Tuple[str, str]]:
        """Get message history"""
        if limit:
            return self.messages[-limit:]
        return self.messages
    
    def is_expired(self, timeout_minutes: int) -> bool:
        """Check if session has expired"""
        timeout = timedelta(minutes=timeout_minutes)
        return datetime.utcnow() - self.last_activity > timeout
    
    def to_dict(self) -> Dict:
        """Convert to dictionary"""
        return {
            "session_id": self.session_id,
            "user_id": self.user_id,
            "messages": self.messages,
            "created_at": self.created_at.isoformat(),
            "last_activity": self.last_activity.isoformat(),
            "message_count": len(self.messages),
        }


class SessionManager:
    """Manage conversation sessions"""
    
    def __init__(self, timeout_minutes: int = 30):
        self.sessions: Dict[str, ConversationSession] = {}
        self.timeout_minutes = timeout_minutes
    
    def get_or_create_session(self, session_id: str, user_id: str) -> ConversationSession:
        """Get existing session or create new one"""
        if session_id not in self.sessions:
            self.sessions[session_id] = ConversationSession(session_id, user_id)
            logger.info(f"New session created: {session_id}")
        
        return self.sessions[session_id]
    
    def get_session(self, session_id: str) -> Optional[ConversationSession]:
        """Get session by ID"""
        return self.sessions.get(session_id)
    
    def add_message(self, session_id: str, role: str, content: str) -> bool:
        """Add message to session"""
        session = self.sessions.get(session_id)
        if not session:
            logger.warning(f"Session not found: {session_id}")
            return False
        
        session.add_message(role, content)
        return True
    
    def get_messages(self, session_id: str, limit: Optional[int] = None) -> Optional[List]:
        """Get messages from session"""
        session = self.sessions.get(session_id)
        if not session:
            return None
        
        return session.get_messages(limit)
    
    def clear_session(self, session_id: str) -> bool:
        """Clear a session"""
        if session_id in self.sessions:
            del self.sessions[session_id]
            logger.info(f"Session cleared: {session_id}")
            return True
        
        logger.warning(f"Session not found for clearing: {session_id}")
        return False
    
    def cleanup_expired_sessions(self):
        """Remove expired sessions"""
        expired_ids = [
            sid for sid, session in self.sessions.items()
            if session.is_expired(self.timeout_minutes)
        ]
        
        for sid in expired_ids:
            del self.sessions[sid]
            logger.info(f"Expired session removed: {sid}")
        
        return len(expired_ids)
    
    def get_session_count(self) -> int:
        """Get number of active sessions"""
        return len(self.sessions)
    
    def get_user_sessions(self, user_id: str) -> List[ConversationSession]:
        """Get all sessions for a user"""
        return [
            session for session in self.sessions.values()
            if session.user_id == user_id
        ]

# Global session manager
session_manager = SessionManager(timeout_minutes=30)
