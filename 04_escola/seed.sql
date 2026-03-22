-- ============================================================
-- MÓDULO 4: ESCOLA — SEED DATA
-- ============================================================

SET search_path TO escola;

-- --------------------------------------------------------
-- PROFESSORES
-- --------------------------------------------------------
INSERT INTO professores (nome, cpf, email, especialidade, admitido_em) VALUES
('Prof. Marcos Tavares',   '10101010101', 'marcos.t@escola.edu.br',  'Matemática',        '2015-02-01'),
('Profa. Silvia Barbosa',  '20202020202', 'silvia.b@escola.edu.br',  'Português',         '2012-03-01'),
('Prof. Jorge Peixoto',    '30303030303', 'jorge.p@escola.edu.br',   'Ciências/Biologia', '2018-07-01'),
('Profa. Leticia Dantas',  '40404040404', 'leticia.d@escola.edu.br', 'História',          '2016-01-01'),
('Prof. Ricardo Esteves',  '50505050505', 'ricardo.e@escola.edu.br', 'Geografia',         '2020-02-01'),
('Profa. Amanda Cardoso',  '60606060606', 'amanda.c@escola.edu.br',  'Inglês',            '2019-07-01'),
('Prof. Vitor Magalhães',  '70707070707', 'vitor.m@escola.edu.br',   'Física',            '2017-07-01'),
('Profa. Natalia Correia', '80808080808', 'natalia.c@escola.edu.br', 'Química',           '2021-02-01');

-- --------------------------------------------------------
-- DISCIPLINAS
-- --------------------------------------------------------
INSERT INTO disciplinas (nome, carga_horaria, professor_id) VALUES
('Matemática', 120, 1),
('Português',  120, 2),
('Ciências',    80, 3),
('Biologia',    80, 3),
('História',    80, 4),
('Geografia',   80, 5),
('Inglês',      80, 6),
('Física',      80, 7),
('Química',     80, 8);

-- --------------------------------------------------------
-- TURMAS
-- --------------------------------------------------------
INSERT INTO turmas (nome, ano_letivo, serie, turno, sala) VALUES
('9A',  2024, '9º Ano EF',   'manhã', 'Sala 10'),
('9B',  2024, '9º Ano EF',   'tarde', 'Sala 11'),
('1MA', 2024, '1ª Série EM', 'manhã', 'Sala 20'),
('1MB', 2024, '1ª Série EM', 'tarde', 'Sala 21'),
('2MA', 2024, '2ª Série EM', 'manhã', 'Sala 22'),
('3MA', 2024, '3ª Série EM', 'manhã', 'Sala 23');

-- --------------------------------------------------------
-- ALUNOS
-- --------------------------------------------------------
INSERT INTO alunos (nome, data_nascimento, sexo, email, responsavel, telefone_resp) VALUES
('Alice Medeiros',    '2009-04-05', 'F', 'alice.m@email.com',   'Ana Medeiros',    '(11) 91001-0001'),
('Bruno Carvalho',    '2009-08-22', 'M', 'bruno.c@email.com',   'Maria Carvalho',  '(11) 91002-0002'),
('Carla Nunes',       '2009-02-14', 'F', 'carla.n@email.com',   'João Nunes',      '(11) 91003-0003'),
('Daniel Farias',     '2008-11-30', 'M', 'daniel.f@email.com',  'Rosa Farias',     '(21) 91004-0004'),
('Eduarda Melo',      '2009-06-17', 'F', 'eduarda.m@email.com', 'Paulo Melo',      '(21) 91005-0005'),
('Fábio Rezende',     '2008-03-09', 'M', 'fabio.r@email.com',   'Lúcia Rezende',   '(31) 91006-0006'),
('Gabriela Torres',   '2007-12-01', 'F', 'gabriela.t@email.com','Marcos Torres',   '(31) 91007-0007'),
('Henrique Lima',     '2007-07-25', 'M', 'henrique.l@email.com','Sonia Lima',      '(41) 91008-0008'),
('Isabela Soares',    '2007-09-11', 'F', 'isabela.s@email.com', 'Carlos Soares',   '(41) 91009-0009'),
('João Victor Costa', '2007-01-28', 'M', 'joao.vc@email.com',   'Fatima Costa',    '(51) 91010-0010'),
('Katryn Alves',      '2006-05-16', 'F', 'katryn.a@email.com',  'Pedro Alves',     '(51) 91011-0011'),
('Leonardo Brandão',  '2006-10-03', 'M', 'leo.b@email.com',     'Sandra Brandão',  '(11) 91012-0012'),
('Manuela Rocha',     '2005-08-20', 'F', 'manuela.r@email.com', 'Gilberto Rocha',  '(21) 91013-0013'),
('Nicolas Araújo',    '2005-03-07', 'M', 'nicolas.a@email.com', 'Teresa Araújo',   '(31) 91014-0014'),
('Olivia Duarte',     '2005-11-25', 'F', 'olivia.d@email.com',  'Fernando Duarte', '(41) 91015-0015');

-- --------------------------------------------------------
-- MATRÍCULAS
-- --------------------------------------------------------
INSERT INTO matriculas (aluno_id, turma_id, ano_letivo, status) VALUES
(1,  1, 2024, 'ativa'),
(2,  1, 2024, 'ativa'),
(3,  2, 2024, 'ativa'),
(4,  2, 2024, 'ativa'),
(5,  1, 2024, 'ativa'),
(6,  3, 2024, 'ativa'),
(7,  3, 2024, 'ativa'),
(8,  4, 2024, 'ativa'),
(9,  4, 2024, 'ativa'),
(10, 5, 2024, 'ativa'),
(11, 5, 2024, 'ativa'),
(12, 5, 2024, 'transferido'),
(13, 6, 2024, 'ativa'),
(14, 6, 2024, 'ativa'),
(15, 6, 2024, 'ativa');

-- --------------------------------------------------------
-- NOTAS (1° e 2° bimestre)
-- --------------------------------------------------------
INSERT INTO notas (matricula_id, disciplina_id, bimestre, nota_prova, nota_trabalho) VALUES
-- Turma 9A - Matemática
(1, 1, 1, 7.5, 8.0), (1, 1, 2, 8.0, 9.0),
(2, 1, 1, 5.0, 6.0), (2, 1, 2, 4.0, 5.5),
(5, 1, 1, 9.0, 8.5), (5, 1, 2, 9.5, 9.0),
-- Turma 9A - Português
(1, 2, 1, 8.5, 7.5), (1, 2, 2, 9.0, 8.0),
(2, 2, 1, 6.0, 7.0), (2, 2, 2, 5.5, 6.5),
(5, 2, 1, 7.0, 8.0), (5, 2, 2, 7.5, 8.5),
-- Turma 9B
(3, 1, 1, 8.0, 7.0), (3, 1, 2, 8.5, 7.5),
(4, 1, 1, 3.5, 5.0), (4, 1, 2, 4.0, 4.5),
(3, 2, 1, 9.0, 9.5), (3, 2, 2, 8.5, 9.0),
(4, 2, 1, 5.0, 6.0), (4, 2, 2, 4.5, 5.5),
-- Turma 1MA
(6, 1, 1, 6.5, 7.0), (6, 1, 2, 7.0, 7.5),
(7, 1, 1, 8.5, 9.0), (7, 1, 2, 9.0, 8.5),
(6, 8, 1, 5.5, 6.0), (6, 8, 2, 6.0, 6.5),
(7, 8, 1, 7.0, 7.5), (7, 8, 2, 7.5, 8.0),
-- Turma 2MA
(10, 1, 1, 7.0, 8.0), (10, 1, 2, 7.5, 8.5),
(11, 1, 1, 4.0, 5.0), (11, 1, 2, 3.5, 4.5),
-- Turma 3MA
(13, 1, 1, 8.0, 9.0), (13, 1, 2, 8.5, 9.5),
(14, 1, 1, 6.0, 7.0), (14, 1, 2, 6.5, 7.0),
(15, 1, 1, 9.5, 9.0), (15, 1, 2, 9.0, 9.5),
(13, 2, 1, 7.5, 8.0), (13, 2, 2, 8.0, 8.5),
(14, 2, 1, 5.5, 6.5), (14, 2, 2, 5.0, 6.0),
(15, 2, 1, 8.5, 9.0), (15, 2, 2, 9.0, 9.5);

-- --------------------------------------------------------
-- FREQUÊNCIAS
-- --------------------------------------------------------
INSERT INTO frequencias (matricula_id, disciplina_id, mes, aulas_dadas, faltas) VALUES
(1, 1, 2, 16, 2), (1, 1, 3, 16, 0),
(2, 1, 2, 16, 4), (2, 1, 3, 16, 6),
(5, 1, 2, 16, 0), (5, 1, 3, 16, 1),
(3, 1, 2, 16, 1), (3, 1, 3, 16, 0),
(4, 1, 2, 16, 8), (4, 1, 3, 16, 10),
(13,1, 2, 16, 0), (13,1, 3, 16, 1),
(14,1, 2, 16, 2), (14,1, 3, 16, 3),
(15,1, 2, 16, 0), (15,1, 3, 16, 0);
