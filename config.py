from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Settings for the backend application."""

    HUBSPOT_ACCESS_TOKEN: str
    HUBSPOT_USER_EMAIL: str = "emanhamdy645@gmail.com"

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")
