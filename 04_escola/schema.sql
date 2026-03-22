-- ============================================================
-- MÓDULO 4: ESCOLA
-- Sistema escolar com alunos, professores, turmas e notas
-- PostgreSQL 15+
-- ============================================================

CREATE SCHEMA IF NOT EXISTS escola;

SET search_path TO escola;

-- --------------------------------------------------------
-- PROFESSORES
-- --------------------------------------------------------
CREATE TABLE professores (
    professor_id  SERIAL PRIMARY KEY,
    nome          VARCHAR(120) NOT NULL,
    cpf           CHAR(11)     NOT NULL UNIQUE,
    email         VARCHAR(150) NOT NULL UNIQUE,
    especialidade VARCHAR(100),
    admitido_em   DATE         NOT NULL DEFAULT CURRENT_DATE,
    ativo         BOOLEAN      NOT NULL DEFAULT TRUE
);

-- --------------------------------------------------------
-- DISCIPLINAS
-- --------------------------------------------------------
CREATE TABLE disciplinas (
    disciplina_id SERIAL PRIMARY KEY,
    nome          VARCHAR(100) NOT NULL,
    carga_horaria SMALLINT     NOT NULL,
    professor_id  INT          REFERENCES professores(professor_id)
);

-- --------------------------------------------------------
-- TURMAS
-- --------------------------------------------------------
CREATE TABLE turmas (
    turma_id   SERIAL PRIMARY KEY,
    nome       VARCHAR(20)  NOT NULL,
    ano_letivo SMALLINT     NOT NULL,
    serie      VARCHAR(40)  NOT NULL,
    turno      VARCHAR(15)  NOT NULL CHECK (turno IN ('manhã','tarde','noite')),
    sala       VARCHAR(10)
);

-- --------------------------------------------------------
-- ALUNOS
-- --------------------------------------------------------
CREATE TABLE alunos (
    aluno_id        SERIAL PRIMARY KEY,
    nome            VARCHAR(120) NOT NULL,
    cpf             CHAR(11)     UNIQUE,
    data_nascimento DATE         NOT NULL,
    sexo            CHAR(1)      CHECK (sexo IN ('M','F','O')),
    email           VARCHAR(150),
    responsavel     VARCHAR(120),
    telefone_resp   VARCHAR(20),
    matriculado_em  DATE         NOT NULL DEFAULT CURRENT_DATE
);

-- --------------------------------------------------------
-- MATRÍCULAS (aluno ↔ turma por ano)
-- --------------------------------------------------------
CREATE TABLE matriculas (
    matricula_id SERIAL PRIMARY KEY,
    aluno_id     INT         NOT NULL REFERENCES alunos(aluno_id),
    turma_id     INT         NOT NULL REFERENCES turmas(turma_id),
    ano_letivo   SMALLINT    NOT NULL,
    status       VARCHAR(15) NOT NULL DEFAULT 'ativa'
                 CHECK (status IN ('ativa','transferido','evadido')),
    UNIQUE (aluno_id, turma_id, ano_letivo)
);

-- --------------------------------------------------------
-- NOTAS (por aluno, disciplina e bimestre)
-- --------------------------------------------------------
CREATE TABLE notas (
    nota_id       SERIAL PRIMARY KEY,
    matricula_id  INT          NOT NULL REFERENCES matriculas(matricula_id),
    disciplina_id INT          NOT NULL REFERENCES disciplinas(disciplina_id),
    bimestre      SMALLINT     NOT NULL CHECK (bimestre BETWEEN 1 AND 4),
    nota_prova    NUMERIC(4,2) CHECK (nota_prova BETWEEN 0 AND 10),
    nota_trabalho NUMERIC(4,2) CHECK (nota_trabalho BETWEEN 0 AND 10),
    nota_final    NUMERIC(4,2) GENERATED ALWAYS AS
                      (ROUND((nota_prova * 0.6 + nota_trabalho * 0.4), 2)) STORED,
    UNIQUE (matricula_id, disciplina_id, bimestre)
);

-- --------------------------------------------------------
-- FREQUÊNCIAS (por aluno, disciplina e mês)
-- --------------------------------------------------------
CREATE TABLE frequencias (
    frequencia_id SERIAL PRIMARY KEY,
    matricula_id  INT      NOT NULL REFERENCES matriculas(matricula_id),
    disciplina_id INT      NOT NULL REFERENCES disciplinas(disciplina_id),
    mes           SMALLINT NOT NULL CHECK (mes BETWEEN 1 AND 12),
    aulas_dadas   SMALLINT NOT NULL DEFAULT 0,
    faltas        SMALLINT NOT NULL DEFAULT 0 CHECK (faltas >= 0),
    UNIQUE (matricula_id, disciplina_id, mes)
);

-- --------------------------------------------------------
-- ÍNDICES
-- --------------------------------------------------------
CREATE INDEX idx_notas_matricula  ON notas(matricula_id);
CREATE INDEX idx_notas_disciplina ON notas(disciplina_id);
CREATE INDEX idx_freq_matricula   ON frequencias(matricula_id);
CREATE INDEX idx_matriculas_aluno ON matriculas(aluno_id);
