from dotenv import load_dotenv
from sqlmodel import Session, SQLModel, create_engine
import os
load_dotenv()

engine = create_engine(os.getenv("DB_URL"))

def create_db_and_tables():
    SQLModel.metadata.create_all(engine)

def get_db():
    with Session(engine) as session:
        yield session