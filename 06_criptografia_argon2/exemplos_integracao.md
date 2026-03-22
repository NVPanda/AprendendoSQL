# 💻 Integração Argon2 com PostgreSQL — Exemplos por Linguagem

> Este arquivo mostra como o Argon2 é implementado na **camada de aplicação** antes de interagir com o PostgreSQL. O banco de dados apenas recebe e armazena o hash resultante.

---

## Fluxo Geral (Qualquer Linguagem)

```
CADASTRO:
1. Usuário submete senha → aplicação recebe em memória
2. Aplicação calcula: hash = Argon2id.hash(senha, params)
3. Aplicação executa: INSERT INTO usuarios (email, senha_hash) VALUES ($1, $2)
4. hash é armazenado; senha é descartada da memória

LOGIN:
1. Usuário submete senha → aplicação recebe em memória
2. Aplicação executa: SELECT senha_hash FROM usuarios WHERE email = $1
3. Aplicação verifica: Argon2id.verify(senha_hash, senha_submetida)
4. Se OK → gera token de sessão e armazena hash do token no banco
5. Token real vai para o cliente (cookie httpOnly, secure)
```

---

## Node.js / TypeScript

### Instalação

```bash
npm install argon2 pg
```

### Cadastro de usuário

```typescript
import argon2 from 'argon2';
import { Pool } from 'pg';

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

async function cadastrarUsuario(nome: string, email: string, senha: string) {
    // ✅ Parâmetros recomendados (OWASP 2024)
    const senhaHash = await argon2.hash(senha, {
        type: argon2.argon2id,
        memoryCost: 19456,  // 19 MB
        timeCost: 2,         // 2 iterações
        parallelism: 1,      // 1 thread
    });

    // O banco recebe apenas o hash — NUNCA a senha
    const result = await pool.query(
        `INSERT INTO seguro.usuarios (nome, email, senha_hash)
         VALUES ($1, $2, $3)
         RETURNING usuario_id`,
        [nome, email, senhaHash]
    );

    return result.rows[0].usuario_id;
}
```

### Login com proteção contra brute force

```typescript
import crypto from 'crypto';
import argon2 from 'argon2';

async function fazerLogin(email: string, senha: string, ip: string) {
    // 1. Buscar usuário (sem expor dados além do necessário)
    const { rows } = await pool.query(
        `SELECT usuario_id, senha_hash, ativo,
                tentativas_login, bloqueado_ate
         FROM seguro.usuarios
         WHERE email = $1`,
        [email]
    );

    if (rows.length === 0) {
        // ✅ Mesmo timing para evitar user enumeration attack
        await argon2.hash('dummy-para-timing-constante');
        throw new Error('Credenciais inválidas');
    }

    const usuario = rows[0];

    // 2. Verificar bloqueio
    if (usuario.bloqueado_ate && new Date(usuario.bloqueado_ate) > new Date()) {
        throw new Error('Conta bloqueada temporariamente. Tente mais tarde.');
    }

    // 3. Verificar senha com Argon2
    const senhaCorreta = await argon2.verify(usuario.senha_hash, senha);

    if (!senhaCorreta) {
        // Registrar tentativa falha no banco
        await pool.query(
            'SELECT seguro.registrar_tentativa_falha($1)',
            [email]
        );
        throw new Error('Credenciais inválidas');
    }

    // 4. Login bem-sucedido — gerar token de sessão
    const tokenReal = crypto.randomBytes(32).toString('hex'); // 256 bits
    const tokenHash = crypto.createHash('sha256').update(tokenReal).digest('hex');

    const expiracao = new Date();
    expiracao.setDate(expiracao.getDate() + 30); // 30 dias

    await pool.query(
        `INSERT INTO seguro.sessoes (usuario_id, token_hash, ip, expira_em)
         VALUES ($1, $2, $3, $4)`,
        [usuario.usuario_id, tokenHash, ip, expiracao]
    );

    // 5. Registrar sucesso (resetar tentativas)
    await pool.query(
        'SELECT seguro.registrar_login_sucesso($1, $2)',
        [usuario.usuario_id, ip]
    );

    // ✅ Retornar o token REAL para o cliente (vai no cookie httpOnly)
    // O banco só guarda o HASH do token
    return { token: tokenReal, expira_em: expiracao };
}
```

### Validação de sessão por request

```typescript
async function validarSessao(tokenDoCookie: string) {
    // Hash do token recebido para buscar no banco
    const tokenHash = crypto
        .createHash('sha256')
        .update(tokenDoCookie)
        .digest('hex');

    const { rows } = await pool.query(
        'SELECT * FROM seguro.sessao_valida($1)',
        [tokenHash]
    );

    if (rows.length === 0) throw new Error('Sessão inválida ou expirada');

    return rows[0]; // { usuario_id, expira_em }
}
```

### Recuperação de senha

```typescript
async function solicitarResetSenha(email: string) {
    // 1. Gerar token real (vai por e-mail)
    const tokenReal = crypto.randomBytes(32).toString('hex');

    // 2. Armazenar apenas o hash no banco
    const tokenHash = crypto
        .createHash('sha256')
        .update(tokenReal)
        .digest('hex');

    const expiracao = new Date(Date.now() + 60 * 60 * 1000); // 1 hora

    await pool.query(
        `UPDATE seguro.usuarios
         SET token_reset_hash = $1, token_reset_expira = $2
         WHERE email = $3`,
        [tokenHash, expiracao, email]
    );

    // 3. Enviar e-mail com tokenReal (NÃO tokenHash)
    await enviarEmailReset(email, tokenReal);
}

async function confirmarResetSenha(tokenReal: string, novaSenha: string) {
    const tokenHash = crypto
        .createHash('sha256')
        .update(tokenReal)
        .digest('hex');

    // 1. Verificar token válido e não expirado
    const { rows } = await pool.query(
        `SELECT usuario_id FROM seguro.usuarios
         WHERE token_reset_hash = $1 AND token_reset_expira > NOW()`,
        [tokenHash]
    );

    if (rows.length === 0) throw new Error('Token inválido ou expirado');

    // 2. Hash da nova senha com Argon2id
    const novaSenhaHash = await argon2.hash(novaSenha, {
        type: argon2.argon2id,
        memoryCost: 19456,
        timeCost: 2,
        parallelism: 1,
    });

    // 3. Atualizar banco e invalidar token
    await pool.query(
        `UPDATE seguro.usuarios
         SET senha_hash = $1,
             token_reset_hash = NULL,
             token_reset_expira = NULL,
             tentativas_login = 0,
             bloqueado_ate = NULL
         WHERE usuario_id = $2`,
        [novaSenhaHash, rows[0].usuario_id]
    );
}
```

---

## Python

### Instalação

```bash
pip install argon2-cffi psycopg2-binary
```

### Cadastro e login

```python
import hashlib
import secrets
from argon2 import PasswordHasher
from argon2.exceptions import VerifyMismatchError
import psycopg2

# ✅ Configuração recomendada (OWASP 2024)
ph = PasswordHasher(
    time_cost=2,         # t: iterações
    memory_cost=19456,   # m: memória em KB (~19 MB)
    parallelism=1,       # p: threads
    hash_len=32,         # comprimento do hash
    salt_len=16,         # comprimento do salt
)

def cadastrar_usuario(conn, nome: str, email: str, senha: str) -> int:
    """Cadastra usuário com hash Argon2id da senha."""
    senha_hash = ph.hash(senha)  # gera salt aleatório automaticamente

    with conn.cursor() as cur:
        cur.execute(
            """INSERT INTO seguro.usuarios (nome, email, senha_hash)
               VALUES (%s, %s, %s)
               RETURNING usuario_id""",
            (nome, email, senha_hash)
        )
        usuario_id = cur.fetchone()[0]
    conn.commit()
    return usuario_id

def fazer_login(conn, email: str, senha: str) -> dict:
    """Verifica credenciais e retorna token de sessão."""
    with conn.cursor() as cur:
        cur.execute(
            """SELECT usuario_id, senha_hash, ativo,
                      tentativas_login, bloqueado_ate
               FROM seguro.usuarios
               WHERE email = %s""",
            (email,)
        )
        row = cur.fetchone()

    # Mesmo tempo para usuário não encontrado (anti-enumeration)
    if row is None:
        ph.hash('dummy-timing')  # timing constante
        raise ValueError("Credenciais inválidas")

    usuario_id, senha_hash, ativo, tentativas, bloqueado_ate = row

    try:
        ph.verify(senha_hash, senha)
    except VerifyMismatchError:
        conn.cursor().execute(
            "SELECT seguro.registrar_tentativa_falha(%s)", (email,)
        )
        conn.commit()
        raise ValueError("Credenciais inválidas")

    # ✅ Argon2 auto-upgrade: rehash se parâmetros mudaram
    if ph.check_needs_rehash(senha_hash):
        novo_hash = ph.hash(senha)
        with conn.cursor() as cur:
            cur.execute(
                "UPDATE seguro.usuarios SET senha_hash = %s WHERE usuario_id = %s",
                (novo_hash, usuario_id)
            )
        conn.commit()

    # Gerar token de sessão
    token_real = secrets.token_hex(32)  # 256 bits
    token_hash = hashlib.sha256(token_real.encode()).hexdigest()

    with conn.cursor() as cur:
        cur.execute(
            """INSERT INTO seguro.sessoes (usuario_id, token_hash, expira_em)
               VALUES (%s, %s, NOW() + INTERVAL '30 days')""",
            (usuario_id, token_hash)
        )
        cur.execute(
            "SELECT seguro.registrar_login_sucesso(%s, %s)",
            (usuario_id, '0.0.0.0')
        )
    conn.commit()

    return {"token": token_real}
```

---

## Exercícios Práticos

### Exercício 1 — Cadastro seguro (SQL direto)

Simule o que a aplicação faria ao cadastrar um usuário. Use `pgcrypto` para gerar um token fictício e seu hash:

```sql
SET search_path TO seguro;

-- A senha já viria hasheada da aplicação.
-- Este é um hash Argon2id de exemplo (o real é gerado pelo app):
DO $$
DECLARE
    v_hash_ficticio TEXT := '$argon2id$v=19$m=19456,t=2,p=1$c2FsdGFsZWF0b3Jpbw$RdescABC123...';
    v_token TEXT;
    v_token_hash TEXT;
BEGIN
    -- Gerar um token de verificação de e-mail
    v_token := encode(gen_random_bytes(32), 'hex');
    v_token_hash := encode(digest(v_token, 'sha256'), 'hex');

    INSERT INTO usuarios (nome, email, senha_hash, token_verif_hash, token_verif_expira)
    VALUES (
        'João Teste',
        'joao.teste@email.com',
        v_hash_ficticio,
        v_token_hash,
        NOW() + INTERVAL '24 hours'
    );

    RAISE NOTICE 'Token enviado por e-mail (não armazenado): %', v_token;
    RAISE NOTICE 'Hash armazenado no banco: %', v_token_hash;
END;
$$;
```

### Exercício 2 — Verificar sessão válida

```sql
-- Testar a função de validação de sessão
-- (Com um hash fictício — em produção viria do cookie)
SELECT * FROM seguro.sessao_valida('hash-que-nao-existe');
-- Retorna 0 linhas → sessão inválida

-- Inspecionar sessões ativas
SELECT
    s.sessao_id,
    u.email,
    s.ip,
    s.criado_em,
    s.expira_em,
    s.expira_em - NOW() AS tempo_restante,
    s.revogado
FROM sessoes s
JOIN usuarios u ON u.usuario_id = s.usuario_id
WHERE NOT s.revogado AND s.expira_em > NOW();
```

### Exercício 3 — Simular brute force e bloqueio

```sql
-- Simular 6 tentativas de login falhas consecutivas
SELECT seguro.registrar_tentativa_falha('joao.teste@email.com');
SELECT seguro.registrar_tentativa_falha('joao.teste@email.com');
SELECT seguro.registrar_tentativa_falha('joao.teste@email.com');
SELECT seguro.registrar_tentativa_falha('joao.teste@email.com');
SELECT seguro.registrar_tentativa_falha('joao.teste@email.com');
SELECT seguro.registrar_tentativa_falha('joao.teste@email.com');

-- Verificar estado da conta
SELECT email, tentativas_login, bloqueado_ate,
       bloqueado_ate > NOW() AS esta_bloqueado
FROM seguro.usuarios
WHERE email = 'joao.teste@email.com';
```

### Exercício 4 — Gerar tokens seguros com pgcrypto

```sql
-- Gerar e hashar um token de recuperação de senha
WITH token_gerado AS (
    SELECT encode(gen_random_bytes(32), 'hex') AS token_real
)
SELECT
    token_real AS "Token enviado por e-mail (NÃO armazene este)",
    encode(digest(token_real, 'sha256'), 'hex') AS "Hash armazenado no banco"
FROM token_gerado;
```

### Exercício 5 — Row Level Security

```sql
-- Configurar contexto de usuário e testar RLS
SET LOCAL app.usuario_id = '1';
SELECT * FROM seguro.dados_pessoais_sensiveis;
-- Só retorna registros do usuario_id = 1

SET LOCAL app.usuario_id = '2';
SELECT * FROM seguro.dados_pessoais_sensiveis;
-- Só retorna registros do usuario_id = 2
```

---

## Referência rápida: o que vai no banco vs. o que fica na aplicação

| Dado | Onde fica | Formato no banco |
|---|---|---|
| Senha | Banco (hash) | `TEXT` — `$argon2id$v=19$...` (~97 chars) |
| Token de sessão | Cookie/Header (real) + Banco (hash) | `TEXT` — SHA-256 hex (64 chars) |
| Token de reset | E-mail (real) + Banco (hash) | `TEXT` — SHA-256 hex (64 chars) |
| CPF (buscável) | Banco (hash determinístico) | `TEXT` — SHA-256 hex |
| CPF (legível) | Banco (cifrado) + App (chave) | `BYTEA` + `BYTEA` (IV) |
| Dados médicos | Banco (cifrado) + KMS (chave) | `BYTEA` + `BYTEA` (IV) |
| Número do cartão | Gateway de pagamento | Não armazene no banco |
| Chave AES-256 | KMS externo (Vault, AWS KMS) | **Nunca no banco** |
