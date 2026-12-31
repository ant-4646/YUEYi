"""YueYi backend configuration."""
from functools import lru_cache
from secrets import token_urlsafe
from pydantic import Field, SecretStr, field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "粤遗 API"
    api_prefix: str = "/api/v1"
    database_url: str = "postgresql+psycopg://yueyi:yueyi@localhost:5432/yueyi"
    secret_key: str = Field(default_factory=lambda: token_urlsafe(48))
    admin_password: str = ""

    @field_validator("secret_key")
    @classmethod
    def replace_unsafe_secret(cls, value: str) -> str:
        if len(value) < 32 or value == "replace-with-a-long-random-string":
            return token_urlsafe(48)
        return value

    token_ttl_seconds: int = 60 * 60 * 24 * 30
    cors_origins: str = "*"

    deepseek_api_key: SecretStr = SecretStr("")
    deepseek_model: str = "deepseek-flash"

    # Cloud ASR: leave empty until a provider/key is available.
    asr_provider: str = ""
    asr_api_key: str = ""
    asr_base_url: str = ""
    whisper_python: str = r"C:\Users\71872\AppData\Roaming\uv\python\cpython-3.11.16-windows-x86_64-none\python.exe"
    whisper_model: str = "base"
    whisper_service_url: str = "http://127.0.0.1:8010/transcribe"
    whisper_model_root: str = r"C:\Temp\fw-models"
    whisper_deps: str = r"C:\Temp\fw-deps"

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")


@lru_cache
def get_settings() -> Settings:
    return Settings()
