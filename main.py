from fastapi import FastAPI, HTTPException, APIRouter
from sqlmodel import SQLModel
from movies.controller import router as movies_router

from database.core import engine
from entities import Movies  # Importar antes de criar as tabelas

# Configurando DB automaticamente :)

router = APIRouter()
router.include_router(
    prefix="/movies",
    tags=["movies"],
    router=movies_router
)
SQLModel.metadata.create_all(bind=engine)

# Backend

app = FastAPI()

app.include_router(router)
@app.get("/")
def read_root():
    return {"message": "OK"}