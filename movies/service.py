from entities.movies import Movies
from movies.models import MovieRequestBody, MovieResponseBody
from fastapi import HTTPException

def list_movies(db_session):
    return db_session.query(Movies).filter(Movies.status == 0).all()

def get_movie(db_session, movie_id: int):
    movie = db_session.get(Movies, movie_id)
    if movie is None or movie.status != 0:
        raise HTTPException(status_code=404, detail="Filme não existe")
    return movie

def create_movie(db_session, movie_data: MovieRequestBody):
    movie = Movies(**movie_data.dict())
    db_session.add(movie)
    db_session.commit()
    db_session.refresh(movie)
    response = MovieResponseBody.from_orm(movie)
    return response

def update_movie(db_session, movie_id: int, movie_data: MovieRequestBody):
    movie = get_movie(db_session, movie_id)
    if movie is None:
        raise HTTPException(status_code=404, detail="Filme não existe")
    for key, value in movie_data.dict(exclude_unset=True).items():
        setattr(movie, key, value)
    db_session.add(movie)
    db_session.commit()
    db_session.refresh(movie)
    response = MovieResponseBody.from_orm(movie)
    return response

# Preguiça de configurar Enum!
def delete_movie(db_session, movie_id: int):
    movie = get_movie(db_session, movie_id)
    if movie is None:
        raise HTTPException(status_code=404, detail="Filme não existe")
    movie.status = 1  # Marca como inativo
    db_session.add(movie)
    db_session.commit() 
    return {"mensagem": "Filme deletado com sucesso"}