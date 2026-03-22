-- ============================================================
-- MÓDULO 1: E-COMMERCE
-- Sistema de loja virtual com clientes, produtos e pedidos
-- PostgreSQL 15+
-- ============================================================

CREATE SCHEMA IF NOT EXISTS ecommerce;

SET search_path TO ecommerce;

-- --------------------------------------------------------
-- CLIENTES
-- --------------------------------------------------------
CREATE TABLE clientes (
    cliente_id   SERIAL PRIMARY KEY,
    nome         VARCHAR(120) NOT NULL,
    email        VARCHAR(150) NOT NULL UNIQUE,
    cpf          CHAR(11)     NOT NULL UNIQUE,
    telefone     VARCHAR(20),
    data_nascimento DATE,
    criado_em    TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- --------------------------------------------------------
-- ENDEREÇOS (um cliente pode ter vários)
-- --------------------------------------------------------
CREATE TABLE enderecos (
    endereco_id  SERIAL PRIMARY KEY,
    cliente_id   INT          NOT NULL REFERENCES clientes(cliente_id) ON DELETE CASCADE,
    tipo         VARCHAR(20)  NOT NULL CHECK (tipo IN ('residencial','comercial','entrega')),
    logradouro   VARCHAR(200) NOT NULL,
    numero       VARCHAR(10)  NOT NULL,
    complemento  VARCHAR(80),
    bairro       VARCHAR(80)  NOT NULL,
    cidade       VARCHAR(80)  NOT NULL,
    uf           CHAR(2)      NOT NULL,
    cep          CHAR(8)      NOT NULL,
    principal    BOOLEAN      NOT NULL DEFAULT FALSE
);

-- --------------------------------------------------------
-- CATEGORIAS (hierárquica: categoria pai/filho)
-- --------------------------------------------------------
CREATE TABLE categorias (
    categoria_id   SERIAL PRIMARY KEY,
    nome           VARCHAR(80)  NOT NULL,
    categoria_pai  INT          REFERENCES categorias(categoria_id)
);

-- --------------------------------------------------------
-- PRODUTOS
-- --------------------------------------------------------
CREATE TABLE produtos (
    produto_id   SERIAL PRIMARY KEY,
    categoria_id INT           REFERENCES categorias(categoria_id),
    nome         VARCHAR(150)  NOT NULL,
    descricao    TEXT,
    sku          VARCHAR(50)   NOT NULL UNIQUE,
    preco        NUMERIC(10,2) NOT NULL CHECK (preco >= 0),
    estoque      INT           NOT NULL DEFAULT 0 CHECK (estoque >= 0),
    ativo        BOOLEAN       NOT NULL DEFAULT TRUE,
    criado_em    TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- --------------------------------------------------------
-- PEDIDOS
-- --------------------------------------------------------
CREATE TABLE pedidos (
    pedido_id     SERIAL PRIMARY KEY,
    cliente_id    INT           NOT NULL REFERENCES clientes(cliente_id),
    endereco_id   INT           REFERENCES enderecos(endereco_id),
    status        VARCHAR(30)   NOT NULL DEFAULT 'aguardando_pagamento'
                  CHECK (status IN (
                      'aguardando_pagamento','pago','em_separacao',
                      'enviado','entregue','cancelado'
                  )),
    total         NUMERIC(12,2) NOT NULL DEFAULT 0,
    frete         NUMERIC(8,2)  NOT NULL DEFAULT 0,
    criado_em     TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
    atualizado_em TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- --------------------------------------------------------
-- ITENS DO PEDIDO
-- --------------------------------------------------------
CREATE TABLE itens_pedido (
    item_id      SERIAL PRIMARY KEY,
    pedido_id    INT           NOT NULL REFERENCES pedidos(pedido_id) ON DELETE CASCADE,
    produto_id   INT           NOT NULL REFERENCES produtos(produto_id),
    quantidade   INT           NOT NULL CHECK (quantidade > 0),
    preco_unit   NUMERIC(10,2) NOT NULL,
    desconto     NUMERIC(10,2) NOT NULL DEFAULT 0,
    subtotal     NUMERIC(12,2) GENERATED ALWAYS AS
                     ((quantidade * preco_unit) - desconto) STORED
);

-- --------------------------------------------------------
-- PAGAMENTOS
-- --------------------------------------------------------
CREATE TABLE pagamentos (
    pagamento_id SERIAL PRIMARY KEY,
    pedido_id    INT           NOT NULL REFERENCES pedidos(pedido_id),
    metodo       VARCHAR(30)   NOT NULL
                 CHECK (metodo IN ('cartao_credito','cartao_debito','pix','boleto')),
    status       VARCHAR(20)   NOT NULL DEFAULT 'pendente'
                 CHECK (status IN ('pendente','aprovado','recusado','estornado')),
    valor        NUMERIC(12,2) NOT NULL,
    parcelas     SMALLINT      NOT NULL DEFAULT 1,
    pago_em      TIMESTAMPTZ
);

-- --------------------------------------------------------
-- ÍNDICES ÚTEIS
-- --------------------------------------------------------
CREATE INDEX idx_pedidos_cliente    ON pedidos(cliente_id);
CREATE INDEX idx_pedidos_status     ON pedidos(status);
CREATE INDEX idx_itens_pedido       ON itens_pedido(pedido_id);
CREATE INDEX idx_produtos_categoria ON produtos(categoria_id);
