# 📝 Exercícios — Módulo 2: Hospital

> **Setup**: `SET search_path TO hospital;`

---

## 🟢 Nível 1 — SELECT Básico

**1.1** Liste o nome completo de todos os médicos com seus CRMs e especialidade (nome da especialidade).

**1.2** Quantos pacientes têm convênio cadastrado?

**1.3** Mostre todas as consultas realizadas (`status = 'realizada'`), com o nome do paciente e a data/hora.

**1.4** Quais medicamentos não requerem receita? Mostre nome comercial, princípio ativo e concentração.

**1.5** Liste os exames marcados como urgentes que ainda não têm resultado (`resultado IS NULL`).

<details><summary>💡 Gabarito 1.5</summary>

```sql
SELECT e.nome_exame, c.data_hora, p.nome AS paciente
FROM hospital.exames_solicitados e
JOIN hospital.consultas c ON c.consulta_id = e.consulta_id
JOIN hospital.pacientes p ON p.paciente_id = c.paciente_id
WHERE e.urgente = TRUE AND e.resultado IS NULL;
```
</details>

---

## 🟡 Nível 2 — JOINs e Funções de Data

**2.1** Para cada consulta realizada, mostre: nome do paciente, nome do médico, especialidade, data e diagnóstico.

**2.2** Quantos anos tem cada paciente hoje? Use `AGE()` ou cálculo com `CURRENT_DATE`.

<details><summary>💡 Gabarito 2.2</summary>

```sql
SELECT nome,
       data_nascimento,
       EXTRACT(YEAR FROM AGE(CURRENT_DATE, data_nascimento)) AS idade
FROM hospital.pacientes
ORDER BY idade DESC;
```
</details>

**2.3** Liste as consultas do mês de fevereiro de 2024, com o nome do médico e do paciente.

**2.4** Quais prescrições foram feitas para consultas de cardiologia? Mostre paciente, médico, medicamento e posologia.

**2.5** Mostre os pacientes com mais de 60 anos que têm convênio, ordenados por nome.

---

## 🟠 Nível 3 — GROUP BY e Agregações

**3.1** Quantas consultas cada médico realizou? Mostre o nome do médico, especialidade e contagem.

**3.2** Qual o valor total faturado por especialidade (considere apenas consultas `'realizada'`)?

<details><summary>💡 Gabarito 3.2</summary>

```sql
SELECT esp.nome AS especialidade, SUM(c.valor) AS faturamento
FROM hospital.consultas c
JOIN hospital.medicos m ON m.medico_id = c.medico_id
JOIN hospital.especialidades esp ON esp.especialidade_id = m.especialidade_id
WHERE c.status = 'realizada'
GROUP BY esp.nome
ORDER BY faturamento DESC;
```
</details>

**3.3** Quantos pacientes de cada convênio existem? Inclua um grupo `'Sem convênio'` para pacientes sem convênio (use `COALESCE`).

**3.4** Qual o número de consultas por mês em 2024? Use `DATE_TRUNC` ou `EXTRACT`.

**3.5** Quantos exames urgentes vs. não urgentes foram solicitados, e qual percentual de cada?

---

## 🔴 Nível 4 — CASE WHEN e Subqueries

**4.1** Classifique os pacientes por faixa etária:
- `'Criança'` (< 12 anos)
- `'Adolescente'` (12–17)
- `'Adulto'` (18–59)
- `'Idoso'` (≥ 60)

**4.2** Para cada consulta com prescrição, mostre o número de medicamentos prescritos.

**4.3** Liste os pacientes que fizeram mais de uma consulta no mesmo mês.

**4.4** Quais médicos ainda não tiveram nenhuma consulta cancelada ou falta?

<details><summary>💡 Gabarito 4.4</summary>

```sql
SELECT m.nome
FROM hospital.medicos m
WHERE m.medico_id NOT IN (
    SELECT medico_id
    FROM hospital.consultas
    WHERE status IN ('cancelada', 'falta')
);
```
</details>

**4.5** Qual é o medicamento mais prescrito em todo o sistema? Mostre nome comercial e contagem.

---

## 🟣 Nível 5 — Window Functions e CTEs

**5.1** Usando `ROW_NUMBER()`, classifique os médicos pelo número de consultas realizadas (mais ativo = posição 1).

**5.2** Para cada paciente, mostre a data da primeira e da última consulta com `MIN()` e `MAX()`.

**5.3** Desenvolva uma CTE que calcule o faturamento mensal e, em seguida, mostre apenas os meses com faturamento acima da média mensal geral.

<details><summary>💡 Gabarito 5.3</summary>

```sql
WITH fat_mensal AS (
    SELECT DATE_TRUNC('month', data_hora) AS mes,
           SUM(valor) AS faturamento
    FROM hospital.consultas
    WHERE status = 'realizada'
    GROUP BY 1
)
SELECT TO_CHAR(mes, 'MM/YYYY') AS mes_ano, faturamento
FROM fat_mensal
WHERE faturamento > (SELECT AVG(faturamento) FROM fat_mensal)
ORDER BY mes;
```
</details>

**5.4** Crie um relatório por paciente mostrando: número de consultas, total gasto, média por consulta, e a especialidade mais consultada.

---

## 🏆 Desafio Final

**D.1** Crie um relatório de "pacientes em risco": pacientes idosos (≥ 60 anos) que consultaram mais de uma vez em Cardiologia e têm prescrição ativa de anticoagulante (`Sintrom`). Mostre nome, idade, número de consultas cardio e a última data de consulta.
