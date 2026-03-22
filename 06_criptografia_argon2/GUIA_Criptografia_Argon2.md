# 🔐 AprendendoSQL Criptografado com Argon2
## Guia Completo de Segurança para Bancos de Dados PostgreSQL em Aplicações Reais

---

> **Antes de tudo: o aviso mais importante deste guia**
>
> Argon2 **não é executado dentro do PostgreSQL**. Ele é executado na **camada de aplicação** (Node.js, Python, Java, Go, etc.) **antes** de qualquer dado ser salvo ou consultado. O banco de dados apenas armazena o resultado (o hash). Entender isso é fundamental para não errar o projeto da sua aplicação.

---

## 📋 Índice

1. [O que realmente precisa de criptografia/hash?](#o-que-realmente-precisa)
2. [Hashing vs. Criptografia — a diferença crucial](#hashing-vs-criptografia)
3. [Por que Argon2?](#por-que-argon2)
4. [Como o Argon2 se encaixa na arquitetura com PostgreSQL](#arquitetura)
5. [Modelagem de banco de dados segura](#modelagem-segura)
6. [Exemplos práticos com os módulos do circuito](#exemplos-praticos)
7. [Pgcrypto — o que o PostgreSQL oferece nativamente](#pgcrypto)
8. [Erros Comuns — O que NÃO fazer](#erros-comuns)
9. [Checklist de segurança para produção](#checklist)

---

## 1. O que realmente precisa de criptografia/hash? {#o-que-realmente-precisa}

Este é o ponto onde **a maioria dos estudantes comete o maior erro**: tentar criptografar tudo, ou não criptografar o que deveria.

### 🔴 Dados que SEMPRE devem ser hasheados (Argon2)

| Tipo de dado | Por quê? | Como armazenar |
|---|---|---|
| **Senhas de usuário** | Se o banco vazar, senhas não podem ser expostas | `argon2id hash` (string ~97 chars) |
| **PINs e códigos de acesso** | Mesmo princípio das senhas | `argon2id hash` |
| **Perguntas de segurança** | Respostas são sensíveis | `argon2id hash` |
| **Tokens de recuperação de senha** | Evitar que um token interceptado dure para sempre | `SHA-256 hash` (simples, pois são de uso único e expiram) |

> ⚠️ **Hashing é irreversível.** Você nunca vai "descriptografar" uma senha — você vai comparar o hash da tentativa com o hash armazenado.

---

### 🟡 Dados que PODEM precisar de criptografia (reversível)

Estes dados precisam ser lidos depois — portanto precisam de **criptografia simétrica** (AES-256), **não** hashing:

| Tipo de dado | Contexto | Ferramenta |
|---|---|---|
| **Número de cartão de crédito** | Somente se você for obrigado a armazenar (PCI-DSS). O ideal é **não armazenar** — use uma gateway como Stripe/PagSeguro | AES-256 (app) ou `pgcrypto` (PostgreSQL) |
| **CPF/CNPJ completo** | Obrigado pela LGPD em contextos sensíveis | AES-256 (app layer) |
| **Prontuários médicos** | Regulamentação de saúde (HIPAA/LGPD) | AES-256 (app layer) |
| **Dados bancários** | Número de conta, agência em contextos específicos | AES-256 (app layer) |
| **Tokens OAuth armazenados** | Ex: refresh tokens de terceiros | AES-256 (app layer) |

---

### 🟢 Dados que NÃO precisam de criptografia

> Criptografar esses dados é **desperdício** de processamento e complica consultas sem benefício real:

- Nomes de produtos, categorias, descrições
- Preços, quantidades, saldos (esses são protegidos pelo controle de acesso, não por criptografia)
- Datas, horários, status de pedidos
- Nomes completos de clientes (use controle de acesso e pseudonimização se houver risco)
- E-mails (se você precisar buscar por e-mail, não pode criptografá-lo — use controle de acesso)
- Endereços (idem — controle de acesso é superior aqui)

> **Regra de ouro**: Se você precisar fazer `WHERE campo = 'valor'`, você **não pode** usar criptografia simétrica nesse campo sem uma construção especial (como busca por hash do valor).

---

## 2. Hashing vs. Criptografia — a diferença crucial {#hashing-vs-criptografia}

```
HASHING (Argon2, bcrypt, SHA-256)       CRIPTOGRAFIA (AES-256, RSA)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━     ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
dado → [algoritmo] → hash               dado → [chave + algoritmo] → cifra
                                         cifra → [chave + algoritmo] → dado

• Irreversível                           • Reversível (com a chave)
• Verificação por comparação             • Recuperação por descriptografia
• Para senhas e tokens                   • Para dados que serão lidos depois
• Argon2id é o estado da arte           • AES-256-GCM é o padrão atual
```

### O fluxo correto de uma senha com Argon2

```
CADASTRO:
usuário digita "MinhaS3nha!" → app calcula argon2id hash → salva hash no PostgreSQL

LOGIN:
usuário digita "MinhaS3nha!" → app calcula argon2id → compara com hash do banco
                                                        ↳ igual? → acesso permitido
                                                        ↳ diferente? → acesso negado

O banco de dados NUNCA vê a senha em texto puro.
```

---

## 3. Por que Argon2? {#por-que-argon2}

Argon2 ganhou a **Password Hashing Competition** em 2015 e é recomendado pela OWASP como a **primeira escolha** para hashing de senhas.

### Variantes do Argon2

| Variante | Use quando | Proteção contra |
|---|---|---|
| **Argon2id** ✅ (recomendado) | Qualquer aplicação web | GPU attacks + side-channel attacks |
| Argon2i | Sistemas com acesso físico adversarial | Side-channel attacks |
| Argon2d | Proof-of-work, crypto | GPU/ASIC attacks |

### Por que não usar MD5, SHA-1 ou SHA-256 para senhas?

| Algoritmo | Velocidade | Problema |
|---|---|---|
| MD5 | ~10 bilhões hash/seg (GPU) | Brute force trivial |
| SHA-256 | ~3 bilhões hash/seg (GPU) | Ainda muito rápido |
| bcrypt | ~150 hash/seg | Bom, mas sem resistência a memória |
| **Argon2id** | Configurável (~5–500ms) | Resistente a GPU, ASIC e ataques de memória |

### Parâmetros do Argon2id (recomendados pela OWASP, 2024)

```
m = 19456     (memória: ~19 MB por hash)
t = 2         (iterações: 2 passes)
p = 1         (paralelismo: 1 thread)
```

Esses valores fazem cada operação de hash demorar ~100–300ms, o que é:
- **Aceitável** para o usuário (quase imperceptível no login)
- **Devastador** para um atacante tentando milhões de senhas

---

## 4. Como o Argon2 se encaixa na arquitetura com PostgreSQL {#arquitetura}

```
┌─────────────────────────────────────────────────────────────────┐
│                        APLICAÇÃO (Node.js, Python, Java...)     │
│                                                                 │
│  ┌─────────────┐    argon2.hash()     ┌──────────────────────┐ │
│  │   Usuário   │ ─────────────────→  │   Hash Argon2id      │ │
│  │  (senha)    │                      │ $argon2id$v=19$m=... │ │
│  └─────────────┘                      └──────────┬───────────┘ │
│                                                   │             │
└───────────────────────────────────────────────────┼─────────────┘
                                                    │ INSERT / SELECT
                                          ┌─────────▼─────────┐
                                          │    PostgreSQL      │
                                          │                   │
                                          │  usuarios         │
                                          │  ┌─────────────┐  │
                                          │  │ senha_hash  │  │
                                          │  │ TEXT        │  │
                                          │  └─────────────┘  │
                                          └───────────────────┘
```

### A regra mais importante da arquitetura

> **O PostgreSQL NUNCA recebe a senha em texto puro.**  
> A senha existe apenas na memória da aplicação, pelo tempo mínimo necessário para calcular o hash.

---

## 5. Modelagem de banco de dados segura {#modelagem-segura}

Veja o arquivo `schema_seguro.sql` desta pasta para os exemplos de DDL completos.

### Tabela de usuários — modelo correto

```sql
CREATE TABLE usuarios (
    usuario_id     SERIAL PRIMARY KEY,
    nome           VARCHAR(120) NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,  -- não criptografado (precisa de WHERE)

    -- ✅ Hash Argon2id armazenado como texto (~97 caracteres)
    senha_hash     TEXT NOT NULL,

    -- ✅ Token de e-mail armazenado como SHA-256 hex (64 chars)
    -- O token real é enviado por e-mail; o banco guarda só o hash
    token_verif_email_hash  TEXT,
    token_verif_expira      TIMESTAMPTZ,

    email_verificado        BOOLEAN NOT NULL DEFAULT FALSE,
    ativo                   BOOLEAN NOT NULL DEFAULT TRUE,
    criado_em               TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ultimo_login            TIMESTAMPTZ,

    -- Controle de tentativas de login (proteção contra brute force)
    tentativas_login        SMALLINT NOT NULL DEFAULT 0,
    bloqueado_ate           TIMESTAMPTZ
);
```

### Por que o e-mail NÃO é criptografado aqui?

Porque você vai fazer:
```sql
SELECT * FROM usuarios WHERE email = 'joao@email.com';
```
Se o e-mail fosse criptografado com AES, precisaria decriptografar **todos os registros** para encontrar o usuário — impossível em escala.

**Solução alternativa quando o e-mail É sensível**: armazene um **hash determinístico** (SHA-256 com salt fixo por aplicação) do e-mail para busca, e o e-mail criptografado para exibição. Isso é avançado e necessário apenas em contextos de saúde, financeiro ou dados ultra-sensíveis.

### Dados que precisam ser criptografados na aplicação (AES-256)

```sql
-- Exemplo: tabela de cartões salvos
CREATE TABLE cartoes_salvos (
    cartao_id          SERIAL PRIMARY KEY,
    usuario_id         INT NOT NULL REFERENCES usuarios(usuario_id),

    -- ❌ NUNCA armazene o número completo do cartão sem criptografia
    -- ❌ NUNCA armazene o CVV (nem criptografado — proibido pelo PCI-DSS)

    -- ✅ últimos 4 dígitos (para exibição ao usuário) — texto puro OK
    ultimos_4          CHAR(4) NOT NULL,

    -- ✅ número completo criptografado com AES-256-GCM na aplicação
    numero_criptografado   BYTEA,  -- resultado da criptografia em bytes
    iv                     BYTEA,  -- Initialization Vector (único por registro)

    -- ✅ token do gateway de pagamento (ideal: use isso ao invés de criptografia)
    gateway_token      VARCHAR(200),

    bandeira           VARCHAR(20),
    nome_titular       VARCHAR(80),
    validade_mes       SMALLINT,
    validade_ano       SMALLINT,
    criado_em          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
```

---

## 6. Exemplos práticos com os módulos do circuito {#exemplos-praticos}

### Módulo E-commerce — tabela `clientes` segura

```sql
-- O que muda na tabela de clientes do módulo 1:

-- ❌ Versão original (sem segurança):
-- email VARCHAR(150) UNIQUE  -- OK para busca
-- (sem senha — mas em produção teria)

-- ✅ Em produção, adicione:
ALTER TABLE ecommerce.clientes ADD COLUMN senha_hash TEXT;
ALTER TABLE ecommerce.clientes ADD COLUMN token_reset_hash TEXT;
ALTER TABLE ecommerce.clientes ADD COLUMN token_reset_expira TIMESTAMPTZ;
ALTER TABLE ecommerce.clientes ADD COLUMN tentativas_login SMALLINT DEFAULT 0;
ALTER TABLE ecommerce.clientes ADD COLUMN bloqueado_ate TIMESTAMPTZ;

-- O CPF: considere armazenar criptografado (AES-256) se for dado ultrassensível
-- Mas então você perde o UNIQUE constraint e buscas diretas
-- Solução: armazene o hash do CPF para lookup + CPF criptografado para exibição
ALTER TABLE ecommerce.clientes ADD COLUMN cpf_hash TEXT UNIQUE;     -- SHA-256(cpf)
ALTER TABLE ecommerce.clientes ADD COLUMN cpf_cifrado BYTEA;         -- AES-256(cpf)
ALTER TABLE ecommerce.clientes ADD COLUMN cpf_iv BYTEA;
-- Remova a coluna cpf original se for por este caminho
```

### Módulo Hospital — dados de prontuário

```sql
-- Dados médicos são altamente sensíveis (LGPD + CFM)
-- Queixa, diagnóstico e observações podem precisar de criptografia

-- ✅ Versão segura da tabela consultas:
ALTER TABLE hospital.consultas
    ALTER COLUMN queixa TYPE BYTEA USING queixa::BYTEA,
    ALTER COLUMN diagnostico TYPE BYTEA USING diagnostico::BYTEA,
    ALTER COLUMN observacoes TYPE BYTEA USING observacoes::BYTEA;

-- Adicione colunas de IV para cada campo cifrado
ALTER TABLE hospital.consultas
    ADD COLUMN queixa_iv      BYTEA,
    ADD COLUMN diagnostico_iv BYTEA,
    ADD COLUMN obs_iv         BYTEA;

-- O médico cifra o texto antes de salvar; a aplicação decifra ao ler
-- Chave de criptografia gerenciada por um KMS (Key Management System)
-- ex: AWS KMS, HashiCorp Vault, Azure Key Vault
```

### Módulo Streaming — senhas de usuário

```sql
-- A tabela usuarios do módulo streaming já tem senha_hash TEXT
-- Isso é correto! O valor armazenado pelo Argon2id tem este formato:
-- $argon2id$v=19$m=19456,t=2,p=1$<salt_base64>$<hash_base64>

-- Exemplo do que fica no banco (NÃO é a senha — é o hash):
-- $argon2id$v=19$m=19456,t=2,p=1$c29tZXJhbmRvbXNhbHQ$RdescRuKqIAYs...

-- Consulta de login (a verificação acontece na aplicação, não no SQL):
SELECT usuario_id, senha_hash, ativo, tentativas_login, bloqueado_ate
FROM streaming.usuarios
WHERE email = 'aline.b@email.com';
-- A aplicação recebe senha_hash e faz: argon2.verify(hash, senhaDigitada)
```

---

## 7. Pgcrypto — o que o PostgreSQL oferece nativamente {#pgcrypto}

A extensão `pgcrypto` oferece algumas funções criptográficas diretamente no PostgreSQL. É útil para casos específicos, mas **não inclui Argon2**.

```sql
-- Instalar a extensão
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- O que pgcrypto OFERECE:
-- ✅ gen_random_bytes(n) — geração de bytes aleatórios (tokens seguros)
-- ✅ pgp_sym_encrypt / pgp_sym_decrypt — criptografia simétrica (AES)
-- ✅ crypt() / gen_salt() — hash bcrypt (NÃO Argon2, mas melhor que MD5)
-- ✅ digest() — SHA-256, SHA-512

-- Geração de token de recuperação de senha:
SELECT encode(gen_random_bytes(32), 'hex') AS token_seguro;
-- Resultado: 'a3f9b2c1...' (64 chars hex = 256 bits de entropia)

-- Hash bcrypt via pgcrypto (alternativa ao Argon2 dentro do banco):
SELECT crypt('MinhaS3nha!', gen_salt('bf', 12)) AS hash_bcrypt;
-- Resultado: '$2a$12$...' (bcrypt com 12 rounds)

-- Verificação de bcrypt:
SELECT crypt('MinhaS3nha!', senha_hash) = senha_hash AS senha_correta
FROM usuarios WHERE email = 'usuario@email.com';

-- Criptografia simétrica com pgcrypto (para dados que precisam ser lidos):
SELECT pgp_sym_encrypt('CPF secreto: 123.456.789-00', 'chave-secreta-256bits')
    AS dado_cifrado;

SELECT pgp_sym_decrypt(dado_cifrado, 'chave-secreta-256bits')
    AS dado_original
FROM tabela;
```

### pgcrypto vs. Argon2 na aplicação — quando usar cada um?

| Critério | pgcrypto (no banco) | Argon2 (na aplicação) |
|---|---|---|
| Onde é executado | Dentro do PostgreSQL | Na camada de aplicação |
| Hash de senhas | bcrypt (OK, mas não Argon2) | Argon2id ✅ (estado da arte) |
| Criptografia de campos | ✅ Conveniente | ✅ Mais seguro (chave não vai ao banco) |
| Gestão de chaves | Chave vai até o banco | Chave fica só na aplicação/KMS |
| Performance | Consome CPU do servidor DB | Consome CPU do servidor de app |
| Recomendação OWASP | Bcrypt OK | Argon2id preferido |

> **Decisão arquitetural importante**: Ao usar `pgp_sym_encrypt`, a chave de criptografia é enviada na query SQL. Isso significa que ela fica no log de queries do PostgreSQL se os logs estiverem habilitados. Para dados muito sensíveis, **prefira criptografar na aplicação** e só enviar os bytes cifrados ao banco.

---

## 8. Erros Comuns — O que NÃO fazer {#erros-comuns}

### ❌ Erro 1: Salvar a senha em texto puro

```sql
-- NUNCA FAÇA ISSO
INSERT INTO usuarios (email, senha) VALUES ('joao@email.com', 'MinhaS3nha!');
```

### ❌ Erro 2: Usar MD5 ou SHA-256 diretamente para senhas

```sql
-- TAMBÉM ERRADO — rápido demais, vulnerável a dicionário e rainbow tables
INSERT INTO usuarios (email, senha_hash)
VALUES ('joao@email.com', MD5('MinhaS3nha!'));
-- ou
VALUES ('joao@email.com', encode(digest('MinhaS3nha!', 'sha256'), 'hex'));
```

### ❌ Erro 3: Criptografar campos que precisam de filtro/busca

```sql
-- Isso vai funcionar mas é INEFICIENTE e ERRADO para campos buscáveis:
SELECT * FROM usuarios
WHERE pgp_sym_decrypt(email_cifrado, 'chave') = 'joao@email.com';
-- ^ Decifra TODOS os registros para fazer a comparação — O(n) sempre!
```

### ❌ Erro 4: Usar o mesmo salt para todos os hashes

```sql
-- NÃO concatene um salt fixo manualmente — use a biblioteca corretamente
-- Argon2 gera um salt aleatório automaticamente a cada hash
-- Você NÃO precisa (nem deve) gerenciar o salt manualmente com Argon2
```

### ❌ Erro 5: Armazenar tokens sem hash

```sql
-- Token de recuperação de senha em texto puro:
UPDATE usuarios SET token_reset = 'abc123xyz' WHERE email = '...';
-- Se o banco vazar, o atacante pode usar o token para resetar qualquer senha

-- ✅ Correto: armazene SHA-256 do token; o token real vai por e-mail
UPDATE usuarios
SET token_reset_hash = encode(digest('abc123xyz', 'sha256'), 'hex'),
    token_reset_expira = NOW() + INTERVAL '1 hour'
WHERE email = '...';
```

### ❌ Erro 6: Não limitar tentativas de login

```sql
-- Sem proteção, qualquer um pode tentar infinitas senhas:
-- ✅ Implemente no banco e na aplicação:
UPDATE usuarios
SET tentativas_login = tentativas_login + 1,
    bloqueado_ate = CASE
        WHEN tentativas_login + 1 >= 5
        THEN NOW() + INTERVAL '15 minutes'
        ELSE bloqueado_ate
    END
WHERE email = 'joao@email.com';
```

---

## 9. Checklist de segurança para produção {#checklist}

### Schema do banco de dados

- [ ] Senhas armazenadas como hash Argon2id (TEXT, ~97 chars)
- [ ] Nenhum campo chamado `senha`, `password` ou `pwd` contém texto puro
- [ ] Tokens de uso único (reset, verificação) armazenados como SHA-256 hash
- [ ] Tokens expiram (coluna `*_expira TIMESTAMPTZ`)
- [ ] Controle de tentativas de login (`tentativas_login`, `bloqueado_ate`)
- [ ] CPF/dados fiscais: avalie se criptografia é necessária para seu contexto LGPD
- [ ] Dados de saúde: criptografia obrigatória (LGPD art. 11 + CFM)
- [ ] Cartões de crédito: use gateway de pagamento — não armazene
- [ ] IVs (Initialization Vectors) únicos por registro para dados criptografados

### Configuração do PostgreSQL

- [ ] Connexão via TLS/SSL obrigatória (`ssl = on` no postgresql.conf)
- [ ] `ssl_min_protocol_version = 'TLSv1.2'`
- [ ] Logs de query protegidos (cuidado com `log_statement = 'all'` em produção)
- [ ] Usuário da aplicação com mínimos privilégios (sem SUPERUSER)
- [ ] Dados sensíveis em tablespaces separados (para TDE)
- [ ] Backups criptografados

### Aplicação

- [ ] Parâmetros Argon2id: `m=19456, t=2, p=1` (ou mais forte)
- [ ] Chaves de criptografia AES gerenciadas por KMS (nunca hardcoded)
- [ ] HTTPS obrigatório em produção
- [ ] Rate limiting no endpoint de login
- [ ] Logging sem dados sensíveis (nunca logar senhas, tokens ou chaves)
- [ ] Política de rotação de segredos e chaves

---

## Referências e Leituras Recomendadas

| Recurso | Link |
|---|---|
| OWASP Password Storage Cheat Sheet | https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html |
| Argon2 RFC 9106 | https://www.rfc-editor.org/rfc/rfc9106 |
| LGPD (Lei 13.709/2018) | https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm |
| PCI-DSS v4.0 | https://www.pcisecuritystandards.org/ |
| PostgreSQL pgcrypto docs | https://www.postgresql.org/docs/current/pgcrypto.html |
| Node.js: argon2 npm package | https://www.npmjs.com/package/argon2 |
| Python: argon2-cffi | https://argon2-cffi.readthedocs.io/ |

---

*Este guia faz parte do Circuito de Aprendizagem SQL — PostgreSQL.*  
*Consulte os módulos 1–5 para os modelos de dados base que foram estendidos aqui.*
