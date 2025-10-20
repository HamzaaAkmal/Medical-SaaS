# src/config.py
from pydantic_settings import BaseSettings
from typing import List

class Settings(BaseSettings):
    """Application configuration"""
    
    # Server
    HOST: str = "0.0.0.0"
    PORT: int = 8000
    DEBUG: bool = False
    
    # LLM
    LLM_PROVIDER: str = "openai"
    OPENAI_API_KEY: str = ""
    ANTHROPIC_API_KEY: str = ""
    MODEL_NAME: str = "gpt-4"
    
    # Database
    DATABASE_URL: str = "postgresql://user:password@localhost:5432/dental_saas_db"
    
    # Redis
    REDIS_URL: str = "redis://localhost:6379/0"
    
    # API
    API_KEY: str = ""
    CORS_ORIGINS: List[str] = ["http://localhost:3000", "http://localhost:3001"]
    
    # Logging
    LOG_LEVEL: str = "INFO"
    
    # Session
    SESSION_TIMEOUT_MINUTES: int = 30
    MAX_CONVERSATION_HISTORY: int = 50
    
    # Appointments
    APPOINTMENT_DURATION_MINUTES: int = 30
    WORKING_HOURS_START: int = 9
    WORKING_HOURS_END: int = 17
    
    class Config:
        env_file = ".env"
        case_sensitive = False

settings = Settings()
