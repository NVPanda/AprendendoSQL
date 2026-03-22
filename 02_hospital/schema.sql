-- ============================================================
-- MÓDULO 2: HOSPITAL
-- Sistema hospitalar com médicos, pacientes, consultas e prescrições
-- PostgreSQL 15+
-- ============================================================

CREATE SCHEMA IF NOT EXISTS hospital;

SET search_path TO hospital;

-- --------------------------------------------------------
-- ESPECIALIDADES MÉDICAS
-- --------------------------------------------------------
CREATE TABLE especialidades (
    especialidade_id SERIAL PRIMARY KEY,
    nome             VARCHAR(100) NOT NULL UNIQUE,
    descricao        TEXT
);

-- --------------------------------------------------------
-- MÉDICOS
-- --------------------------------------------------------
CREATE TABLE medicos (
    medico_id        SERIAL PRIMARY KEY,
    nome             VARCHAR(120) NOT NULL,
    crm              VARCHAR(20)  NOT NULL UNIQUE,
    especialidade_id INT          REFERENCES especialidades(especialidade_id),
    telefone         VARCHAR(20),
    email            VARCHAR(150) UNIQUE,
    ativo            BOOLEAN      NOT NULL DEFAULT TRUE
);

-- --------------------------------------------------------
-- PACIENTES
-- --------------------------------------------------------
CREATE TABLE pacientes (
    paciente_id     SERIAL PRIMARY KEY,
    nome            VARCHAR(120) NOT NULL,
    cpf             CHAR(11)     NOT NULL UNIQUE,
    data_nascimento DATE         NOT NULL,
    sexo            CHAR(1)      CHECK (sexo IN ('M','F','O')),
    telefone        VARCHAR(20),
    email           VARCHAR(150),
    convenio        VARCHAR(80),
    numero_convenio VARCHAR(40),
    criado_em       TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- --------------------------------------------------------
-- CONSULTAS
-- --------------------------------------------------------
CREATE TABLE consultas (
    consulta_id   SERIAL PRIMARY KEY,
    paciente_id   INT          NOT NULL REFERENCES pacientes(paciente_id),
    medico_id     INT          NOT NULL REFERENCES medicos(medico_id),
    data_hora     TIMESTAMPTZ  NOT NULL,
    tipo          VARCHAR(30)  NOT NULL CHECK (tipo IN ('presencial','teleconsulta')),
    status        VARCHAR(20)  NOT NULL DEFAULT 'agendada'
                  CHECK (status IN ('agendada','realizada','cancelada','falta')),
    queixa        TEXT,
    diagnostico   TEXT,
    observacoes   TEXT,
    valor         NUMERIC(8,2) NOT NULL DEFAULT 0,
    convenio_pago BOOLEAN      NOT NULL DEFAULT FALSE
);

-- --------------------------------------------------------
-- MEDICAMENTOS
-- --------------------------------------------------------
CREATE TABLE medicamentos (
    medicamento_id   SERIAL PRIMARY KEY,
    nome_comercial   VARCHAR(120) NOT NULL,
    principio_ativo  VARCHAR(120) NOT NULL,
    forma_farmaceu   VARCHAR(60)  NOT NULL,
    concentracao     VARCHAR(40)  NOT NULL,
    requer_receita   BOOLEAN      NOT NULL DEFAULT TRUE
);

-- --------------------------------------------------------
-- PRESCRIÇÕES (ligam consulta ↔ medicamentos)
-- --------------------------------------------------------
CREATE TABLE prescricoes (
    prescricao_id  SERIAL PRIMARY KEY,
    consulta_id    INT          NOT NULL REFERENCES consultas(consulta_id),
    medicamento_id INT          NOT NULL REFERENCES medicamentos(medicamento_id),
    posologia      VARCHAR(200) NOT NULL,
    duracao_dias   SMALLINT,
    observacoes    TEXT
);

-- --------------------------------------------------------
-- EXAMES SOLICITADOS
-- --------------------------------------------------------
CREATE TABLE exames_solicitados (
    exame_id      SERIAL PRIMARY KEY,
    consulta_id   INT          NOT NULL REFERENCES consultas(consulta_id),
    nome_exame    VARCHAR(120) NOT NULL,
    urgente       BOOLEAN      NOT NULL DEFAULT FALSE,
    resultado     TEXT,
    realizado_em  DATE
);

-- --------------------------------------------------------
-- ÍNDICES
-- --------------------------------------------------------
CREATE INDEX idx_consultas_paciente   ON consultas(paciente_id);
CREATE INDEX idx_consultas_medico     ON consultas(medico_id);
CREATE INDEX idx_consultas_data       ON consultas(data_hora);
CREATE INDEX idx_prescricoes_consulta ON prescricoes(consulta_id);
