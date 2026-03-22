-- ============================================================
-- MÓDULO 5: STREAMING — SEED DATA
-- ============================================================

SET search_path TO streaming;

-- --------------------------------------------------------
-- PLANOS
-- --------------------------------------------------------
INSERT INTO planos (nome, preco_mensal, max_telas, qualidade_max, permite_download) VALUES
('Básico',  19.90, 1, 'SD',  FALSE),
('Padrão',  34.90, 2, 'FHD', FALSE),
('Premium', 54.90, 4, '4K',  TRUE),
('Família', 44.90, 4, 'FHD', TRUE);

-- --------------------------------------------------------
-- USUÁRIOS
-- --------------------------------------------------------
INSERT INTO usuarios (nome, email, senha_hash, pais, criado_em, ultimo_login) VALUES
('Aline Batista',    'aline.b@email.com',  '$2b$10$hash0001', 'BR', '2022-04-01', '2024-03-20 21:00:00'),
('Bruno Silveira',   'bruno.s@email.com',  '$2b$10$hash0002', 'BR', '2021-08-15', '2024-03-21 20:30:00'),
('Camila Azevedo',   'camila.a@email.com', '$2b$10$hash0003', 'BR', '2023-01-10', '2024-03-15 19:00:00'),
('Diego Moraes',     'diego.m@email.com',  '$2b$10$hash0004', 'BR', '2020-11-20', '2024-03-21 23:00:00'),
('Elisa Barbosa',    'elisa.b@email.com',  '$2b$10$hash0005', 'BR', '2023-06-05', '2024-02-28 18:00:00'),
('Felipe Souza',     'felipe.s@email.com', '$2b$10$hash0006', 'BR', '2022-02-14', '2024-03-19 22:00:00'),
('Gisele Cunha',     'gisele.c@email.com', '$2b$10$hash0007', 'BR', '2021-05-30', '2024-03-21 20:00:00'),
('Hugo Ramos',       'hugo.r@email.com',   '$2b$10$hash0008', 'BR', '2023-09-01', '2024-03-18 17:00:00'),
('Iris Vieira',      'iris.v@email.com',   '$2b$10$hash0009', 'BR', '2022-12-20', '2024-01-15 20:00:00'),
('Julio Nascimento', 'julio.n@email.com',  '$2b$10$hash0010', 'BR', '2020-03-08', '2024-03-21 22:30:00');

-- --------------------------------------------------------
-- ASSINATURAS
-- --------------------------------------------------------
INSERT INTO assinaturas (usuario_id, plano_id, inicio, fim, status) VALUES
(1,  3, '2022-04-01', NULL,         'ativa'),
(2,  2, '2021-08-15', NULL,         'ativa'),
(3,  1, '2023-01-10', NULL,         'ativa'),
(4,  3, '2020-11-20', NULL,         'ativa'),
(5,  2, '2023-06-05', '2024-02-28', 'cancelada'),
(6,  4, '2022-02-14', NULL,         'ativa'),
(7,  2, '2021-05-30', NULL,         'ativa'),
(8,  1, '2023-09-01', NULL,         'ativa'),
(9,  1, '2022-12-20', '2024-01-15', 'cancelada'),
(10, 3, '2020-03-08', NULL,         'ativa');

-- --------------------------------------------------------
-- GÊNEROS
-- --------------------------------------------------------
INSERT INTO generos (nome) VALUES
('Ação'),('Drama'),('Comédia'),('Ficção Científica'),('Terror'),
('Documentário'),('Romance'),('Suspense'),('Animação'),('Crime');

-- --------------------------------------------------------
-- CONTEÚDOS
-- --------------------------------------------------------
INSERT INTO conteudos (titulo, tipo, ano_lancamento, duracao_min, classificacao_etaria, sinopse, nota_media) VALUES
('O Código da Mente',       'filme',       2023, 118, '14', 'Um hacker descobre uma conspiração global.',            8.2),
('Família Perfeita',         'serie',       2022,  45, '12', 'Uma família esconde grandes segredos.',                7.5),
('Último Horizonte',         'filme',       2021, 142, '16', 'Astronautas lutam pela sobrevivência no espaço.',     9.1),
('Planeta Azul',             'documentario',2023,  95, 'L',  'A vida nos oceanos profundos.',                       8.8),
('Comédia em Família',       'filme',       2022,  98, 'L',  'Aventura cômica com uma família atrapalhada.',         6.5),
('O Detetive',               'serie',       2021,  50, '14', 'Um detetive resolve crimes impossíveis.',             8.0),
('Conexão Quântica',         'filme',       2024, 115, '12', 'Viagem no tempo muda o destino da humanidade.',       7.8),
('Sombras do Passado',       'serie',       2023,  40, '16', 'Thriller psicológico sobre identidade e memória.',    8.5),
('Rindo à Toa',              'show',        2022,  75, '12', 'Show de comédia stand-up com os melhores do Brasil.', 7.2),
('A Última Fronteira',       'documentario',2024,  88, 'L',  'Exploração das florestas tropicais inexploradas.',    8.0),
('Amor em Veneza',           'filme',       2023, 108, '12', 'Romance entre dois artistas em Veneza.',              6.9),
('Vingança Digital',         'serie',       2022,  55, '16', 'Cybercrime e justiça no mundo conectado.',            8.3),
('O Regresso',               'filme',       2020, 156, '14', 'Um homem sobrevive à natureza selvagem isolado.',     8.7),
('Pequenos Heróis',          'animacao',    2023,  92, 'L',  'Crianças salvam uma cidade mágica.',                  7.9),
('Crimes e Mistérios',       'serie',       2024,  48, '16', 'Antologia de crimes reais dramatizados.',             8.1);

-- --------------------------------------------------------
-- CONTEÚDO ↔ GÊNERO
-- --------------------------------------------------------
INSERT INTO conteudo_generos (conteudo_id, genero_id) VALUES
(1,1),(1,8),(1,4),
(2,2),(2,7),
(3,4),(3,1),
(4,6),
(5,3),(5,9),
(6,8),(6,10),
(7,4),(7,8),
(8,2),(8,8),
(9,3),
(10,6),
(11,7),(11,2),
(12,1),(12,10),(12,8),
(13,1),(13,2),
(14,9),(14,3),
(15,10),(15,8),(15,2);

-- --------------------------------------------------------
-- HISTÓRICO DE REPRODUÇÃO
-- --------------------------------------------------------
INSERT INTO historico_reproducao (usuario_id, conteudo_id, iniciado_em, concluido, percentual, dispositivo) VALUES
(1,  1,  '2024-03-10 20:00:00', TRUE,  100, 'tv'),
(1,  3,  '2024-03-12 21:00:00', TRUE,  100, 'tv'),
(1,  7,  '2024-03-15 19:30:00', FALSE,  45, 'celular'),
(1,  13, '2024-03-20 22:00:00', TRUE,  100, 'tv'),
(2,  6,  '2024-03-14 20:00:00', FALSE,  60, 'computador'),
(2,  12, '2024-03-16 22:00:00', TRUE,  100, 'tv'),
(2,  8,  '2024-03-18 21:00:00', FALSE,  25, 'celular'),
(2,  15, '2024-03-21 20:00:00', TRUE,  100, 'tv'),
(3,  5,  '2024-03-05 18:00:00', TRUE,  100, 'celular'),
(3,  11, '2024-03-10 20:00:00', TRUE,  100, 'celular'),
(4,  3,  '2024-02-20 21:00:00', TRUE,  100, 'tv'),
(4,  1,  '2024-02-25 20:00:00', TRUE,  100, 'tv'),
(4,  13, '2024-03-01 22:00:00', TRUE,  100, 'tv'),
(4,  7,  '2024-03-10 20:00:00', FALSE,  80, 'computador'),
(4,  12, '2024-03-15 21:00:00', TRUE,  100, 'tv'),
(4,  15, '2024-03-20 22:00:00', FALSE,  35, 'tablet'),
(5,  9,  '2024-01-15 20:00:00', TRUE,  100, 'celular'),
(10, 1,  '2024-03-15 21:00:00', TRUE,  100, 'tv'),
(10, 3,  '2024-03-17 20:00:00', TRUE,  100, 'tv'),
(10, 7,  '2024-03-19 22:00:00', FALSE,  70, 'computador'),
(10, 4,  '2024-03-21 19:00:00', TRUE,  100, 'tv'),
(7,  2,  '2024-03-10 20:00:00', FALSE,  50, 'tablet'),
(7,  11, '2024-03-18 21:00:00', TRUE,  100, 'tv'),
(7,  14, '2024-03-20 18:00:00', TRUE,  100, 'celular'),
(6,  14, '2024-03-12 17:00:00', TRUE,  100, 'tv'),
(6,  5,  '2024-03-14 18:00:00', TRUE,  100, 'tv'),
(6,  9,  '2024-03-19 20:00:00', TRUE,  100, 'tv');

-- --------------------------------------------------------
-- AVALIAÇÕES
-- --------------------------------------------------------
INSERT INTO avaliacoes (usuario_id, conteudo_id, nota, comentario) VALUES
(1,  1,  9,  'Incrível! Roteiro muito bem construído.'),
(1,  3,  10, 'O melhor filme de ficção científica dos últimos anos.'),
(1,  13, 9,  'Cinematografia perfeita.'),
(2,  6,  8,  'Adorei o trabalho do protagonista.'),
(2,  12, 9,  'Série viciante, assisti tudo em um final de semana.'),
(2,  15, 8,  'Muito boa, mas poderia ter mais episódios.'),
(3,  5,  6,  'Divertida para assistir em família.'),
(3,  11, 7,  'Bom romance, previsível mas agradável.'),
(4,  3,  10, 'Obra-prima da ficção científica.'),
(4,  1,  8,  'Muito bom, mas o final poderia ser melhor.'),
(4,  13, 9,  'Deslumbrante.'),
(6,  14, 8,  'Meus filhos adoraram!'),
(7,  11, 7,  'Romântico e bonito.'),
(7,  14, 9,  'Animação perfeita para crianças.'),
(10, 4,  9,  'Documentário muito educativo e bem filmado.'),
(10, 3,  10, 'Épico! Vale cada minuto.');
