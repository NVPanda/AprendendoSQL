# 📝 Exercícios — Módulo 5: Streaming

> **Setup**: `SET search_path TO streaming;`

---

## 🟢 Nível 1 — SELECT Básico

**1.1** Liste todos os planos disponíveis com preço, número máximo de telas e qualidade máxima.

**1.2** Quantos usuários têm assinatura ativa?

**1.3** Mostre o título, tipo e nota média de todos os conteúdos com nota acima de 8.0, em ordem decrescente.

**1.4** Quais conteúdos foram assistidos por completo (`concluido = TRUE`)? Mostre título, usuário e dispositivo.

<details><summary>💡 Gabarito 1.4</summary>

```sql
SELECT c.titulo, u.nome AS usuario, h.dispositivo, h.iniciado_em
FROM streaming.historico_reproducao h
JOIN streaming.conteudos c ON c.conteudo_id = h.conteudo_id
JOIN streaming.usuarios u ON u.usuario_id = h.usuario_id
WHERE h.concluido = TRUE
ORDER BY h.iniciado_em DESC;
```
</details>

**1.5** Quais usuários cancelaram a assinatura? Mostre nome, plano e data de cancelamento.

---

## 🟡 Nível 2 — JOINs e Análise de Dados

**2.1** Para cada usuário ativo, mostre o plano atual, preço e há quantos dias é assinante.

**2.2** Liste os gêneros de cada conteúdo. Mostre título e os gêneros como linhas separadas.

**2.3** Quais conteúdos nunca foram assistidos?

<details><summary>💡 Gabarito 2.3</summary>

```sql
SELECT c.titulo, c.tipo, c.ano_lancamento
FROM streaming.conteudos c
WHERE c.conteudo_id NOT IN (
    SELECT DISTINCT conteudo_id
    FROM streaming.historico_reproducao
);
```
</details>

**2.4** Para cada conteúdo assistido, mostre o percentual médio assistido e quantos usuários o iniciaram.

**2.5** Qual o faturamento mensal estimado por plano? (some os preços das assinaturas ativas de cada plano).

---

## 🟠 Nível 3 — Engajamento e Retenção

**3.1** Quais usuários Premium (`plano_id = 3`) assistiram mais conteúdos? Classifique por número de reproduções.

**3.2** Calcule a taxa de conclusão de cada conteúdo:
`tx_conclusao = reproduções concluídas / total de reproduções * 100`

**3.3** Quais conteúdos têm nota média de avaliação dos usuários acima de 8.5? Compare com a `nota_media` do catálogo.

**3.4** Encontre os usuários "inativos": assinatura ativa mas sem reproduções nos últimos 30 dias.

<details><summary>💡 Gabarito 3.4</summary>

```sql
WITH ultima_data AS (
    SELECT MAX(iniciado_em) AS max_dt FROM streaming.historico_reproducao
),
ultimo_acesso AS (
    SELECT usuario_id, MAX(iniciado_em) AS ultimo
    FROM streaming.historico_reproducao
    GROUP BY usuario_id
)
SELECT u.nome, ua.ultimo, a.status
FROM streaming.usuarios u
JOIN streaming.assinaturas a ON a.usuario_id = u.usuario_id
LEFT JOIN ultimo_acesso ua ON ua.usuario_id = u.usuario_id
CROSS JOIN ultima_data ld
WHERE a.status = 'ativa'
  AND (ua.ultimo IS NULL OR ua.ultimo < ld.max_dt - INTERVAL '30 days');
```
</details>

---

## 🔴 Nível 4 — Window Functions e Rankings

**4.1** Crie um ranking dos 5 conteúdos mais assistidos (por número de reproduções únicas de usuários).

**4.2** Para cada usuário, mostre o conteúdo mais recente usando `ROW_NUMBER() OVER (PARTITION BY usuario_id ORDER BY iniciado_em DESC)`.

**4.3** Calcule o percentual de receita que cada plano representa do total de receita mensal.

<details><summary>💡 Gabarito 4.3</summary>

```sql
WITH receita_plano AS (
    SELECT p.nome AS plano, p.preco_mensal,
           COUNT(a.assinatura_id) AS assinantes,
           COUNT(a.assinatura_id) * p.preco_mensal AS receita
    FROM streaming.assinaturas a
    JOIN streaming.planos p ON p.plano_id = a.plano_id
    WHERE a.status = 'ativa'
    GROUP BY p.nome, p.preco_mensal
)
SELECT plano, assinantes, receita,
       ROUND(receita * 100.0 / SUM(receita) OVER (), 2) AS perc_receita
FROM receita_plano
ORDER BY receita DESC;
```
</details>

**4.4** Agrupe os conteúdos por gênero e calcule: total de reproduções, média de percentual assistido e nota média das avaliações.

**4.5** Usando `NTILE(3)`, classifique os usuários em Tier 1 (mais engajados), Tier 2 e Tier 3 (menos engajados).

---

## 🏆 Desafio Final

**D.1** Crie um **relatório executivo mensal** para março/2024:

| Métrica | Resultado |
|---------|-----------|
| Assinantes ativos (início do mês) | ? |
| Novos assinantes no mês | ? |
| Cancelamentos no mês | ? |
| Taxa de churn | ? |
| Faturamento total estimado | ? |
| Top 3 conteúdos mais assistidos | ? |
| Gênero mais popular | ? |
| % usuários que assistiram ≥ 1 conteúdo | ? |

Construa as queries que respondem a cada linha desta tabela.
