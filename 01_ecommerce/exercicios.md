# 📝 Exercícios — Módulo 1: E-commerce

> **Setup**: Execute `schema.sql` e depois `seed.sql` antes de começar.
> `SET search_path TO ecommerce;`

---

## 🟢 Nível 1 — SELECT Básico

**1.1** Liste o nome, email e telefone de todos os clientes, ordenados pelo nome em ordem alfabética.

**1.2** Mostre todos os produtos que estão com estoque menor que 30 unidades.

**1.3** Exiba o nome, SKU e preço de todos os produtos da categoria "Smartphones" (categoria_id = 6), em ordem crescente de preço.

**1.4** Liste todos os pedidos com status `'entregue'`, mostrando o pedido_id, cliente_id, total e a data de criação.

**1.5** Quantos produtos estão ativos (`ativo = TRUE`) no banco?

<details><summary>💡 Gabarito 1.5</summary>

```sql
SELECT COUNT(*) AS total_ativos
FROM ecommerce.produtos
WHERE ativo = TRUE;
```
</details>

---

## 🟡 Nível 2 — JOINs

**2.1** Liste o nome do cliente, o pedido_id e o total de cada pedido. Inclua apenas pedidos com status `'entregue'`.

<details><summary>💡 Gabarito 2.1</summary>

```sql
SELECT c.nome, p.pedido_id, p.total
FROM ecommerce.pedidos p
JOIN ecommerce.clientes c ON c.cliente_id = p.cliente_id
WHERE p.status = 'entregue'
ORDER BY p.pedido_id;
```
</details>

**2.2** Mostre o nome do produto, a quantidade e o subtotal de cada item dos pedidos. Inclua também o nome do cliente que fez o pedido.

**2.3** Liste os produtos com o nome da sua categoria (use JOIN com `categorias`). Inclua somente produtos ativos.

**2.4** Exiba todas as categorias e suas categorias pai (use self-join em `categorias`). Para categorias raiz (sem pai), exiba `'Raiz'` no lugar do nome da categoria pai.

**2.5** Liste o método de pagamento, status do pagamento e valor para todos os pedidos do cliente `'Ana Paula Ferreira'`.

---

## 🟠 Nível 3 — GROUP BY e Agregações

**3.1** Quantos pedidos cada cliente fez? Mostre o nome do cliente e a contagem de pedidos, ordenado do maior para o menor.

<details><summary>💡 Gabarito 3.1</summary>

```sql
SELECT c.nome, COUNT(p.pedido_id) AS total_pedidos
FROM ecommerce.clientes c
LEFT JOIN ecommerce.pedidos p ON p.cliente_id = c.cliente_id
GROUP BY c.nome
ORDER BY total_pedidos DESC;
```
</details>

**3.2** Qual o valor total vendido (soma de `total`) por status de pedido?

**3.3** Qual é o ticket médio (média do `total`) dos pedidos com status `'entregue'`?

**3.4** Quais categorias têm mais de 2 produtos? Mostre o nome da categoria e a contagem.

**3.5** Qual o produto mais vendido em quantidade? (some as quantidades em `itens_pedido`, exclua pedidos cancelados).

---

## 🔴 Nível 4 — Subqueries e CASE

**4.1** Liste os clientes que nunca fizeram um pedido.

<details><summary>💡 Gabarito 4.1</summary>

```sql
SELECT nome, email
FROM ecommerce.clientes
WHERE cliente_id NOT IN (
    SELECT DISTINCT cliente_id FROM ecommerce.pedidos
);
```
</details>

**4.2** Crie uma coluna calculada `faixa_preco` para cada produto:
- `'Barato'` se preço < 100
- `'Médio'` se preço entre 100 e 999.99
- `'Premium'` se preço >= 1000

**4.3** Mostre os pedidos cujo total é maior que a média geral de todos os pedidos.

**4.4** Quais produtos nunca foram pedidos? (use NOT EXISTS ou NOT IN).

**4.5** Para cada cliente, mostre o valor do pedido mais recente e o valor do pedido mais antigo.

---

## 🟣 Nível 5 — Window Functions

**5.1** Classifique os clientes pelo total gasto (soma de todos os seus pedidos entregues), usando `RANK()`.

<details><summary>💡 Gabarito 5.1</summary>

```sql
SELECT
    c.nome,
    SUM(p.total) AS total_gasto,
    RANK() OVER (ORDER BY SUM(p.total) DESC) AS ranking
FROM ecommerce.clientes c
JOIN ecommerce.pedidos p ON p.cliente_id = c.cliente_id
WHERE p.status = 'entregue'
GROUP BY c.nome;
```
</details>

**5.2** Para cada pedido, mostre o total do pedido e o total acumulado de vendas até aquele pedido (usando `SUM() OVER (ORDER BY criado_em)`).

**5.3** Mostre para cada produto o preço, o preço médio da sua categoria, e a diferença entre o preço do produto e a média da categoria.

**5.4** Encontre o segundo pedido mais caro de cada cliente, usando `ROW_NUMBER()` ou `DENSE_RANK()`.

**5.5** Calcule o percentual que cada pedido representa do total geral de vendas.

---

## 🏆 Desafio Final

**D.1** Crie um relatório de faturamento mensal mostrando: mês/ano, total de pedidos realizados, valor total faturado, ticket médio e o método de pagamento mais usado naquele mês.

```
Resultado esperado (colunas):
mes_ano | total_pedidos | faturamento | ticket_medio | metodo_mais_usado
```
