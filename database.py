import os
from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker
from dotenv import load_dotenv

# Carrega as variáveis do arquivo .env
load_dotenv()

USER = os.getenv("DB_USER")
PASSWORD = os.getenv("DB_PASSWORD")
HOST = os.getenv("DB_HOST")
PORT = os.getenv("DB_PORT")
DB = os.getenv("DB_NAME")

# Cria a string de conexão (Note o +pg8000 adicionado aqui)
SQLALCHEMY_DATABASE_URL = f"postgresql+pg8000://{USER}:{PASSWORD}@{HOST}:{PORT}/{DB}"

# Cria o motor (engine) do SQLAlchemy
engine = create_engine(SQLALCHEMY_DATABASE_URL, echo=False)

# Fabrica as sessões para conversar com o banco
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Base para criar os modelos
Base = declarative_base()

def get_db():
    db = SessionLocal()
    try:
        return db
    finally:
        db.close()