from pydantic import BaseModel
from typing import Optional

class MovieRequestBody(BaseModel):
    name: Optional[str] = None
    description: Optional[str] = None
    director: Optional[str] = None
    year: Optional[int] = None

class MovieResponseBody(BaseModel):
    model_config = {"from_attributes": True}
    
    id: int
    name: str
    description: Optional[str] = None
    director: Optional[str] = None
    year: Optional[int] = None
