from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_env: str = "development"
    ai_host: str = "127.0.0.1"
    ai_port: int = Field(default=8000, ge=1, le=65535)
    ai_reload: bool = False
    ai_root_path: str = ""
