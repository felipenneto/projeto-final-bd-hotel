# 🏨 Sistema de Reservas de Hotel - Integração ORM

Projeto final da disciplina de Projeto de Banco de Dados. O objetivo desta etapa foi conectar o banco de dados PostgreSQL estruturado nas etapas anteriores a uma aplicação Python utilizando **SQLAlchemy (ORM)**.

**Aluno:** Felipe Alves Bezerra Neto  
**Matrícula:** 2025017048  

---

## 🛠️ Tecnologias Utilizadas
* **Linguagem:** Python 3.13
* **ORM:** SQLAlchemy 2.0
* **Banco de Dados:** PostgreSQL
* **Driver:** pg8000 (Compatível com Python 3.13)

---

## 🚀 Como Configurar e Executar

### 1. Preparar o Banco de Dados
Execute o arquivo `script_banco.sql` (presente na raiz deste repositório) no seu SGBD (ex: DBeaver). Ele contém toda a estrutura de DDL, Constraints, Views, Triggers, Índices e a carga inicial de dados (DML).

### 2. Configurar Variáveis de Ambiente
Crie um arquivo chamado `.env` na raiz do projeto com as suas credenciais do PostgreSQL:

```env
DB_USER=seu_usuario
DB_PASSWORD=sua_senha
DB_HOST=localhost
DB_PORT=5432
DB_NAME=seu_banco
```

### 3. Instalar Dependências
Abra o terminal na pasta do projeto e execute:

```bash
pip install -r requirements.txt
```

### 4. Executar a Aplicação
Rode o script principal para realizar as operações de CRUD e Consultas com JOINs via ORM:

```bash
python main.py
```

---

## 📊 Evidências de Funcionamento (CRUD e JOINs)
O script `main.py` executa com sucesso as seguintes operações mapeadas:
1. **CREATE:** Inserção de 3 novos hóspedes.
2. **READ:** Listagem de hóspedes ordenada alfabeticamente.
3. **UPDATE:** Atualização do telefone de um hóspede específico.
4. **DELETE:** Remoção de um hóspede do sistema.
5. **CONSULTAS COM RELACIONAMENTO (JOIN):** - Consulta cruzando Reservas e Hóspedes (N:1).
   - Consulta cruzando Quartos e Categorias (N:1).
6. **FILTRO + ORDENAÇÃO:** Listagem de categorias filtradas por capacidade e ordenadas por tarifa (DESC).

![Evidência de Funcionamento](evidencia_orm.png)