from datetime import datetime
from sqlmodel import SQLModel, Field

class Movies(SQLModel, table=True):
    id: int = Field(default=None, primary_key=True)
    name: str = Field(max_length=100, nullable=False)
    description: str = Field(max_length=255, nullable=True)
    director: str = Field(max_length=100, nullable=True)
    year: int = Field(nullable=True)
    status: int = Field(default=0, nullable=False)  # 0 - ativo, 1 - inativo
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=None, sa_column_kwargs={"onupdate": datetime.utcnow}, nullable=True)
