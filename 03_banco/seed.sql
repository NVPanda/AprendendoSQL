-- ============================================================
-- MÓDULO 3: BANCO — SEED DATA
-- ============================================================

SET search_path TO banco;

-- --------------------------------------------------------
-- AGÊNCIAS
-- --------------------------------------------------------
INSERT INTO agencias (codigo, nome, cidade, uf, telefone) VALUES
('0001', 'Agência Centro SP',       'São Paulo',      'SP', '(11) 3000-0001'),
('0002', 'Agência Copacabana',       'Rio de Janeiro', 'RJ', '(21) 3000-0002'),
('0003', 'Agência Savassi',          'Belo Horizonte', 'MG', '(31) 3000-0003'),
('0004', 'Agência Centro Curitiba',  'Curitiba',       'PR', '(41) 3000-0004'),
('0005', 'Agência Moinhos de Vento', 'Porto Alegre',   'RS', '(51) 3000-0005');

-- --------------------------------------------------------
-- CLIENTES
-- --------------------------------------------------------
INSERT INTO clientes (nome, cpf_cnpj, tipo, data_nascimento, email, telefone, agencia_id) VALUES
('Adriana Moura',         '11100011100',   'PF', '1985-06-12', 'adriana.m@email.com',   '(11) 91100-1100', 1),
('Bruno Teixeira',        '22200022200',   'PF', '1978-03-25', 'bruno.t@email.com',     '(21) 92200-2200', 2),
('Carolina Vasconcelos',  '33300033300',   'PF', '1992-09-08', 'carolina.v@email.com',  '(31) 93300-3300', 3),
('Diego Martins',         '44400044400',   'PF', '1965-11-14', 'diego.m@email.com',     '(41) 94400-4400', 4),
('Elena Freitas',         '55500055500',   'PF', '1998-04-02', 'elena.f@email.com',     '(51) 95500-5500', 5),
('Frederico Castro',      '66600066600',   'PF', '1980-07-30', 'frederico.c@email.com', '(11) 96600-6600', 1),
('Gabriela Pinto',        '77700077700',   'PF', '1995-12-18', 'gabriela.p@email.com',  '(21) 97700-7700', 2),
('Henrique Albuquerque',  '88800088800',   'PF', '1972-08-05', 'henrique.a@email.com',  '(31) 98800-8800', 3),
('TechSolutions Ltda',    '12345678000190','PJ', NULL,         'fin@techsol.com',       '(11) 3456-7890',  1),
('Mercearia São João ME', '98765432000154','PJ', NULL,         'sjoao@merceariasp.com', '(11) 3123-4567',  1);

-- --------------------------------------------------------
-- CONTAS
-- --------------------------------------------------------
INSERT INTO contas (cliente_id, agencia_id, numero, tipo, saldo, limite, aberta_em) VALUES
(1,  1, '0001-00001-1', 'corrente',   4850.00,  2000.00, '2018-03-10'),
(2,  2, '0002-00002-2', 'corrente',  12300.50,  3000.00, '2015-07-22'),
(3,  3, '0003-00003-3', 'poupanca',   8750.20,     0.00, '2020-01-05'),
(4,  4, '0004-00004-4', 'corrente',  25600.00,  5000.00, '2010-11-15'),
(5,  5, '0005-00005-5', 'salario',    1890.40,     0.00, '2022-06-01'),
(6,  1, '0001-00006-6', 'corrente',   6200.00,  2500.00, '2019-04-20'),
(7,  2, '0002-00007-7', 'poupanca',   3400.00,     0.00, '2021-09-12'),
(8,  3, '0003-00008-8', 'corrente',   9800.00,  4000.00, '2012-02-28'),
(9,  1, '0001-00009-9', 'corrente',  45000.00, 20000.00, '2020-08-01'),
(10, 1, '0001-00010-0', 'corrente',   7500.00,  5000.00, '2019-03-15');

-- --------------------------------------------------------
-- TRANSAÇÕES
-- --------------------------------------------------------
INSERT INTO transacoes (conta_id, tipo, valor, descricao, conta_destino, realizada_em) VALUES
(1, 'deposito',              3200.00, 'Crédito salário jan/2024',   NULL, '2024-01-05 08:00:00'),
(1, 'pagamento',              450.00, 'Conta de luz - jan',          NULL, '2024-01-10 10:00:00'),
(1, 'pagamento',              189.90, 'Fatura cartão - jan',         NULL, '2024-01-15 14:00:00'),
(2, 'deposito',              8500.00, 'Crédito salário jan/2024',   NULL, '2024-01-05 08:00:00'),
(2, 'transferencia_saida',   1500.00, 'TED para poupança familiar',  7,   '2024-01-08 11:00:00'),
(7, 'transferencia_entrada', 1500.00, 'TED recebido de Bruno T.',   NULL, '2024-01-08 11:01:00'),
(3, 'deposito',               500.00, 'Depósito poupança',          NULL, '2024-01-02 09:00:00'),
(4, 'deposito',             15000.00, 'Crédito salário jan/2024',   NULL, '2024-01-05 08:00:00'),
(4, 'transferencia_saida',   2000.00, 'TED para filho',              5,   '2024-01-06 09:00:00'),
(5, 'transferencia_entrada', 2000.00, 'TED recebido pai',           NULL, '2024-01-06 09:01:00'),
(5, 'deposito',              1890.40, 'Crédito salário jan/2024',   NULL, '2024-01-05 08:00:00'),
(5, 'saque',                  500.00, 'Saque caixa eletrônico',     NULL, '2024-01-10 15:00:00'),
(9, 'deposito',             50000.00, 'Depósito empresa jan/2024',  NULL, '2024-01-02 09:00:00'),
(9, 'pagamento',             8500.00, 'Fornecedores jan/2024',       NULL, '2024-01-10 09:00:00'),
(9, 'pagamento',             3200.00, 'Aluguel sede jan/2024',       NULL, '2024-01-05 10:00:00'),
(1, 'deposito',              3200.00, 'Crédito salário fev/2024',   NULL, '2024-02-05 08:00:00'),
(1, 'saque',                  200.00, 'Saque terminal',             NULL, '2024-02-12 16:00:00'),
(2, 'deposito',              8500.00, 'Crédito salário fev/2024',   NULL, '2024-02-05 08:00:00'),
(4, 'deposito',             15000.00, 'Crédito salário fev/2024',   NULL, '2024-02-05 08:00:00'),
(6, 'deposito',              4500.00, 'Crédito salário fev/2024',   NULL, '2024-02-05 08:00:00'),
(6, 'pagamento',              320.00, 'Internet + streaming fev',   NULL, '2024-02-10 10:00:00'),
(8, 'deposito',              7000.00, 'Crédito salário fev/2024',   NULL, '2024-02-05 08:00:00'),
(8, 'pagamento',             1200.00, 'Condomínio fev/2024',        NULL, '2024-02-10 09:00:00'),
(9, 'deposito',             48000.00, 'Depósito empresa fev/2024',  NULL, '2024-02-02 09:00:00'),
(9, 'pagamento',             8500.00, 'Fornecedores fev/2024',      NULL, '2024-02-10 09:00:00'),
(1, 'deposito',              3200.00, 'Crédito salário mar/2024',   NULL, '2024-03-05 08:00:00'),
(1, 'transferencia_saida',   1000.00, 'Pagamento amigo',             6,   '2024-03-08 11:00:00'),
(6, 'transferencia_entrada', 1000.00, 'Recebido de Adriana M.',     NULL, '2024-03-08 11:01:00'),
(3, 'deposito',               500.00, 'Depósito poupança mar',      NULL, '2024-03-01 09:00:00'),
(5, 'tarifa',                  15.00, 'Tarifa manutenção mar',      NULL, '2024-03-01 06:00:00');

-- --------------------------------------------------------
-- EMPRÉSTIMOS
-- --------------------------------------------------------
INSERT INTO emprestimos (cliente_id, conta_id, valor_total, taxa_juros, num_parcelas, status, contratado_em) VALUES
(1, 1, 12000.00, 0.0199, 12, 'ativo',        '2024-01-15'),
(4, 4, 50000.00, 0.0149, 24, 'ativo',        '2023-06-01'),
(2, 2, 20000.00, 0.0179, 18, 'quitado',      '2022-03-10'),
(8, 8, 30000.00, 0.0189, 36, 'ativo',        '2023-09-20'),
(9, 9,150000.00, 0.0129, 48, 'ativo',        '2023-01-10'),
(6, 6,  8000.00, 0.0219, 10, 'inadimplente', '2023-11-01');

-- --------------------------------------------------------
-- PARCELAS
-- --------------------------------------------------------
INSERT INTO parcelas (emprestimo_id, numero, valor, vencimento, pago_em, status) VALUES
(1,  1,  1107.50, '2024-02-15', '2024-02-14', 'pago'),
(1,  2,  1107.50, '2024-03-15', '2024-03-14', 'pago'),
(1,  3,  1107.50, '2024-04-15', NULL,          'pendente'),
(1,  4,  1107.50, '2024-05-15', NULL,          'pendente'),
(1,  5,  1107.50, '2024-06-15', NULL,          'pendente'),
(1,  6,  1107.50, '2024-07-15', NULL,          'pendente'),
(1,  7,  1107.50, '2024-08-15', NULL,          'pendente'),
(1,  8,  1107.50, '2024-09-15', NULL,          'pendente'),
(1,  9,  1107.50, '2024-10-15', NULL,          'pendente'),
(1,  10, 1107.50, '2024-11-15', NULL,          'pendente'),
(1,  11, 1107.50, '2024-12-15', NULL,          'pendente'),
(1,  12, 1107.50, '2025-01-15', NULL,          'pendente'),
(6,  1,   888.00, '2023-12-01', '2023-11-30', 'pago'),
(6,  2,   888.00, '2024-01-01', '2024-01-03', 'pago'),
(6,  3,   888.00, '2024-02-01', NULL,          'atrasado'),
(6,  4,   888.00, '2024-03-01', NULL,          'atrasado'),
(6,  5,   888.00, '2024-04-01', NULL,          'atrasado'),
(6,  6,   888.00, '2024-05-01', NULL,          'pendente'),
(6,  7,   888.00, '2024-06-01', NULL,          'pendente'),
(6,  8,   888.00, '2024-07-01', NULL,          'pendente'),
(6,  9,   888.00, '2024-08-01', NULL,          'pendente'),
(6,  10,  888.00, '2024-09-01', NULL,          'pendente');
