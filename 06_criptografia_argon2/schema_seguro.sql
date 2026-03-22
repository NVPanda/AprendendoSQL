-- ============================================================
-- MÓDULO 6: CRIPTOGRAFIA COM ARGON2
-- Schema seguro de referência para aplicações reais com PostgreSQL
--
-- IMPORTANTE: O hashing Argon2 ocorre na APLICAÇÃO, não aqui.
-- Este arquivo mostra COMO modelar as tabelas corretamente.
-- ============================================================

CREATE SCHEMA IF NOT EXISTS seguro;

SET search_path TO seguro;

-- Habilitar pgcrypto para funções auxiliares (tokens, criptografia de campos)
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- ============================================================
-- BLOCO 1: SISTEMA DE AUTENTICAÇÃO COMPLETO
-- Modelo correto de tabela de usuários com Argon2
-- ============================================================

CREATE TABLE usuarios (
    usuario_id      SERIAL PRIMARY KEY,
    nome            VARCHAR(120) NOT NULL,

    -- E-mail em texto puro: necessário para lookup (WHERE email = ?)
    -- Proteja via controle de acesso (RBAC) e TLS, não por criptografia
    email           VARCHAR(150) NOT NULL UNIQUE,

    -- ✅ Hash Argon2id gerado pela aplicação antes do INSERT
    -- Formato: $argon2id$v=19$m=19456,t=2,p=1$<salt>$<hash>
    -- Tamanho típico: ~97 caracteres
    senha_hash      TEXT NOT NULL,

    -- ✅ Token de verificação de e-mail
    -- O token REAL (ex: UUID v4) é enviado por e-mail
    -- O banco guarda apenas o SHA-256 hex do token (64 chars)
    token_verif_hash   TEXT,
    token_verif_expira TIMESTAMPTZ,
    email_verificado   BOOLEAN NOT NULL DEFAULT FALSE,

    -- ✅ Token de recuperação de senha
    -- Mesmo princípio: token real por e-mail; hash no banco
    token_reset_hash   TEXT,
    token_reset_expira TIMESTAMPTZ,

    -- Controle de sessão e segurança
    ativo              BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em          TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    atualizado_em      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ultimo_login       TIMESTAMPTZ,
    ip_ultimo_login    INET,

    -- ✅ Proteção contra brute force
    tentativas_login   SMALLINT NOT NULL DEFAULT 0,
    bloqueado_ate      TIMESTAMPTZ
);

COMMENT ON COLUMN usuarios.senha_hash IS
    'Hash Argon2id gerado pela aplicação. NUNCA armazene a senha em texto puro.';
COMMENT ON COLUMN usuarios.token_reset_hash IS
    'SHA-256 do token de reset enviado por e-mail. O token real nunca é armazenado.';

-- Índice para lookup de token de reset (verificação)
CREATE INDEX idx_usuarios_email           ON usuarios(email);
CREATE INDEX idx_usuarios_token_reset     ON usuarios(token_reset_hash)
    WHERE token_reset_hash IS NOT NULL;
CREATE INDEX idx_usuarios_token_verif     ON usuarios(token_verif_hash)
    WHERE token_verif_hash IS NOT NULL;

-- ============================================================
-- BLOCO 2: LOG DE SESSÕES (auditoria de logins)
-- ============================================================

CREATE TABLE sessoes (
    sessao_id    SERIAL PRIMARY KEY,
    usuario_id   INT          NOT NULL REFERENCES usuarios(usuario_id),

    -- ✅ Token de sessão: guarde o hash SHA-256 no banco
    -- O token real vai no cookie/header da aplicação
    token_hash   TEXT         NOT NULL UNIQUE,

    ip           INET,
    user_agent   TEXT,
    criado_em    TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    expira_em    TIMESTAMPTZ  NOT NULL,
    revogado     BOOLEAN      NOT NULL DEFAULT FALSE,
    revogado_em  TIMESTAMPTZ
);

CREATE INDEX idx_sessoes_usuario    ON sessoes(usuario_id);
CREATE INDEX idx_sessoes_token_hash ON sessoes(token_hash);
CREATE INDEX idx_sessoes_ativas     ON sessoes(usuario_id, expira_em)
    WHERE NOT revogado;

-- ============================================================
-- BLOCO 3: DADOS PESSOAIS COM CRIPTOGRAFIA (LGPD)
-- Exemplo: CPF e dados sensíveis com AES-256 via app layer
-- ============================================================

CREATE TABLE dados_pessoais_sensiveis (
    dado_id      SERIAL PRIMARY KEY,
    usuario_id   INT   NOT NULL UNIQUE REFERENCES usuarios(usuario_id),

    -- ✅ CPF: armazene o HASH para lookup único
    --    e os bytes CIFRADOS para recuperação quando necessário
    cpf_hash     TEXT  NOT NULL UNIQUE, -- SHA-256(cpf + app_secret) para lookup
    cpf_cifrado  BYTEA,                 -- AES-256-GCM(cpf) pela aplicação
    cpf_iv       BYTEA,                 -- IV único por registro (16 bytes)

    -- ✅ Mesma estratégia para outros dados ultrassensíveis
    data_nasc_cifrada BYTEA,            -- AES-256-GCM(data_nascimento)
    data_nasc_iv      BYTEA,

    -- Metadados (não sensíveis)
    versao_cript SMALLINT NOT NULL DEFAULT 1, -- para rotação de chaves
    criado_em    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    atualizado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE dados_pessoais_sensiveis IS
    'Dados pessoais ultrassensíveis (LGPD art. 11). '
    'Todos os campos sensíveis são criptografados AES-256-GCM pela aplicação. '
    'A chave de criptografia NÃO é armazenada no banco — use um KMS externo.';

-- ============================================================
-- BLOCO 4: CARTÕES DE PAGAMENTO (PCI-DSS)
-- Padrão correto: usar token do gateway, nunca o número raw
-- ============================================================

CREATE TABLE metodos_pagamento (
    metodo_id      SERIAL PRIMARY KEY,
    usuario_id     INT NOT NULL REFERENCES usuarios(usuario_id),

    -- ✅ Token do gateway de pagamento (Stripe, PagSeguro, etc.)
    -- Este token representa o cartão no gateway — não revela o número
    gateway        VARCHAR(30)  NOT NULL, -- 'stripe', 'pagseguro', 'cielo'
    gateway_token  VARCHAR(200) NOT NULL, -- ex: 'pm_1OqXYZ...' (Stripe)

    -- ✅ Últimos 4 dígitos (para exibição ao usuário) — OK em texto puro
    ultimos_4      CHAR(4)      NOT NULL,
    bandeira       VARCHAR(20),           -- 'Visa', 'Mastercard', etc.
    nome_titular   VARCHAR(80),
    validade_mes   SMALLINT,
    validade_ano   SMALLINT,
    principal      BOOLEAN NOT NULL DEFAULT FALSE,

    -- ❌ NUNCA adicione estas colunas:
    -- numero_cartao TEXT  -- proibido pelo PCI-DSS sem certificação SAQ-D
    -- cvv           TEXT  -- PROIBIDO armazenar, mesmo criptografado

    criado_em TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE metodos_pagamento IS
    'PCI-DSS: Use sempre tokens do gateway de pagamento. '
    'NUNCA armazene o número completo do cartão ou CVV.';

-- ============================================================
-- BLOCO 5: PRONTUÁRIO MÉDICO (LGPD + CFM)
-- Dados de saúde exigem criptografia obrigatória
-- ============================================================

CREATE TABLE prontuarios_seguros (
    prontuario_id  SERIAL PRIMARY KEY,
    paciente_id    INT   NOT NULL, -- FK para tabela de pacientes

    -- ✅ Conteúdo do prontuário criptografado AES-256-GCM pela aplicação
    -- O médico lê e escreve via interface; a camada de app cifra/decifra
    conteudo_cifrado BYTEA NOT NULL,
    conteudo_iv      BYTEA NOT NULL,

    -- Metadados não sensíveis (para organização e busca)
    tipo             VARCHAR(50) NOT NULL, -- 'anamnese', 'prescricao', 'exame'
    medico_id        INT NOT NULL,         -- FK para medicos
    data_registro    DATE NOT NULL DEFAULT CURRENT_DATE,

    -- Auditoria obrigatória (CFM requer rastrear quem acessou)
    criado_em        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    versao_cript     SMALLINT NOT NULL DEFAULT 1
);

COMMENT ON TABLE prontuarios_seguros IS
    'LGPD art. 11 + Resolução CFM 1.638/2002: '
    'Dados de saúde são dados sensíveis por definição. '
    'Criptografia pelo app-layer com chave gerenciada por KMS.';

-- ============================================================
-- BLOCO 6: AUDITORIA DE ACESSO A DADOS SENSÍVEIS
-- Rastreie quem acessou o quê e quando
-- ============================================================

CREATE TABLE auditoria_acesso (
    auditoria_id SERIAL PRIMARY KEY,
    usuario_id   INT          NOT NULL,  -- quem acessou
    tabela       VARCHAR(80)  NOT NULL,  -- qual tabela
    registro_id  INT          NOT NULL,  -- qual registro (PK)
    operacao     VARCHAR(10)  NOT NULL   -- 'SELECT', 'UPDATE', 'DELETE'
                 CHECK (operacao IN ('SELECT','INSERT','UPDATE','DELETE')),
    ip           INET,
    user_agent   TEXT,
    acessado_em  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_auditoria_usuario ON auditoria_acesso(usuario_id);
CREATE INDEX idx_auditoria_tabela  ON auditoria_acesso(tabela, registro_id);
CREATE INDEX idx_auditoria_data    ON auditoria_acesso(acessado_em);

-- ============================================================
-- BLOCO 7: FUNÇÕES AUXILIARES COM PGCRYPTO
-- Geração segura de tokens dentro do PostgreSQL
-- ============================================================

-- Gera um token seguro aleatório (hex de 32 bytes = 256 bits de entropia)
-- Use: SELECT seguro.gerar_token();
CREATE OR REPLACE FUNCTION seguro.gerar_token()
RETURNS TEXT AS $$
    SELECT encode(gen_random_bytes(32), 'hex');
$$ LANGUAGE SQL;

-- Calcula SHA-256 de um texto (para guardar hash de tokens)
-- Use: SELECT seguro.hash_token('meu-token-raw');
CREATE OR REPLACE FUNCTION seguro.hash_token(token_raw TEXT)
RETURNS TEXT AS $$
    SELECT encode(digest(token_raw, 'sha256'), 'hex');
$$ LANGUAGE SQL;

-- Função que verifica se uma sessão é válida (não revogada e não expirada)
-- A aplicação usa para validar cada request autenticado
-- Use: SELECT seguro.sessao_valida('hash-do-token');
CREATE OR REPLACE FUNCTION seguro.sessao_valida(p_token_hash TEXT)
RETURNS TABLE(usuario_id INT, expira_em TIMESTAMPTZ) AS $$
    SELECT s.usuario_id, s.expira_em
    FROM seguro.sessoes s
    JOIN seguro.usuarios u ON u.usuario_id = s.usuario_id
    WHERE s.token_hash = p_token_hash
      AND NOT s.revogado
      AND s.expira_em > NOW()
      AND u.ativo = TRUE
      AND (u.bloqueado_ate IS NULL OR u.bloqueado_ate < NOW());
$$ LANGUAGE SQL;

-- Registra tentativa de login falha e bloqueia conta se necessário
-- Use: SELECT seguro.registrar_tentativa_falha('usuario@email.com');
CREATE OR REPLACE FUNCTION seguro.registrar_tentativa_falha(p_email TEXT)
RETURNS VOID AS $$
    UPDATE seguro.usuarios
    SET
        tentativas_login = tentativas_login + 1,
        bloqueado_ate = CASE
            WHEN tentativas_login + 1 >= 10
                THEN NOW() + INTERVAL '1 hour'
            WHEN tentativas_login + 1 >= 5
                THEN NOW() + INTERVAL '15 minutes'
            ELSE bloqueado_ate
        END
    WHERE email = p_email;
$$ LANGUAGE SQL;

-- Reseta contador de tentativas após login bem-sucedido
-- Use: SELECT seguro.registrar_login_sucesso(1, '192.168.1.1');
CREATE OR REPLACE FUNCTION seguro.registrar_login_sucesso(
    p_usuario_id INT,
    p_ip TEXT
)
RETURNS VOID AS $$
    UPDATE seguro.usuarios
    SET
        tentativas_login = 0,
        bloqueado_ate    = NULL,
        ultimo_login     = NOW(),
        ip_ultimo_login  = p_ip::INET
    WHERE usuario_id = p_usuario_id;
$$ LANGUAGE SQL;

-- ============================================================
-- BLOCO 8: POLÍTICAS DE ROW LEVEL SECURITY (RLS)
-- Cada usuário só vê seus próprios dados — linha por linha
-- ============================================================

-- Habilite RLS nas tabelas sensíveis (execute como superuser)
ALTER TABLE seguro.dados_pessoais_sensiveis ENABLE ROW LEVEL SECURITY;
ALTER TABLE seguro.metodos_pagamento        ENABLE ROW LEVEL SECURITY;

-- Política: cada usuário só vê seus próprios registros
-- (A aplicação define app.usuario_id antes de cada query)
CREATE POLICY dados_pessoais_proprio_usuario
    ON seguro.dados_pessoais_sensiveis
    FOR ALL
    USING (usuario_id = current_setting('app.usuario_id')::INT);

CREATE POLICY metodo_pagamento_proprio_usuario
    ON seguro.metodos_pagamento
    FOR ALL
    USING (usuario_id = current_setting('app.usuario_id')::INT);

-- A aplicação define o contexto antes de qualquer query:
-- SET LOCAL app.usuario_id = '42';
-- SELECT * FROM seguro.dados_pessoais_sensiveis; -- só retorna linha do usuário 42
