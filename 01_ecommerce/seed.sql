-- ============================================================
-- MÓDULO 1: E-COMMERCE — SEED DATA
-- ============================================================

SET search_path TO ecommerce;

-- --------------------------------------------------------
-- CLIENTES
-- --------------------------------------------------------
INSERT INTO clientes (nome, email, cpf, telefone, data_nascimento) VALUES
('Ana Paula Ferreira',      'ana.ferreira@email.com',   '11122233344', '(11) 91111-2222', '1990-03-15'),
('Carlos Eduardo Souza',    'carlos.souza@email.com',   '22233344455', '(21) 92222-3333', '1985-07-22'),
('Fernanda Lima',           'fernanda.lima@email.com',  '33344455566', '(31) 93333-4444', '1995-11-08'),
('Roberto Alves',           'roberto.alves@email.com',  '44455566677', '(41) 94444-5555', '1978-01-30'),
('Juliana Costa',           'juliana.costa@email.com',  '55566677788', '(51) 95555-6666', '2000-06-14'),
('Marcelo Gomes',           'marcelo.gomes@email.com',  '66677788899', '(11) 96666-7777', '1992-09-03'),
('Patricia Ramos',          'patricia.ramos@email.com', '77788899900', '(21) 97777-8888', '1987-12-19'),
('Thiago Nascimento',       'thiago.nasc@email.com',    '88899900011', '(31) 98888-9999', '1993-04-25'),
('Beatriz Santos',          'beatriz.s@email.com',      '99900011122', '(41) 99999-0000', '2001-08-10'),
('Lucas Oliveira',          'lucas.oli@email.com',      '10011022233', '(51) 90000-1111', '1989-02-28');

-- --------------------------------------------------------
-- ENDEREÇOS
-- --------------------------------------------------------
INSERT INTO enderecos (cliente_id, tipo, logradouro, numero, bairro, cidade, uf, cep, principal) VALUES
(1,  'residencial', 'Rua das Flores',        '123',  'Jardim Paulista',  'São Paulo',      'SP', '01310100', TRUE),
(2,  'residencial', 'Av. Atlântica',         '456',  'Copacabana',       'Rio de Janeiro', 'RJ', '22010000', TRUE),
(3,  'residencial', 'Rua da Bahia',          '789',  'Centro',           'Belo Horizonte', 'MG', '30160010', TRUE),
(4,  'residencial', 'Rua XV de Novembro',    '321',  'Centro',           'Curitiba',       'PR', '80020310', TRUE),
(5,  'residencial', 'Av. Borges de Medeiros','654',  'Moinhos de Vento', 'Porto Alegre',   'RS', '90110150', TRUE),
(6,  'comercial',   'Av. Paulista',          '1000', 'Bela Vista',       'São Paulo',      'SP', '01310100', TRUE),
(7,  'residencial', 'Rua da Consolação',     '250',  'Consolação',       'São Paulo',      'SP', '01302001', TRUE),
(8,  'entrega',     'Av. Brasil',            '800',  'Funcionários',     'Belo Horizonte', 'MG', '30140000', TRUE),
(9,  'residencial', 'Rua Padre Chagas',      '500',  'Moinhos de Vento', 'Porto Alegre',   'RS', '90570080', TRUE),
(10, 'residencial', 'Rua das Acácias',       '77',   'Lourdes',          'Belo Horizonte', 'MG', '30180030', TRUE);

-- --------------------------------------------------------
-- CATEGORIAS
-- --------------------------------------------------------
INSERT INTO categorias (nome, categoria_pai) VALUES
('Eletrônicos',        NULL),   -- 1
('Roupas',             NULL),   -- 2
('Casa e Jardim',      NULL),   -- 3
('Livros',             NULL),   -- 4
('Esportes',           NULL),   -- 5
('Smartphones',        1),      -- 6
('Notebooks',          1),      -- 7
('Fones de Ouvido',    1),      -- 8
('Camisetas',          2),      -- 9
('Calçados',           2),      -- 10
('Móveis',             3),      -- 11
('Jardim',             3),      -- 12
('Ficção Científica',  4),      -- 13
('Programação',        4),      -- 14
('Academia',           5);      -- 15

-- --------------------------------------------------------
-- PRODUTOS
-- --------------------------------------------------------
INSERT INTO produtos (categoria_id, nome, descricao, sku, preco, estoque) VALUES
(6,  'iPhone 15 128GB Azul',            'Smartphone Apple iPhone 15 128GB',  'APPL-IP15-128-AZ', 4999.90, 50),
(6,  'Samsung Galaxy S24 256GB',        'Smartphone Samsung Galaxy S24',     'SAMS-S24-256',     3799.90, 35),
(6,  'Motorola Moto G84 5G',            'Smartphone Motorola Moto G84 5G',   'MOTO-G84-5G',      1299.90, 80),
(7,  'MacBook Air M2 13"',              'Notebook Apple MacBook Air M2',     'APPL-MBA-M2-13',   9499.90, 15),
(7,  'Dell Inspiron 15 Core i5',        'Notebook Dell Inspiron 15 i5',      'DELL-INS15-I5',    3299.90, 25),
(8,  'AirPods Pro 2ª Geração',          'Fone Apple AirPods Pro 2ª Gen',     'APPL-APP-2G',      1799.90, 60),
(8,  'Sony WH-1000XM5',                 'Headphone Sony com cancelamento',   'SONY-WH1000XM5',   2199.90, 20),
(9,  'Camiseta Básica Algodão P',       'Camiseta 100% algodão tamanho P',   'CST-BAS-ALG-P',      79.90, 200),
(9,  'Camiseta Básica Algodão M',       'Camiseta 100% algodão tamanho M',   'CST-BAS-ALG-M',      79.90, 200),
(10, 'Tênis Nike Air Max 42',           'Tênis esportivo Nike Air Max 42',   'NIKE-AIRMAX-42',    799.90, 30),
(10, 'Tênis Adidas Ultraboost 40',      'Tênis corrida Adidas Ultraboost',   'ADID-UB-40',        699.90, 40),
(11, 'Sofá 3 Lugares Bege',             'Sofá cor bege tecido suede',        'SOFA-3LUG-BEG',    2499.90,  8),
(12, 'Kit Ferramentas Jardim 10 peças', 'Kit completo para jardim',          'JARD-KIT-10PC',     189.90, 45),
(13, 'Fundação (Isaac Asimov)',         'Livro Fundação de Isaac Asimov',    'LIV-FUN-ASIM',       59.90, 100),
(14, 'PostgreSQL: Up and Running',      'Livro sobre PostgreSQL',            'LIV-PGSQL-RUN',      89.90,  70),
(15, 'Halteres 5kg Par',                'Par de halteres emborrachados 5kg', 'HALT-5KG-PAR',       99.90, 120),
(15, 'Tapete de Yoga 6mm',              'Tapete yoga antiderrapante 6mm',    'YOGA-TAP-6MM',       79.90, 150);

-- --------------------------------------------------------
-- PEDIDOS
-- --------------------------------------------------------
INSERT INTO pedidos (cliente_id, endereco_id, status, total, frete, criado_em) VALUES
(1,  1,  'entregue',            5879.70,  0.00, '2024-01-10 09:15:00'),
(2,  2,  'entregue',            3879.90, 30.00, '2024-01-15 14:30:00'),
(3,  3,  'entregue',             169.80, 15.90, '2024-01-20 10:00:00'),
(4,  4,  'cancelado',           3299.90, 25.00, '2024-02-01 11:00:00'),
(5,  5,  'entregue',            9799.90,  0.00, '2024-02-05 16:00:00'),
(6,  6,  'enviado',             2299.80, 19.90, '2024-02-10 08:45:00'),
(7,  7,  'pago',                1299.90, 10.00, '2024-02-14 13:20:00'),
(8,  8,  'entregue',             899.70, 20.00, '2024-02-18 09:30:00'),
(9,  9,  'aguardando_pagamento', 179.80,  9.90, '2024-02-20 17:00:00'),
(10, 10, 'em_separacao',        4999.90,  0.00, '2024-02-22 10:10:00'),
(1,  1,  'entregue',            1799.90,  0.00, '2024-03-01 11:30:00'),
(3,  3,  'entregue',             179.80, 12.90, '2024-03-05 14:00:00'),
(2,  2,  'entregue',            2199.90,  0.00, '2024-03-10 09:00:00'),
(5,  5,  'entregue',             149.80,  8.90, '2024-03-12 16:30:00'),
(6,  6,  'entregue',             699.90, 20.00, '2024-03-18 12:00:00');

-- --------------------------------------------------------
-- ITENS DO PEDIDO
-- --------------------------------------------------------
INSERT INTO itens_pedido (pedido_id, produto_id, quantidade, preco_unit, desconto) VALUES
(1,  1,  1, 4999.90,  0.00),
(1,  6,  1, 1799.90, 920.10),
(2,  2,  1, 3799.90,  0.00),
(3,  8,  1,   79.90,  0.00),
(3,  9,  1,   79.90,  0.00),
(4,  5,  1, 3299.90,  0.00),
(5,  4,  1, 9499.90, 300.00),
(6,  7,  1, 2199.90,  0.00),
(6,  9,  1,   79.90,  0.00),
(7,  3,  1, 1299.90,  0.00),
(8,  10, 1,  799.90,  0.00),
(8,  17, 1,   79.90,  0.00),
(9,  17, 1,   79.90,  0.00),
(9,  16, 1,   99.90,  0.00),
(10, 1,  1, 4999.90,  0.00),
(11, 6,  1, 1799.90,  0.00),
(12, 14, 1,   89.90,  0.00),
(12, 15, 1,   59.90,  0.00),
(13, 7,  1, 2199.90,  0.00),
(14, 16, 1,   99.90,  0.00),
(14, 17, 1,   79.90,  0.00),
(15, 11, 1,  699.90,  0.00);

-- --------------------------------------------------------
-- PAGAMENTOS
-- --------------------------------------------------------
INSERT INTO pagamentos (pedido_id, metodo, status, valor, parcelas, pago_em) VALUES
(1,  'cartao_credito', 'aprovado',  5879.70, 6,  '2024-01-10 09:20:00'),
(2,  'pix',            'aprovado',  3909.90, 1,  '2024-01-15 14:35:00'),
(3,  'cartao_debito',  'aprovado',   185.70, 1,  '2024-01-20 10:05:00'),
(4,  'boleto',         'estornado', 3324.90, 1,  '2024-02-01 12:00:00'),
(5,  'cartao_credito', 'aprovado',  9799.90, 12, '2024-02-05 16:10:00'),
(6,  'cartao_credito', 'aprovado',  2319.70, 3,  '2024-02-10 08:50:00'),
(7,  'pix',            'aprovado',  1309.90, 1,  '2024-02-14 13:25:00'),
(8,  'cartao_debito',  'aprovado',   919.70, 1,  '2024-02-18 09:35:00'),
(9,  'pix',            'pendente',   189.70, 1,  NULL),
(10, 'cartao_credito', 'aprovado',  4999.90, 10, '2024-02-22 10:15:00'),
(11, 'pix',            'aprovado',  1799.90, 1,  '2024-03-01 11:35:00'),
(12, 'cartao_debito',  'aprovado',   192.70, 1,  '2024-03-05 14:05:00'),
(13, 'cartao_credito', 'aprovado',  2199.90, 2,  '2024-03-10 09:05:00'),
(14, 'pix',            'aprovado',   158.70, 1,  '2024-03-12 16:35:00'),
(15, 'cartao_debito',  'aprovado',   719.90, 1,  '2024-03-18 12:05:00');
