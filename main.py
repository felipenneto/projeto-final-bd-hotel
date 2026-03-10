from database import get_db
from models import Hospede, Quarto, Reserva, CategoriaQuarto
from sqlalchemy import desc

def run():
    db = get_db()
    
    print("\n--- INICIANDO OPERAÇÕES ORM (PROJETO FINAL) ---\n")

    # ==========================================
    # PARTE 3: OPERAÇÕES CRUD
    # ==========================================
    
    print("1. [CREATE] Inserindo 3 novos hóspedes via ORM...")
    novo_hospede1 = Hospede(nome="Lucas Almeida", documento="111.222.333-44", email="lucas@email.com", telefone="11911111111")
    novo_hospede2 = Hospede(nome="Fernanda Costa", documento="555.666.777-88", email="fernanda@email.com", telefone="11922222222")
    novo_hospede3 = Hospede(nome="Roberto Silva", documento="999.000.111-22", email="roberto@email.com", telefone="11933333333")
    
    db.add_all([novo_hospede1, novo_hospede2, novo_hospede3])
    db.commit()
    print("   -> Hóspedes inseridos com sucesso!")

    print("\n2. [READ] Listando hóspedes ordenados por nome (A-Z)...")
    hospedes = db.query(Hospede).order_by(Hospede.nome).limit(5).all()
    for h in hospedes:
        print(f"   - {h.nome} (Doc: {h.documento})")

    print("\n3. [UPDATE] Atualizando telefone da Fernanda Costa...")
    hospede_update = db.query(Hospede).filter(Hospede.nome == "Fernanda Costa").first()
    if hospede_update:
        hospede_update.telefone = "88999999999"
        db.commit()
        print(f"   -> Telefone atualizado para: {hospede_update.telefone}")

    print("\n4. [DELETE] Removendo o hóspede Roberto Silva...")
    hospede_delete = db.query(Hospede).filter(Hospede.nome == "Roberto Silva").first()
    if hospede_delete:
        db.delete(hospede_delete)
        db.commit()
        print("   -> Hóspede removido com sucesso!")

    # ==========================================
    # PARTE 4: CONSULTAS COM RELACIONAMENTO
    # ==========================================
    
    print("\n5. [CONSULTA 1 - JOIN] Listar Reservas trazendo os dados do Hóspede (Relacionamento N:1)...")
    reservas_ativas = db.query(Reserva).join(Hospede).limit(3).all()
    for res in reservas_ativas:
         print(f"   - Reserva #{res.id_reserva} | Hóspede: {res.hospede.nome} | Check-in: {res.data_entrada}")

    print("\n6. [CONSULTA 2 - JOIN] Listar Quartos e o Nome da sua Categoria (Relacionamento N:1)...")
    quartos_cat = db.query(Quarto).join(CategoriaQuarto).limit(3).all()
    for q in quartos_cat:
        print(f"   - Quarto: {q.numero_quarto} | Categoria: {q.categoria.nome_tipo} | Status: {q.status}")

    print("\n7. [CONSULTA 3 - FILTRO + ORDENAÇÃO] Top categorias mais caras ordenadas por tarifa (DESC)...")
    top_categorias = db.query(CategoriaQuarto).filter(CategoriaQuarto.capacidade_pessoas >= 2).order_by(desc(CategoriaQuarto.tarifa_base)).all()
    for c in top_categorias:
        print(f"   - Categoria: {c.nome_tipo} | Tarifa: R$ {c.tarifa_base} | Capacidade: {c.capacidade_pessoas}")

    print("\n--- OPERAÇÕES CONCLUÍDAS COM SUCESSO! ---")

if __name__ == "__main__":
    run()