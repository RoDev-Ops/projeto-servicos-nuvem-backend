import json
import os
from datetime import datetime
from sqlmodel import Session, create_engine, select
from entities.movies import Movies

# Configuração da conexão com o banco de dados
# A URL do banco deve ser configurada como variável de ambiente no Lambda
DB_URL = "postgresql://postgres:postgres@database.cghaqcz0cewp.us-east-1.rds.amazonaws.com:5432/postgres"

if not DB_URL:
    raise ValueError("DB_URL environment variable is not set")

engine = create_engine(DB_URL)


def lambda_handler(event, context):
    """
    Lambda function que busca filmes do ano atual (2025)
    
    Args:
        event: Evento do Lambda (não utilizado nesta função)
        context: Contexto do Lambda
    
    Returns:
        dict: Resposta com status code e lista de filmes do ano atual
    """
    try:
        # Obtém o ano atual
        current_year = datetime.now().year
        
        # Conecta ao banco e busca filmes do ano atual
        with Session(engine) as session:
            # Query para buscar filmes do ano atual e ativos
            statement = select(Movies).where(
                Movies.year == current_year,
                Movies.status == 0  # apenas filmes ativos
            )
            movies = session.exec(statement).all()
            
            # Converte os resultados para um formato serializável
            movies_list = []
            for movie in movies:
                movies_list.append({
                    "id": movie.id,
                    "name": movie.name,
                    "description": movie.description,
                    "director": movie.director,
                    "year": movie.year,
                    "status": movie.status,
                    "created_at": movie.created_at.isoformat() if movie.created_at else None,
                    "updated_at": movie.updated_at.isoformat() if movie.updated_at else None
                })
            
            return {
                "statusCode": 200,
                "headers": {
                    "Content-Type": "application/json",
                    "Access-Control-Allow-Origin": "*"
                },
                "body": json.dumps({
                    "year": current_year,
                    "count": len(movies_list),
                    "movies": movies_list
                })
            }
    
    except Exception as e:
        print(f"Error: {str(e)}")
        return {
            "statusCode": 500,
            "headers": {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*"
            },
            "body": json.dumps({
                "error": "Internal server error",
                "message": str(e)
            })
        }
