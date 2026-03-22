# 📝 Exercícios — Módulo 4: Escola

> **Setup**: `SET search_path TO escola;`

---

## 🟢 Nível 1 — SELECT Básico

**1.1** Liste todos os alunos matriculados em 2024 com o nome da turma e o turno.

**1.2** Quantos alunos existem por turma? Mostre o nome da turma, série e contagem.

**1.3** Mostre todas as notas do 1° bimestre de Matemática (disciplina_id = 1) com o nome do aluno.

**1.4** Quais alunos têm `nota_final` abaixo de 5.0 em alguma disciplina no 1° bimestre?

<details><summary>💡 Gabarito 1.4</summary>

```sql
SELECT a.nome, d.nome AS disciplina, n.nota_final, n.bimestre
FROM escola.notas n
JOIN escola.matriculas m ON m.matricula_id = n.matricula_id
JOIN escola.alunos a ON a.aluno_id = m.aluno_id
JOIN escola.disciplinas d ON d.disciplina_id = n.disciplina_id
WHERE n.bimestre = 1 AND n.nota_final < 5.0
ORDER BY n.nota_final;
```
</details>

**1.5** Liste os professores e quantas disciplinas cada um leciona.

---

## 🟡 Nível 2 — JOINs e Funções de Data

**2.1** Para cada aluno, mostre a média de `nota_final` por disciplina em todos os bimestres disponíveis.

**2.2** Calcule a idade de cada aluno com base em `CURRENT_DATE`.

**2.3** Qual a frequência percentual de cada aluno em Matemática no mês de fevereiro?
> `percentual_presenca = (aulas_dadas - faltas) * 100.0 / aulas_dadas`

<details><summary>💡 Gabarito 2.3</summary>

```sql
SELECT a.nome,
       f.aulas_dadas,
       f.faltas,
       ROUND((f.aulas_dadas - f.faltas) * 100.0 / f.aulas_dadas, 1) AS perc_presenca
FROM escola.frequencias f
JOIN escola.matriculas m ON m.matricula_id = f.matricula_id
JOIN escola.alunos a ON a.aluno_id = m.aluno_id
WHERE f.disciplina_id = 1 AND f.mes = 2
ORDER BY perc_presenca DESC;
```
</details>

**2.4** Liste os alunos transferidos (`status = 'transferido'`) com dados da turma original.

---

## 🟠 Nível 3 — Aprovação e Reprovação

**3.1** Para cada aluno e disciplina, calcule a média dos dois bimestres e classifique como:
- `'Aprovado'` se média ≥ 7.0
- `'Recuperação'` se média entre 5.0 e 6.99
- `'Em risco'` se média < 5.0

**3.2** Quantos alunos estão `'Em risco'` em Matemática? Por turma.

<details><summary>💡 Gabarito 3.2</summary>

```sql
WITH medias AS (
    SELECT m.aluno_id, t.nome AS turma,
           AVG(n.nota_final) AS media
    FROM escola.notas n
    JOIN escola.matriculas m ON m.matricula_id = n.matricula_id
    JOIN escola.turmas t ON t.turma_id = m.turma_id
    WHERE n.disciplina_id = 1
    GROUP BY m.aluno_id, t.nome
)
SELECT turma,
       COUNT(*) FILTER (WHERE media < 5.0) AS em_risco
FROM medias
GROUP BY turma;
```
</details>

**3.3** Quais alunos têm frequência abaixo de 75% em alguma disciplina?

**3.4** Construa um "boletim" por aluno para Matemática e Português com as notas dos bimestres 1 e 2 em colunas separadas usando `MAX(CASE WHEN bimestre = N THEN nota_final END)`.

---

## 🔴 Nível 4 — Window Functions e Relatórios

**4.1** Classifique os alunos pelo desempenho médio em Matemática usando `RANK()`.

**4.2** Para cada turma, calcule a média de notas em Matemática e compare com a média geral da escola (use Window Function).

**4.3** Usando `NTILE(4)`, divida os alunos em 4 quartis de desempenho em Matemática.

**4.4** Para cada aluno, mostre a nota do bimestre anterior usando `LAG()` e a variação (melhora ou piora).

---

## 🏆 Desafio Final

**D.1** Crie o **relatório final da turma 9A para Matemática** contendo:
- Nome do aluno
- Notas do 1° e 2° bimestre (colunas separadas)
- Média dos dois bimestres
- Situação (Aprovado/Recuperação/Em risco)
- Presença percentual (fevereiro + março)
- Classificação na turma (`RANK()`)
- Variação da nota entre bimestres
