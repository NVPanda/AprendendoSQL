-- ============================================================
-- MÓDULO 2: HOSPITAL — SEED DATA
-- ============================================================

SET search_path TO hospital;

-- --------------------------------------------------------
-- ESPECIALIDADES
-- --------------------------------------------------------
INSERT INTO especialidades (nome, descricao) VALUES
('Clínica Geral',    'Atendimento primário e diagnósticos gerais'),
('Cardiologia',      'Doenças do coração e sistema circulatório'),
('Ortopedia',        'Doenças e lesões do sistema músculo-esquelético'),
('Neurologia',       'Doenças do sistema nervoso'),
('Pediatria',        'Atendimento a crianças e adolescentes'),
('Dermatologia',     'Doenças da pele, cabelo e unhas'),
('Psiquiatria',      'Transtornos mentais e comportamentais'),
('Endocrinologia',   'Doenças hormonais e metabólicas'),
('Ginecologia',      'Saúde feminina e reprodutiva'),
('Oftalmologia',     'Doenças dos olhos e visão');

-- --------------------------------------------------------
-- MÉDICOS
-- --------------------------------------------------------
INSERT INTO medicos (nome, crm, especialidade_id, telefone, email) VALUES
('Dr. Ricardo Mendes',    'CRM-SP-123456', 1, '(11) 3333-0001', 'r.mendes@hospital.com'),
('Dra. Camila Borges',    'CRM-RJ-234567', 2, '(21) 3333-0002', 'c.borges@hospital.com'),
('Dr. Felipe Andrade',    'CRM-MG-345678', 3, '(31) 3333-0003', 'f.andrade@hospital.com'),
('Dra. Renata Vieira',    'CRM-SP-456789', 4, '(11) 3333-0004', 'r.vieira@hospital.com'),
('Dr. André Cavalcante',  'CRM-SP-567890', 5, '(11) 3333-0005', 'a.cavalcante@hospital.com'),
('Dra. Priscila Nunes',   'CRM-PR-678901', 6, '(41) 3333-0006', 'p.nunes@hospital.com'),
('Dr. Eduardo Fonseca',   'CRM-SP-789012', 7, '(11) 3333-0007', 'e.fonseca@hospital.com'),
('Dra. Isabela Monteiro', 'CRM-RS-890123', 8, '(51) 3333-0008', 'i.monteiro@hospital.com'),
('Dra. Cristiane Prado',  'CRM-SP-901234', 9, '(11) 3333-0009', 'c.prado@hospital.com'),
('Dr. Gustavo Meirelles', 'CRM-MG-012345', 10,'(31) 3333-0010', 'g.meirelles@hospital.com');

-- --------------------------------------------------------
-- PACIENTES
-- --------------------------------------------------------
INSERT INTO pacientes (nome, cpf, data_nascimento, sexo, telefone, email, convenio, numero_convenio) VALUES
('Maria Silva',      '12345678901', '1965-04-12', 'F', '(11) 91234-5678', 'maria.s@email.com',    'Unimed',     'UNI-001234'),
('João Pereira',     '23456789012', '1978-08-25', 'M', '(21) 92345-6789', 'joao.p@email.com',     'Bradesco',   'BRD-002345'),
('Lúcia Ferreira',   '34567890123', '1990-02-14', 'F', '(31) 93456-7890', 'lucia.f@email.com',    'SulAmérica', 'SUL-003456'),
('Antônio Rocha',    '45678901234', '1955-11-30', 'M', '(41) 94567-8901', 'antonio.r@email.com',  'Prevent',    'PRV-004567'),
('Clara Moreira',    '56789012345', '2005-07-19', 'F', '(51) 95678-9012', 'clara.m@email.com',    'Unimed',     'UNI-005678'),
('Paulo Carvalho',   '67890123456', '1982-03-08', 'M', '(11) 96789-0123', 'paulo.c@email.com',    NULL,         NULL),
('Sandra Lima',      '78901234567', '1970-09-22', 'F', '(21) 97890-1234', 'sandra.l@email.com',   'Amil',       'AML-007890'),
('Fernando Dias',    '89012345678', '1993-12-05', 'M', '(31) 98901-2345', 'fernando.d@email.com', 'Bradesco',   'BRD-008901'),
('Beatriz Lopes',    '90123456789', '2010-05-28', 'F', '(41) 99012-3456', 'beatriz.l@email.com',  'Unimed',     'UNI-009012'),
('Rafael Cunha',     '01234567890', '1988-01-17', 'M', '(51) 90123-4567', 'rafael.c@email.com',   'SulAmérica', 'SUL-010123');

-- --------------------------------------------------------
-- MEDICAMENTOS
-- --------------------------------------------------------
INSERT INTO medicamentos (nome_comercial, principio_ativo, forma_farmaceu, concentracao, requer_receita) VALUES
('Losartana 50mg',    'Losartana potássica', 'comprimido', '50mg',   TRUE),
('Atenolol 25mg',     'Atenolol',            'comprimido', '25mg',   TRUE),
('Amoxicilina 500mg', 'Amoxicilina',         'cápsula',    '500mg',  TRUE),
('Dipirona 500mg',    'Dipirona sódica',     'comprimido', '500mg',  FALSE),
('Omeprazol 20mg',    'Omeprazol',           'cápsula',    '20mg',   FALSE),
('Metformina 500mg',  'Metformina',          'comprimido', '500mg',  TRUE),
('Rivotril 0,5mg',    'Clonazepam',          'comprimido', '0,5mg',  TRUE),
('Sintrom 4mg',       'Acenocumarol',        'comprimido', '4mg',    TRUE),
('Prednisolona 20mg', 'Prednisolona',        'comprimido', '20mg',   TRUE),
('Sertralina 50mg',   'Sertralina',          'comprimido', '50mg',   TRUE);

-- --------------------------------------------------------
-- CONSULTAS
-- --------------------------------------------------------
INSERT INTO consultas (paciente_id, medico_id, data_hora, tipo, status, queixa, diagnostico, valor, convenio_pago) VALUES
(1,  1, '2024-01-08 09:00:00', 'presencial',  'realizada', 'Dor de cabeça frequente, tontura',          'Hipertensão arterial estágio 1',             200.00, TRUE),
(2,  2, '2024-01-10 10:30:00', 'presencial',  'realizada', 'Dor no peito ao subir escadas',             'Angina estável',                             350.00, TRUE),
(3,  3, '2024-01-12 14:00:00', 'presencial',  'realizada', 'Dor no joelho após queda',                  'Entorse de joelho grau II',                  280.00, TRUE),
(4,  1, '2024-01-15 08:30:00', 'presencial',  'realizada', 'Febre, tosse e dor de garganta',            'Amigdalite bacteriana',                      200.00, TRUE),
(5,  5, '2024-01-18 11:00:00', 'presencial',  'realizada', 'Criança com febre e vômito',                'Gastroenterite viral',                       180.00, TRUE),
(6,  7, '2024-01-20 15:00:00', 'presencial',  'realizada', 'Insônia e ansiedade constante',             'Transtorno de ansiedade generalizada',       300.00, FALSE),
(7,  8, '2024-01-22 09:00:00', 'teleconsulta','realizada', 'Cansaço excessivo e ganho de peso',         'Hipotireoidismo',                            250.00, TRUE),
(8,  3, '2024-01-25 13:00:00', 'presencial',  'realizada', 'Dor nas costas há 3 semanas',               'Lombalgia mecânica',                         280.00, TRUE),
(9,  5, '2024-01-28 10:00:00', 'presencial',  'realizada', 'Criança com manchas na pele',               'Varicela (catapora)',                        180.00, TRUE),
(10, 4, '2024-02-01 11:30:00', 'presencial',  'realizada', 'Formigamento nas mãos e pés',               'Neuropatia periférica',                      320.00, TRUE),
(1,  2, '2024-02-05 09:30:00', 'presencial',  'realizada', 'Retorno — dor no peito ao caminhar',        'Hipertensão com comprometimento cardíaco',   350.00, TRUE),
(2,  2, '2024-02-10 14:00:00', 'presencial',  'realizada', 'Retorno cardiológico, ECG e PA',            'Angina estável em acompanhamento',           350.00, TRUE),
(3,  6, '2024-02-12 15:30:00', 'presencial',  'realizada', 'Mancha suspeita na pele',                   'Dermatite de contato',                       220.00, TRUE),
(4,  1, '2024-02-15 10:00:00', 'presencial',  'cancelada', NULL,                                         NULL,                                         200.00, FALSE),
(6,  7, '2024-02-18 16:00:00', 'teleconsulta','realizada', 'Retorno psiquiátrico — melhora do quadro',  'Ansiedade em remissão parcial',              300.00, FALSE),
(7,  8, '2024-02-20 09:00:00', 'presencial',  'realizada', 'Retorno — resultados de TSH e T4',          'Hipotireoidismo controlado com medicação',   250.00, TRUE),
(8,  1, '2024-02-22 11:00:00', 'teleconsulta','realizada', 'Gripe e febre há 2 dias',                   'Influenza',                                  200.00, TRUE),
(10, 4, '2024-03-01 10:00:00', 'presencial',  'realizada', 'Retorno neurológico',                        'Neuropatia em acompanhamento',               320.00, TRUE),
(5,  9, '2024-03-05 14:00:00', 'presencial',  'agendada',  'Consulta ginecológica',                     NULL,                                         250.00, TRUE),
(2,  10,'2024-03-08 15:00:00', 'presencial',  'realizada', 'Visão embaçada no olho esquerdo',           'Miopia leve OE',                             280.00, TRUE);

-- --------------------------------------------------------
-- PRESCRIÇÕES
-- --------------------------------------------------------
INSERT INTO prescricoes (consulta_id, medicamento_id, posologia, duracao_dias) VALUES
(1,  1, '1 comprimido pela manhã em jejum',                        30),
(2,  2, '1 comprimido de manhã e 1 à noite',                       60),
(4,  3, '1 cápsula a cada 8 horas',                                 7),
(4,  4, '1 comprimido a cada 6 horas, se dor ou febre',             5),
(5,  4, '1/2 comprimido a cada 6 horas, se febre',                  3),
(6,  7, '1/2 comprimido antes de dormir',                          30),
(7,  5, '1 cápsula pela manhã em jejum',                           30),
(8,  4, '1 comprimido a cada 8 horas por 5 dias',                   5),
(8,  9, '1 comprimido de manhã por 5 dias, reduzindo progressivo',  5),
(10, 4, '1 comprimido a cada 6h, se dor',                           7),
(11, 1, '1 comprimido pela manhã',                                 60),
(11, 8, 'Conforme orientação do cardiologista',                    60),
(12, 2, '1 comprimido de manhã',                                   90),
(15, 7, '1 comprimido à noite',                                    60),
(16, 5, '1 cápsula pela manhã',                                    90),
(17, 4, '1 comprimido a cada 6h por 3 dias',                        3),
(20,10, '1 comprimido após o jantar',                              30);

-- --------------------------------------------------------
-- EXAMES SOLICITADOS
-- --------------------------------------------------------
INSERT INTO exames_solicitados (consulta_id, nome_exame, urgente, resultado, realizado_em) VALUES
(1,  'Hemograma completo',       FALSE, 'Normal',                      '2024-01-10'),
(1,  'Glicemia em jejum',        FALSE, '95 mg/dL (normal)',           '2024-01-10'),
(2,  'Eletrocardiograma (ECG)',   TRUE,  'Alterações isquêmicas leves', '2024-01-11'),
(2,  'Ecocardiograma',           FALSE, 'FE 55% - normal',             '2024-01-20'),
(7,  'TSH',                      FALSE, '8,2 mUI/L (elevado)',         '2024-01-24'),
(7,  'T4 livre',                 FALSE, '0,6 ng/dL (baixo)',           '2024-01-24'),
(10, 'Eletroneuromiografia',      TRUE,  'Neuropatia sensitiva leve',   '2024-02-05'),
(11, 'Holter 24h',               FALSE, NULL,                           NULL),
(12, 'Eletrocardiograma (ECG)',   FALSE, 'Normal',                      '2024-02-14'),
(18, 'Ressonância lombossacra',  FALSE, NULL,                           NULL),
(20, 'Mapeamento de retina',     FALSE, 'Normal',                      '2024-03-10');
