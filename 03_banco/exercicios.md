# 📝 Exercícios — Módulo 3: Banco

> **Setup**: `SET search_path TO banco;`

---

## 🟢 Nível 1 — SELECT Básico

**1.1** Liste todos os clientes Pessoa Física (`tipo = 'PF'`) com seus saldos de conta corrente.

**1.2** Quais contas têm saldo negativo (usando limite)? Mostre o número da conta, tipo, saldo e limite.

**1.3** Mostre todas as transações do mês de janeiro de 2024, ordenadas por data.

**1.4** Quais empréstimos estão com status `'inadimplente'`? Mostre o nome do cliente, valor total e data de contratação.

**1.5** Quantas parcelas estão em atraso (`status = 'atrasado'`) em todo o sistema?

<details><summary>💡 Gabarito 1.5</summary>

```sql
SELECT COUNT(*) AS parcelas_atrasadas
FROM banco.parcelas
WHERE status = 'atrasado';
```
</details>

---

## 🟡 Nível 2 — JOINs

**2.1** Liste o nome do cliente, o número da conta, tipo e saldo para todas as contas ativas.

**2.2** Para cada transação, mostre: data, tipo da transação, valor, nome do cliente e cidade da agência.

**2.3** Mostre os empréstimos ativos com o nome do cliente, valor total, taxa de juros e quantidade de parcelas pagas até agora.

**2.4** Liste as parcelas vencidas (vencimento < hoje) que ainda não foram pagas (`pago_em IS NULL`), com o nome do cliente.

<details><summary>💡 Gabarito 2.4</summary>

```sql
SELECT c.nome, p.numero, p.vencimento, p.valor, e.emprestimo_id
FROM banco.parcelas p
JOIN banco.emprestimos e ON e.emprestimo_id = p.emprestimo_id
JOIN banco.clientes c ON c.cliente_id = e.cliente_id
WHERE p.vencimento < CURRENT_DATE AND p.pago_em IS NULL
ORDER BY p.vencimento;
```
</details>

**2.5** Qual o total de cada tipo de transação por mês? Use `DATE_TRUNC('month', realizada_em)`.

---

## 🟠 Nível 3 — GROUP BY e CTEs

**3.1** Qual o saldo médio das contas por tipo (`corrente`, `poupanca`, `salario`)?

**3.2** Quais clientes têm mais de um empréstimo ativo? Mostre nome e contagem.

**3.3** Para cada agência, qual o número de clientes e o saldo total de todos os seus correntistas?

**3.4** Crie uma CTE chamada `extrato_jan` com todas as transações de janeiro de 2024 da conta `'0001-00001-1'`. Em seguida, calcule as entradas, saídas e saldo do período.

<details><summary>💡 Gabarito 3.4</summary>

```sql
WITH extrato_jan AS (
    SELECT t.tipo, t.valor
    FROM banco.transacoes t
    JOIN banco.contas c ON c.conta_id = t.conta_id
    WHERE c.numero = '0001-00001-1'
      AND DATE_TRUNC('month', t.realizada_em) = '2024-01-01'
)
SELECT
    SUM(CASE WHEN tipo IN ('deposito','transferencia_entrada','estorno')
             THEN valor ELSE 0 END) AS entradas,
    SUM(CASE WHEN tipo IN ('saque','transferencia_saida','pagamento','tarifa')
             THEN valor ELSE 0 END) AS saidas,
    SUM(CASE WHEN tipo IN ('deposito','transferencia_entrada','estorno')
             THEN valor ELSE 0 END)
    - SUM(CASE WHEN tipo IN ('saque','transferencia_saida','pagamento','tarifa')
               THEN valor ELSE 0 END) AS saldo_periodo
FROM extrato_jan;
```
</details>

---

## 🔴 Nível 4 — Window Functions: Saldo Corrente

**4.1** Para a conta `'0001-00001-1'`, mostre cada transação com o **saldo acumulado progressivo** após cada operação.

> **Dica**: Débitos devem ser negativos. Use CASE WHEN para transformar os valores.

<details><summary>💡 Gabarito 4.1</summary>

```sql
SELECT
    t.realizada_em,
    t.tipo,
    t.descricao,
    t.valor,
    CASE WHEN t.tipo IN ('deposito','transferencia_entrada','estorno')
         THEN t.valor ELSE -t.valor END AS valor_ajustado,
    SUM(
        CASE WHEN t.tipo IN ('deposito','transferencia_entrada','estorno')
             THEN t.valor ELSE -t.valor END
    ) OVER (ORDER BY t.realizada_em) AS saldo_acumulado
FROM banco.transacoes t
JOIN banco.contas c ON c.conta_id = t.conta_id
WHERE c.numero = '0001-00001-1'
ORDER BY t.realizada_em;
```
</details>

**4.2** Classifique os clientes pelo saldo total de suas contas ativas usando `RANK()`.

**4.3** Para cada cliente, qual o percentual que o saldo de cada conta representa do saldo total de todas as suas contas?

**4.4** Usando `LAG()`, mostre para cada transação da conta `'0002-00002-2'` o valor da transação anterior e a diferença entre elas.

---

## 🏆 Desafio Final

**D.1** Crie um relatório de inadimplência mostrando:
- Nome do cliente
- Valor total do empréstimo
- Número de parcelas atrasadas
- Valor total em atraso
- Percentual do empréstimo em atraso
- Dias desde o primeiro atraso
