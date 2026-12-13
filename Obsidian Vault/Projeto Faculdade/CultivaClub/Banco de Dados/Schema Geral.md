# Schema do Banco de Dados

> **Ultima atualizacao:** 2026-04-18 — apos migracao para monolito + split em duas databases no Supabase.

## Provedor
- **Supabase** (PostgreSQL gerenciado)
- **Mesmo projeto**, porem **duas databases distintas**:
  - `cultivaclub_usuarios` — dados de autenticacao e perfil
  - `cultivaclub_objetos`  — dados de cards e tarefas

> Credenciais reais ficam apenas em `.env` local (nao commitado) e no painel do provider de deploy. Consultar [[Arquitetura/Fluxo Multi-Database]] para detalhes de conexao.

---

## Database: `cultivaclub_usuarios`

### Tabela `usuario` (schema `public`)

| Coluna | Tipo | Restricoes |
|---|---|---|
| `id` | UUID | PK, default `gen_random_uuid()` |
| `login` | VARCHAR(50) | NOT NULL, UNIQUE |
| `email` | VARCHAR(100) | NOT NULL, UNIQUE |
| `senha` | VARCHAR(255) | NOT NULL (hash BCrypt, strength 11) |
| `nome` | VARCHAR(150) | nullable |
| `role` | VARCHAR(20) | NOT NULL, DEFAULT `'Usuario'`, CHECK in (`ADMIN`, `Usuario`, `UsuarioPro`) |
| `data_cadastro` | TIMESTAMP(6) | `@CreatedDate`, nao atualizavel |
| `data_atualizacao` | TIMESTAMP(6) | `@LastModifiedDate` |

**Indices:** `idx_usuario_login`, `idx_usuario_email`
**Uniques:** `uk_usuario_login`, `uk_usuario_email`

---

## Database: `cultivaclub_objetos`

### Tabela `cards` (schema `public`)

| Coluna | Tipo | Restricoes |
|---|---|---|
| `id` | UUID | PK, default `gen_random_uuid()` |
| `titulo` | VARCHAR(100) | NOT NULL |
| `alimento` | VARCHAR(100) | NOT NULL, CHECK no conjunto `TIPO_ALIMENTOS` (enum as string) |
| `id_usuario` | UUID | NOT NULL, **sem FK fisica** (usuario vive em outra DB) |
| `anotacoes` | VARCHAR(1000) | NOT NULL |
| `data_cadastro` | TIMESTAMP(6) | `@CreatedDate` |
| `data_atualizacao` | TIMESTAMP(6) | `@LastModifiedDate` |

**Indices:** `idx_cards_id_usuario`, `idx_cards_alimento`

### Tabela `tarefas` (schema `public`)

| Coluna | Tipo | Restricoes |
|---|---|---|
| `id` | UUID | PK, default `gen_random_uuid()` |
| `titulo` | VARCHAR(150) | NOT NULL |
| `descricao` | VARCHAR(500) | nullable |
| `concluida` | BOOLEAN | NOT NULL, DEFAULT FALSE |
| `data_limite` | TIMESTAMP(6) | nullable |
| `card_id` | UUID | NOT NULL, FK → `cards.id` ON DELETE CASCADE |
| `data_cadastro` | TIMESTAMP(6) | `@CreatedDate` |
| `data_atualizacao` | TIMESTAMP(6) | `@LastModifiedDate` |

**Indices:** `idx_tarefas_card_id`, `idx_tarefas_concluida`, `idx_tarefas_data_limite`

---

## Integridade Cross-Database

A coluna `cards.id_usuario` **nao e FK fisica** porque PostgreSQL nao suporta FK entre databases distintas. A integridade e validada na camada de aplicacao (ver [[Arquitetura/Fluxo Multi-Database]] secao 3).

---

## Decisoes de Schema

- **DDL manual** (sem Flyway/Liquibase). O codigo usa `ddl-auto: validate` em producao — so confere se o schema bate com as entidades.
- **UUID** em todas as PKs (`gen_random_uuid()` via extensao `pgcrypto`).
- **Enums armazenados como string** (`@Enumerated(EnumType.STRING)`): `role` e `alimento`.
- **Audit fields** (`data_cadastro`, `data_atualizacao`) gerenciados pelo Spring Data via `@CreatedDate`/`@LastModifiedDate` em `AuditingEntityListener`.

---

## Scripts DDL

Os comandos `CREATE TABLE` completos (prontos para colar no SQL Editor do Supabase) estao em [[Notas Passageiras/Vou estruturar o banco na mao]] e foram gerados a partir das entidades JPA em 2026-04-18.

---

## Referencias

- [[Arquitetura/Fluxo Multi-Database]] — como o monolito consome as duas DBs
- [[Arquitetura/Estrutura do Monolito]] — divisao de pacotes do codigo
- [[Pendencias/Deploy do Monolito]] — checklist de deploy
