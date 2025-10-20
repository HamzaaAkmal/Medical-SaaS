# src/chatbot.py
from typing import Optional, Dict, Any
from datetime import datetime
import re
from src.llm_provider import llm_provider
from src.session_manager import session_manager
from src.logger import logger

SYSTEM_PROMPT = """You are a helpful dental practice assistant chatbot. You help patients with:
1. Scheduling and managing appointments
2. Answering questions about dental services (cleanings, fillings, root canals, etc.)
3. Providing information about the practice
4. Addressing patient concerns and questions

Always be professional, empathetic, and helpful. If you don't know something, suggest they contact the practice directly.
When patients want to schedule appointments, ask for:
- Preferred date and time
- Service type (cleaning, checkup, filling, etc.)
- Any specific concerns or notes

Keep responses concise and friendly."""

class DentalChatbot:
    """Main chatbot logic"""
    
    def __init__(self):
        self.system_prompt = SYSTEM_PROMPT
    
    def process_message(
        self,
        message: str,
        session_id: str,
        user_id: str,
        context: Optional[Dict[str, Any]] = None,
    ) -> Dict[str, Any]:
        """
        Process user message and return response
        
        Args:
            message: User input
            session_id: Session identifier
            user_id: User identifier
            context: Optional context data
            
        Returns:
            Response dict with reply, confidence, metadata
        """
        try:
            logger.info(f"Processing message for user {user_id}, session {session_id}")
            
            # Get or create session
            session = session_manager.get_or_create_session(session_id, user_id)
            
            # Add user message to session
            session.add_message("user", message)
            
            # Get conversation history (last 10 messages for context)
            history = session.get_messages(limit=10)
            
            # Get response from LLM
            response_text = llm_provider.get_response(
                messages=history,
                system_prompt=self.system_prompt
            )
            
            # Add assistant response to session
            session.add_message("assistant", response_text)
            
            # Extract metadata
            metadata = {
                "session_id": session_id,
                "message_count": len(session.messages),
                "appointment_mentioned": self._check_appointment_intent(message),
                "timestamp": datetime.utcnow().isoformat(),
            }
            
            logger.info(f"Response generated for session {session_id}")
            
            return {
                "reply": response_text,
                "confidence": 0.95,  # Can be improved with confidence scoring
                "metadata": metadata,
            }
        
        except Exception as e:
            logger.error(f"Error processing message: {e}")
            return {
                "reply": "I apologize, but I encountered an error processing your request. Please try again or contact our office directly.",
                "confidence": 0.0,
                "metadata": {"error": str(e)},
            }
    
    def _check_appointment_intent(self, message: str) -> bool:
        """Check if message contains appointment scheduling intent"""
        keywords = ["schedule", "appointment", "book", "reserve", "when", "available", "time"]
        message_lower = message.lower()
        return any(keyword in message_lower for keyword in keywords)
    
    def get_session_history(self, session_id: str) -> Dict[str, Any]:
        """Get session history"""
        messages = session_manager.get_messages(session_id)
        
        if not messages:
            return {"session_id": session_id, "messages": [], "count": 0}
        
        return {
            "session_id": session_id,
            "messages": [
                {"role": role, "content": content}
                for role, content in messages
            ],
            "count": len(messages),
        }
    
    def clear_session(self, session_id: str) -> bool:
        """Clear session history"""
        return session_manager.clear_session(session_id)

# Initialize global chatbot
chatbot = DentalChatbot()
