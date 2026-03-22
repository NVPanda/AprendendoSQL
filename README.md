# 🧠 Circuito de Aprendizagem SQL — PostgreSQL

Bem-vindo ao **Circuito de Aprendizagem SQL**! Este projeto contém **5 módulos temáticos** baseados em sistemas reais do dia a dia, cada um com um banco de dados PostgreSQL completo para você praticar do zero ao avançado.

---

## 📋 Pré-requisitos

| Ferramenta | Link |
|------------|------|
| PostgreSQL 15+ | https://www.postgresql.org/download/ |
| pgAdmin 4 (opcional, interface gráfica) | https://www.pgadmin.org/download/ |
| psql (CLI, instalado com o PostgreSQL) | — |

---

## 🗂️ Estrutura do Projeto

```
Aprendendo SQL/
├── README.md                  ← Você está aqui
├── 01_ecommerce/
│   ├── schema.sql             ← Cria as tabelas
│   ├── seed.sql               ← Popula com dados realistas
│   └── exercicios.md          ← Exercícios progressivos
├── 02_hospital/
│   ├── schema.sql
│   ├── seed.sql
│   └── exercicios.md
├── 03_banco/
│   ├── schema.sql
│   ├── seed.sql
│   └── exercicios.md
├── 04_escola/
│   ├── schema.sql
│   ├── seed.sql
│   └── exercicios.md
└── 05_streaming/
    ├── schema.sql
    ├── seed.sql
    └── exercicios.md
```

---

## 🚀 Como Usar

### 1. Crie o banco de dados

```sql
CREATE DATABASE aprendendo_sql;
```

### 2. Execute o schema de um módulo

```bash
psql -U postgres -d aprendendo_sql -f "01_ecommerce/schema.sql"
```

### 3. Popule com dados

```bash
psql -U postgres -d aprendendo_sql -f "01_ecommerce/seed.sql"
```

### 4. Abra o arquivo de exercícios e pratique!

---

## 📚 Módulos

| # | Tema | Conceitos em Destaque |
|---|------|-----------------------|
| 1 | 🛒 E-commerce | JOINs, GROUP BY, filtros de datas |
| 2 | 🏥 Hospital | Dados temporais, agregações, relatórios |
| 3 | 🏦 Banco | CTEs, Window Functions, saldo corrente |
| 4 | 🎓 Escola | Médias, aprovação/reprovação, frequência |
| 5 | 🎬 Streaming | Engajamento, ranking, análise por plano |

---

## 🎯 Trilha de Aprendizagem Sugerida

```
Módulo 1 (E-commerce)   → SELECT, WHERE, JOIN, ORDER BY, GROUP BY
        ↓
Módulo 2 (Hospital)     → Funções de data, CASE WHEN, HAVING
        ↓
Módulo 3 (Banco)        → CTEs (WITH), Window Functions (ROW_NUMBER, SUM OVER)
        ↓
Módulo 4 (Escola)       → Subqueries, EXISTS, AVG, relatórios complexos
        ↓
Módulo 5 (Streaming)    → Análise avançada, RANK, PARTITION BY, índices
```

---

> **Dica**: Cada módulo usa um `CREATE SCHEMA` isolado para não misturar os dados. Você pode rodar todos os módulos no mesmo banco `aprendendo_sql`.
