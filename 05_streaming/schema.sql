-- ============================================================
-- MÓDULO 5: STREAMING
-- Plataforma de streaming de vídeo/música
-- PostgreSQL 15+
-- ============================================================

CREATE SCHEMA IF NOT EXISTS streaming;

SET search_path TO streaming;

-- --------------------------------------------------------
-- PLANOS
-- --------------------------------------------------------
CREATE TABLE planos (
    plano_id         SERIAL PRIMARY KEY,
    nome             VARCHAR(50)   NOT NULL UNIQUE,
    preco_mensal     NUMERIC(8,2)  NOT NULL,
    max_telas        SMALLINT      NOT NULL DEFAULT 1,
    qualidade_max    VARCHAR(10)   NOT NULL CHECK (qualidade_max IN ('SD','HD','FHD','4K')),
    permite_download BOOLEAN       NOT NULL DEFAULT FALSE
);

-- --------------------------------------------------------
-- USUÁRIOS
-- --------------------------------------------------------
CREATE TABLE usuarios (
    usuario_id   SERIAL PRIMARY KEY,
    nome         VARCHAR(120) NOT NULL,
    email        VARCHAR(150) NOT NULL UNIQUE,
    senha_hash   VARCHAR(255) NOT NULL,
    pais         CHAR(2)      NOT NULL DEFAULT 'BR',
    criado_em    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    ultimo_login TIMESTAMPTZ
);

-- --------------------------------------------------------
-- ASSINATURAS (usuário ↔ plano)
-- --------------------------------------------------------
CREATE TABLE assinaturas (
    assinatura_id  SERIAL PRIMARY KEY,
    usuario_id     INT           NOT NULL REFERENCES usuarios(usuario_id),
    plano_id       INT           NOT NULL REFERENCES planos(plano_id),
    inicio         DATE          NOT NULL,
    fim            DATE,
    status         VARCHAR(15)   NOT NULL DEFAULT 'ativa'
                   CHECK (status IN ('ativa','cancelada','pausada','expirada')),
    renovacao_auto BOOLEAN       NOT NULL DEFAULT TRUE
);

-- --------------------------------------------------------
-- GÊNEROS DE CONTEÚDO
-- --------------------------------------------------------
CREATE TABLE generos (
    genero_id SERIAL PRIMARY KEY,
    nome      VARCHAR(50) NOT NULL UNIQUE
);

-- --------------------------------------------------------
-- CONTEÚDOS (filmes, séries, documentários)
-- --------------------------------------------------------
CREATE TABLE conteudos (
    conteudo_id        SERIAL PRIMARY KEY,
    titulo             VARCHAR(200)  NOT NULL,
    tipo               VARCHAR(20)   NOT NULL CHECK (tipo IN ('filme','serie','documentario','show')),
    ano_lancamento     SMALLINT,
    duracao_min        SMALLINT,
    classificacao_etaria VARCHAR(5),
    sinopse            TEXT,
    nota_media         NUMERIC(3,1)  CHECK (nota_media BETWEEN 0 AND 10),
    ativo              BOOLEAN       NOT NULL DEFAULT TRUE,
    adicionado_em      DATE          NOT NULL DEFAULT CURRENT_DATE
);

-- --------------------------------------------------------
-- CONTEÚDO ↔ GÊNERO (N:N)
-- --------------------------------------------------------
CREATE TABLE conteudo_generos (
    conteudo_id INT NOT NULL REFERENCES conteudos(conteudo_id),
    genero_id   INT NOT NULL REFERENCES generos(genero_id),
    PRIMARY KEY (conteudo_id, genero_id)
);

-- --------------------------------------------------------
-- HISTÓRICO DE REPRODUÇÃO
-- --------------------------------------------------------
CREATE TABLE historico_reproducao (
    historico_id SERIAL PRIMARY KEY,
    usuario_id   INT          NOT NULL REFERENCES usuarios(usuario_id),
    conteudo_id  INT          NOT NULL REFERENCES conteudos(conteudo_id),
    iniciado_em  TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    concluido    BOOLEAN      NOT NULL DEFAULT FALSE,
    percentual   SMALLINT     NOT NULL DEFAULT 0 CHECK (percentual BETWEEN 0 AND 100),
    dispositivo  VARCHAR(30)  CHECK (dispositivo IN ('tv','celular','tablet','computador','console'))
);

-- --------------------------------------------------------
-- AVALIAÇÕES
-- --------------------------------------------------------
CREATE TABLE avaliacoes (
    avaliacao_id SERIAL PRIMARY KEY,
    usuario_id   INT          NOT NULL REFERENCES usuarios(usuario_id),
    conteudo_id  INT          NOT NULL REFERENCES conteudos(conteudo_id),
    nota         SMALLINT     NOT NULL CHECK (nota BETWEEN 1 AND 10),
    comentario   TEXT,
    criado_em    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    UNIQUE (usuario_id, conteudo_id)
);

-- --------------------------------------------------------
-- ÍNDICES
-- --------------------------------------------------------
CREATE INDEX idx_historico_usuario   ON historico_reproducao(usuario_id);
CREATE INDEX idx_historico_conteudo  ON historico_reproducao(conteudo_id);
CREATE INDEX idx_historico_data      ON historico_reproducao(iniciado_em);
CREATE INDEX idx_assinaturas_usuario ON assinaturas(usuario_id);
CREATE INDEX idx_avaliacoes_conteudo ON avaliacoes(conteudo_id);
