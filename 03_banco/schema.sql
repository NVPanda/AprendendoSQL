-- ============================================================
-- MÓDULO 3: BANCO
-- Sistema bancário com contas, transações e empréstimos
-- PostgreSQL 15+
-- ============================================================

CREATE SCHEMA IF NOT EXISTS banco;

SET search_path TO banco;

-- --------------------------------------------------------
-- AGÊNCIAS
-- --------------------------------------------------------
CREATE TABLE agencias (
    agencia_id  SERIAL PRIMARY KEY,
    codigo      VARCHAR(10)  NOT NULL UNIQUE,
    nome        VARCHAR(100) NOT NULL,
    cidade      VARCHAR(80)  NOT NULL,
    uf          CHAR(2)      NOT NULL,
    telefone    VARCHAR(20)
);

-- --------------------------------------------------------
-- CLIENTES
-- --------------------------------------------------------
CREATE TABLE clientes (
    cliente_id      SERIAL PRIMARY KEY,
    nome            VARCHAR(120) NOT NULL,
    cpf_cnpj        VARCHAR(14)  NOT NULL UNIQUE,
    tipo            CHAR(2)      NOT NULL CHECK (tipo IN ('PF','PJ')),
    data_nascimento DATE,
    email           VARCHAR(150),
    telefone        VARCHAR(20),
    agencia_id      INT          REFERENCES agencias(agencia_id),
    criado_em       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- --------------------------------------------------------
-- CONTAS
-- --------------------------------------------------------
CREATE TABLE contas (
    conta_id    SERIAL PRIMARY KEY,
    cliente_id  INT            NOT NULL REFERENCES clientes(cliente_id),
    agencia_id  INT            NOT NULL REFERENCES agencias(agencia_id),
    numero      VARCHAR(20)    NOT NULL UNIQUE,
    tipo        VARCHAR(20)    NOT NULL CHECK (tipo IN ('corrente','poupanca','salario')),
    saldo       NUMERIC(15,2)  NOT NULL DEFAULT 0,
    limite      NUMERIC(10,2)  NOT NULL DEFAULT 0,
    status      VARCHAR(15)    NOT NULL DEFAULT 'ativa'
                CHECK (status IN ('ativa','bloqueada','encerrada')),
    aberta_em   DATE           NOT NULL DEFAULT CURRENT_DATE
);

-- --------------------------------------------------------
-- TRANSAÇÕES
-- --------------------------------------------------------
CREATE TABLE transacoes (
    transacao_id  SERIAL PRIMARY KEY,
    conta_id      INT            NOT NULL REFERENCES contas(conta_id),
    tipo          VARCHAR(20)    NOT NULL CHECK (tipo IN (
                      'deposito','saque','transferencia_entrada',
                      'transferencia_saida','pagamento','estorno','tarifa'
                  )),
    valor         NUMERIC(15,2)  NOT NULL CHECK (valor > 0),
    descricao     VARCHAR(200),
    conta_destino INT            REFERENCES contas(conta_id),
    realizada_em  TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

-- --------------------------------------------------------
-- EMPRÉSTIMOS
-- --------------------------------------------------------
CREATE TABLE emprestimos (
    emprestimo_id  SERIAL PRIMARY KEY,
    cliente_id     INT            NOT NULL REFERENCES clientes(cliente_id),
    conta_id       INT            NOT NULL REFERENCES contas(conta_id),
    valor_total    NUMERIC(12,2)  NOT NULL,
    taxa_juros     NUMERIC(5,4)   NOT NULL,
    num_parcelas   SMALLINT       NOT NULL,
    status         VARCHAR(20)    NOT NULL DEFAULT 'ativo'
                   CHECK (status IN ('ativo','quitado','inadimplente')),
    contratado_em  DATE           NOT NULL DEFAULT CURRENT_DATE
);

-- --------------------------------------------------------
-- PARCELAS DOS EMPRÉSTIMOS
-- --------------------------------------------------------
CREATE TABLE parcelas (
    parcela_id    SERIAL PRIMARY KEY,
    emprestimo_id INT            NOT NULL REFERENCES emprestimos(emprestimo_id),
    numero        SMALLINT       NOT NULL,
    valor         NUMERIC(10,2)  NOT NULL,
    vencimento    DATE           NOT NULL,
    pago_em       DATE,
    status        VARCHAR(15)    NOT NULL DEFAULT 'pendente'
                  CHECK (status IN ('pendente','pago','atrasado'))
);

-- --------------------------------------------------------
-- ÍNDICES
-- --------------------------------------------------------
CREATE INDEX idx_transacoes_conta    ON transacoes(conta_id);
CREATE INDEX idx_transacoes_data     ON transacoes(realizada_em);
CREATE INDEX idx_parcelas_emprestimo ON parcelas(emprestimo_id);
CREATE INDEX idx_contas_cliente      ON contas(cliente_id);
