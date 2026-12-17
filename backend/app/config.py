from pydantic_settings import BaseSettings, SettingsConfigDict

class Settings(BaseSettings):
    app_name: str = "ORBIT API"
    secret_key: str = "local-dev-only-change-me"
    database_url: str = "sqlite:///./orbit.db"
    cors_origins: str = "http://localhost:5000,http://localhost:8000,http://127.0.0.1:8000"
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

settings = Settings()
