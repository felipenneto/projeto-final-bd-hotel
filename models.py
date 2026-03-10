from sqlalchemy import Column, Integer, String, Numeric, Date, ForeignKey, TIMESTAMP
from sqlalchemy.orm import relationship
from database import Base

class CategoriaQuarto(Base):
    __tablename__ = 'tb_categoria_quarto'
    id_categoria = Column(Integer, primary_key=True, autoincrement=True)
    nome_tipo = Column(String(50), nullable=False)
    capacidade_pessoas = Column(Integer, nullable=False)
    tarifa_base = Column(Numeric(10, 2), nullable=False)
    
    quartos = relationship("Quarto", back_populates="categoria")

class Hospede(Base):
    __tablename__ = 'tb_hospede'
    id_hospede = Column(Integer, primary_key=True, autoincrement=True)
    nome = Column(String(100), nullable=False)
    documento = Column(String(20), nullable=False, unique=True)
    email = Column(String(100), nullable=False, unique=True)
    telefone = Column(String(20))
    
    reservas = relationship("Reserva", back_populates="hospede")

class ServicoAdicional(Base):
    __tablename__ = 'tb_servico_adicional'
    id_servico = Column(Integer, primary_key=True, autoincrement=True)
    descricao = Column(String(100), nullable=False)
    valor_unitario = Column(Numeric(10, 2), nullable=False)

class Quarto(Base):
    __tablename__ = 'tb_quarto'
    numero_quarto = Column(Integer, primary_key=True)
    status = Column(String(20), nullable=False, default='DISPONIVEL')
    motivo_bloqueio = Column(String(255))
    id_categoria = Column(Integer, ForeignKey('tb_categoria_quarto.id_categoria'))
    
    categoria = relationship("CategoriaQuarto", back_populates="quartos")
    reservas = relationship("Reserva", back_populates="quarto")

class Reserva(Base):
    __tablename__ = 'tb_reserva'
    id_reserva = Column(Integer, primary_key=True, autoincrement=True)
    data_entrada = Column(Date, nullable=False)
    data_saida = Column(Date, nullable=False)
    qtd_hospedes = Column(Integer, nullable=False)
    valor_total = Column(Numeric(10, 2))
    origem = Column(String(50))
    status_reserva = Column(String(20), nullable=False, default='PENDENTE')
    id_hospede = Column(Integer, ForeignKey('tb_hospede.id_hospede'))
    numero_quarto = Column(Integer, ForeignKey('tb_quarto.numero_quarto'))
    
    hospede = relationship("Hospede", back_populates="reservas")
    quarto = relationship("Quarto", back_populates="reservas")