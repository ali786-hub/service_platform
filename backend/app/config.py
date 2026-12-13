from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    database_url: str = ""
    jwt_secret: str = "dev-insecure-secret-change-in-prod"
    jwt_expires_hours: int = 168
    cors_origins: str = "*"
    app_env: str = "development"


settings = Settings()
