from fastapi import APIRouter, HTTPException, Depends
from movies.models import MovieRequestBody
import movies.service as service
from database import get_db
from sqlmodel import Session

router = APIRouter()

@router.get("/", status_code=200)
def list_movies(db: Session = Depends(get_db)):
    return service.list_movies(db)

@router.get("/{movie_id}", status_code=200)
def get_movie(movie_id: int, db: Session = Depends(get_db)):
    return service.get_movie(db, movie_id)

@router.post("/", status_code=201)
def create_movie(movie_data: MovieRequestBody, db: Session = Depends(get_db)):
    return service.create_movie(db, movie_data)

@router.put("/{movie_id}", status_code=200)
def update_movie(movie_id: int, movie_data: MovieRequestBody, db: Session = Depends(get_db)):
    return service.update_movie(db, movie_id, movie_data)

@router.delete("/{movie_id}", status_code=200)
def delete_movie(movie_id: int, db: Session = Depends(get_db)):
    return service.delete_movie(db, movie_id)