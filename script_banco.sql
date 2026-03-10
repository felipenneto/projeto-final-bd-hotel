/*	Universidade Federal do Cariri - UFCA
	Análise e Desenvolvimento de Sistemas
	Projeto de Banco de Dados
	Projeto Final - Sistemas de Reserva de Hotel
	Script Geral: DDL, DML, Mecanismos e Otimizações
	Nome: Felipe Alves Bezerra Neto
	Matrícula: 2025017048
*/

-- ==========================================================
-- 0. LIMPEZA DO AMBIENTE (Evita erros ao rodar o script novamente)
-- ==========================================================
DROP VIEW IF EXISTS vw_detalhes_reserva CASCADE;
DROP MATERIALIZED VIEW IF EXISTS mvw_receita_por_categoria CASCADE;
DROP TABLE IF EXISTS tb_log_reserva CASCADE;
DROP TABLE IF EXISTS tb_consumo_reserva CASCADE;
DROP TABLE IF EXISTS tb_pagamento CASCADE;
DROP TABLE IF EXISTS tb_reserva CASCADE;
DROP TABLE IF EXISTS tb_quarto CASCADE;
DROP TABLE IF EXISTS tb_servico_adicional CASCADE;
DROP TABLE IF EXISTS tb_hospede CASCADE;
DROP TABLE IF EXISTS tb_categoria_quarto CASCADE;

-- ==========================================================
-- 1. CRIAÇÃO DAS TABELAS COM CONSTRAINTS (ETAPAS 3 e 4)
-- ==========================================================

CREATE TABLE tb_categoria_quarto (
    id_categoria SERIAL PRIMARY KEY,
    nome_tipo VARCHAR(50) NOT NULL,
    capacidade_pessoas INTEGER NOT NULL,
    tarifa_base DECIMAL(10, 2) NOT NULL,
    CONSTRAINT ck_capacidade_valida CHECK (capacidade_pessoas > 0),
    CONSTRAINT ck_tarifa_positiva CHECK (tarifa_base >= 0)
);

CREATE TABLE tb_hospede (
    id_hospede SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    documento VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL,
    telefone VARCHAR(20),
    CONSTRAINT un_hospede_documento UNIQUE (documento),
    CONSTRAINT un_hospede_email UNIQUE (email)
);

CREATE TABLE tb_servico_adicional (
    id_servico SERIAL PRIMARY KEY,
    descricao VARCHAR(100) NOT NULL,
    valor_unitario DECIMAL(10, 2) NOT NULL,
    CONSTRAINT ck_valor_servico_positivo CHECK (valor_unitario >= 0)
);

CREATE TABLE tb_quarto (
    numero_quarto INTEGER PRIMARY KEY,
    status VARCHAR(20) NOT NULL DEFAULT 'DISPONIVEL',
    motivo_bloqueio VARCHAR(255),
    id_categoria INTEGER NOT NULL,
    CONSTRAINT ck_status_quarto_valido CHECK (status IN ('DISPONIVEL', 'OCUPADO', 'MANUTENCAO', 'BLOQUEADO', 'RESERVADO', 'CHECKOUT')),
    CONSTRAINT fk_quarto_categoria FOREIGN KEY (id_categoria) 
        REFERENCES tb_categoria_quarto (id_categoria) ON DELETE RESTRICT
);

CREATE TABLE tb_reserva (
    id_reserva SERIAL PRIMARY KEY,
    data_entrada DATE NOT NULL,
    data_saida DATE NOT NULL,
    qtd_hospedes INTEGER NOT NULL,
    valor_total DECIMAL(10, 2),
    origem VARCHAR(50), 
    status_reserva VARCHAR(20) NOT NULL DEFAULT 'PENDENTE',
    id_hospede INTEGER NOT NULL,
    numero_quarto INTEGER NOT NULL,
    CONSTRAINT ck_datas_validas CHECK (data_saida >= data_entrada),
    CONSTRAINT ck_status_reserva_valido CHECK (status_reserva IN ('PENDENTE', 'CONFIRMADA', 'CHECKIN', 'CHECKOUT', 'CANCELADA', 'NO_SHOW', 'FINALIZADA')),
    CONSTRAINT fk_reserva_hospede FOREIGN KEY (id_hospede) 
        REFERENCES tb_hospede (id_hospede) ON DELETE RESTRICT,
    CONSTRAINT fk_reserva_quarto FOREIGN KEY (numero_quarto) 
        REFERENCES tb_quarto (numero_quarto) ON DELETE RESTRICT
);

CREATE TABLE tb_pagamento (
    id_pagamento SERIAL PRIMARY KEY,
    data_pagamento DATE NOT NULL DEFAULT CURRENT_DATE,
    forma_pagto VARCHAR(50) NOT NULL, 
    valor_pago DECIMAL(10, 2) NOT NULL,
    id_reserva INTEGER NOT NULL,
    CONSTRAINT ck_valor_pago_positivo CHECK (valor_pago > 0),
    CONSTRAINT fk_pagamento_reserva FOREIGN KEY (id_reserva) 
        REFERENCES tb_reserva (id_reserva) ON DELETE CASCADE
);

CREATE TABLE tb_consumo_reserva (
    id_consumo SERIAL PRIMARY KEY,
    data_lancamento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    quantidade INTEGER NOT NULL DEFAULT 1,
    id_reserva INTEGER NOT NULL,
    id_servico INTEGER NOT NULL,
    CONSTRAINT ck_qtd_consumo_positiva CHECK (quantidade > 0),
    CONSTRAINT fk_consumo_reserva FOREIGN KEY (id_reserva) 
        REFERENCES tb_reserva (id_reserva) ON DELETE CASCADE,
    CONSTRAINT fk_consumo_servico FOREIGN KEY (id_servico) 
        REFERENCES tb_servico_adicional (id_servico) ON DELETE RESTRICT
);

CREATE TABLE tb_log_reserva (
    id_log SERIAL PRIMARY KEY,
    id_reserva INTEGER NOT NULL,
    status_anterior VARCHAR(20),
    status_novo VARCHAR(20),
    data_alteracao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================================
-- 2. OTIMIZAÇÃO DE CONSULTAS (ETAPA 6 - ÍNDICES)
-- ==========================================================
CREATE INDEX idx_reserva_data_entrada ON tb_reserva(data_entrada);
CREATE INDEX idx_hospede_nome ON tb_hospede(nome varchar_pattern_ops);
CREATE INDEX idx_reserva_fk_hospede ON tb_reserva(id_hospede);

-- ==========================================================
-- 3. VIEWS, TRIGGERS E PROCEDURES (ETAPA 5)
-- ==========================================================

-- VIEW
CREATE OR REPLACE VIEW vw_detalhes_reserva AS
SELECT 
    r.id_reserva, h.nome AS nome_hospede, h.telefone, q.numero_quarto,
    r.data_entrada, r.data_saida, r.status_reserva
FROM tb_reserva r
INNER JOIN tb_hospede h ON r.id_hospede = h.id_hospede
INNER JOIN tb_quarto q ON r.numero_quarto = q.numero_quarto;

-- VIEW MATERIALIZADA
CREATE MATERIALIZED VIEW mvw_receita_por_categoria AS
SELECT 
    c.nome_tipo AS categoria, COUNT(r.id_reserva) AS total_reservas, COALESCE(SUM(r.valor_total), 0) AS receita_total
FROM tb_categoria_quarto c
LEFT JOIN tb_quarto q ON c.id_categoria = q.id_categoria
LEFT JOIN tb_reserva r ON q.numero_quarto = r.numero_quarto
GROUP BY c.nome_tipo;

-- TRIGGER 1: Padronizar email
CREATE OR REPLACE FUNCTION fn_padronizar_email_hospede() RETURNS TRIGGER AS $$
BEGIN
    NEW.email := LOWER(NEW.email);
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_padronizar_email
BEFORE INSERT OR UPDATE ON tb_hospede
FOR EACH ROW EXECUTE FUNCTION fn_padronizar_email_hospede();

-- TRIGGER 2: Log de alteração de status da reserva
CREATE OR REPLACE FUNCTION fn_log_status_reserva() RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status_reserva IS DISTINCT FROM NEW.status_reserva THEN
        INSERT INTO tb_log_reserva (id_reserva, status_anterior, status_novo)
        VALUES (NEW.id_reserva, OLD.status_reserva, NEW.status_reserva);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_log_status_reserva
AFTER UPDATE ON tb_reserva
FOR EACH ROW EXECUTE FUNCTION fn_log_status_reserva();

-- PROCEDURE: Checkout
CREATE OR REPLACE PROCEDURE sp_realizar_checkout(p_id_reserva INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE v_numero_quarto INTEGER;
BEGIN
    UPDATE tb_reserva SET status_reserva = 'CHECKOUT' 
    WHERE id_reserva = p_id_reserva RETURNING numero_quarto INTO v_numero_quarto;

    IF v_numero_quarto IS NOT NULL THEN
        UPDATE tb_quarto SET status = 'DISPONIVEL' WHERE numero_quarto = v_numero_quarto;
    END IF;
END;
$$;

-- ==========================================================
-- 4. CARGA DE DADOS DE TESTE (DML)
-- ==========================================================

INSERT INTO tb_categoria_quarto (nome_tipo, capacidade_pessoas, tarifa_base) VALUES 
('Simples', 1, 150.00), ('Duplo', 2, 280.00), ('Luxo', 4, 600.00);

INSERT INTO tb_hospede (nome, documento, email, telefone) VALUES 
('João Silva', '123.456.789-00', 'joao@email.com', '11999990001'),
('Maria Oliveira', '234.567.890-11', 'maria@email.com', '21988880002'),
('Carlos Souza', '345.678.901-22', 'carlos@email.com', '31977770003'),
('Ana Pereira', '456.789.012-33', 'ana@email.com', '41966660004');

INSERT INTO tb_servico_adicional (descricao, valor_unitario) VALUES 
('Café da Manhã Extra', 35.00), ('Estacionamento Diária', 25.00),
('Lavanderia - Peça', 15.00), ('Frigobar - Água', 6.00);

INSERT INTO tb_quarto (numero_quarto, status, id_categoria) VALUES 
(101, 'OCUPADO', 1), (102, 'DISPONIVEL', 1),
(201, 'CHECKOUT', 2), (202, 'MANUTENCAO', 2), (301, 'RESERVADO', 3);

INSERT INTO tb_reserva (data_entrada, data_saida, qtd_hospedes, valor_total, origem, status_reserva, id_hospede, numero_quarto) VALUES 
('2026-02-01', '2026-02-05', 1, 600.00, 'Site', 'CHECKIN', 1, 101),
('2026-01-28', '2026-01-30', 2, 560.00, 'Booking', 'FINALIZADA', 2, 201),
('2026-02-10', '2026-02-15', 3, 3000.00, 'Balcao', 'CONFIRMADA', 3, 301),
('2026-02-02', '2026-02-03', 1, 150.00, 'Site', 'CANCELADA', 4, 102);

INSERT INTO tb_pagamento (forma_pagto, valor_pago, id_reserva) VALUES 
('Cartão Crédito', 300.00, 1), ('Pix', 560.00, 2), ('Dinheiro', 500.00, 3);

INSERT INTO tb_consumo_reserva (quantidade, id_reserva, id_servico) VALUES 
(2, 1, 4), (1, 1, 2), (3, 2, 1);