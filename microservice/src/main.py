# src/main.py
from fastapi import FastAPI, HTTPException, Depends, Header, status
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
import asyncio
from src.config import settings
from src.logger import logger
from src.models import (
    ChatRequest, ChatResponse, SessionHistory,
    HealthResponse, ErrorResponse
)
from src.chatbot import chatbot
from src.session_manager import session_manager

# Lifespan context
@asynccontextmanager
async def lifespan(app: FastAPI):
    """Startup and shutdown events"""
    logger.info("🚀 Starting Dental AI Microservice")
    yield
    logger.info("🛑 Shutting down Dental AI Microservice")

# Create FastAPI app
app = FastAPI(
    title="Dental AI Microservice",
    description="LangChain-powered chatbot for dental practices",
    version="1.0.0",
    lifespan=lifespan
)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Dependency: API Key verification
async def verify_api_key(authorization: str = Header(None)):
    """Verify API key from header"""
    if not authorization:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Missing API key")
    
    token = authorization.split("Bearer ")[-1]
    if token != settings.API_KEY:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid API key")
    
    return token

# ==================== Health Check ====================

@app.get("/health", response_model=HealthResponse)
async def health_check():
    """Health check endpoint"""
    return HealthResponse(
        status="healthy",
        version="1.0.0",
        dependencies={
            "llm": "ok",
            "sessions": f"{session_manager.get_session_count()} active",
        }
    )

# ==================== Chat Endpoints ====================

@app.post("/api/chat", response_model=ChatResponse)
async def chat(
    request: ChatRequest,
    api_key: str = Depends(verify_api_key)
):
    """
    Process chat message
    
    Args:
        request: ChatRequest with message, session_id, user_id
        
    Returns:
        ChatResponse with reply and metadata
    """
    try:
        logger.info(f"Chat request from user {request.user_id}")
        
        # Process message through chatbot
        result = chatbot.process_message(
            message=request.message,
            session_id=request.session_id,
            user_id=request.user_id,
            context=request.context,
        )
        
        return ChatResponse(
            reply=result["reply"],
            session_id=request.session_id,
            confidence=result.get("confidence"),
            metadata=result.get("metadata"),
        )
    
    except Exception as e:
        logger.error(f"Chat error: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to process message"
        )

@app.get("/api/session/{session_id}", response_model=SessionHistory)
async def get_session(
    session_id: str,
    api_key: str = Depends(verify_api_key)
):
    """
    Get session history
    
    Args:
        session_id: Session identifier
        
    Returns:
        SessionHistory with all messages
    """
    try:
        history = chatbot.get_session_history(session_id)
        
        return SessionHistory(
            session_id=session_id,
            messages=history.get("messages", []),
            count=history.get("count", 0),
        )
    
    except Exception as e:
        logger.error(f"Session history error: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to fetch session history"
        )

@app.delete("/api/session/{session_id}")
async def clear_session(
    session_id: str,
    api_key: str = Depends(verify_api_key)
):
    """
    Clear session
    
    Args:
        session_id: Session identifier
        
    Returns:
        Success message
    """
    try:
        success = chatbot.clear_session(session_id)
        
        if not success:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Session not found"
            )
        
        return {"message": "Session cleared", "session_id": session_id}
    
    except Exception as e:
        logger.error(f"Session clear error: {e}")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to clear session"
        )

# ==================== Startup/Shutdown ====================

@app.on_event("startup")
async def startup_event():
    """Run on startup"""
    logger.info("Starting up...")
    # Initialize any required services
    logger.info("✅ All services initialized")

@app.on_event("shutdown")
async def shutdown_event():
    """Run on shutdown"""
    logger.info("Shutting down...")
    # Cleanup any resources
    logger.info("✅ Cleanup complete")

# ==================== Error Handlers ====================

@app.exception_handler(HTTPException)
async def http_exception_handler(request, exc):
    """Handle HTTP exceptions"""
    logger.error(f"HTTP error {exc.status_code}: {exc.detail}")
    return {
        "error": exc.detail,
        "code": "HTTP_ERROR",
        "status_code": exc.status_code,
    }

@app.exception_handler(Exception)
async def general_exception_handler(request, exc):
    """Handle general exceptions"""
    logger.error(f"Unhandled exception: {exc}")
    return {
        "error": "Internal server error",
        "code": "INTERNAL_ERROR",
        "status_code": 500,
    }

# Entry point
if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        app,
        host=settings.HOST,
        port=settings.PORT,
        reload=settings.DEBUG,
    )
