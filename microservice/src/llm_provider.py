# src/llm_provider.py
from langchain.chat_models import ChatOpenAI, ChatAnthropic
from langchain.schema import SystemMessage, HumanMessage, AIMessage
from langchain.memory import ConversationBufferMemory
from typing import List, Tuple, Optional
from src.config import settings
from src.logger import logger

class LLMProvider:
    """Language Model Provider"""
    
    def __init__(self):
        """Initialize LLM provider"""
        self.provider = settings.LLM_PROVIDER.lower()
        self.model_name = settings.MODEL_NAME
        self._init_llm()
    
    def _init_llm(self):
        """Initialize the LLM based on provider"""
        try:
            if self.provider == "openai":
                self.llm = ChatOpenAI(
                    model_name=self.model_name,
                    api_key=settings.OPENAI_API_KEY,
                    temperature=0.7,
                )
            elif self.provider == "anthropic":
                self.llm = ChatAnthropic(
                    model=self.model_name,
                    api_key=settings.ANTHROPIC_API_KEY,
                    temperature=0.7,
                )
            else:
                raise ValueError(f"Unsupported LLM provider: {self.provider}")
            
            logger.info(f"LLM initialized: {self.provider} - {self.model_name}")
        except Exception as e:
            logger.error(f"Failed to initialize LLM: {e}")
            raise
    
    def get_response(
        self,
        messages: List[Tuple[str, str]],
        system_prompt: Optional[str] = None,
    ) -> str:
        """
        Get response from LLM
        
        Args:
            messages: List of (role, content) tuples
            system_prompt: Optional system message
            
        Returns:
            LLM response text
        """
        try:
            # Build message list
            chat_messages = []
            
            if system_prompt:
                chat_messages.append(SystemMessage(content=system_prompt))
            
            for role, content in messages:
                if role == "user":
                    chat_messages.append(HumanMessage(content=content))
                elif role == "assistant":
                    chat_messages.append(AIMessage(content=content))
            
            # Get response
            response = self.llm(chat_messages)
            return response.content
        
        except Exception as e:
            logger.error(f"LLM error: {e}")
            raise

# Initialize global LLM provider
llm_provider = LLMProvider()
