# Fluxo Multi-Database — Monólito CultivaClub

> **Criada em:** 2026-04-18
> **Contexto:** Apos estruturar o schema na mao (DDL rodado no Supabase), o monolito foi ajustado para consumir **duas databases separadas** dentro do mesmo projeto Supabase — uma para usuarios, outra para objetos (Cards + Tarefas). Mesma aplicacao, dois DataSources.

---

## 1. Decisao de Arquitetura

**Monolito + Multi-DataSource.**

- Codigo continua empacotado em 1 unico artefato (`cultivaclub-monolito-0.0.1-SNAPSHOT.jar`).
- Em tempo de execucao, ele abre **duas conexoes JDBC distintas**:
  - `usuariosDataSource` → database `cultivaclub_usuarios`
  - `objetosDataSource`  → database `cultivaclub_objetos`
- Cada `@Repository` e amarrado a exatamente **um** `EntityManagerFactory` / `TransactionManager` pelo pacote onde reside.

**Por que nao 1 database so com 2 schemas?**

- O schema logico dos modulos ja esta separado pelo pacote Java.
- Separar em databases deixa explicito que **nao existe JOIN entre usuarios e cards** no plano do banco — a ponte e sempre a aplicacao (via `id_usuario` passado pelo payload / cookie de sessao).
- Facilita uma eventual separacao futura em 2 microsservicos (volta ao desenho original), sem precisar migrar dados entre schemas.

---

## 2. Mapa de Pacotes × Database

| Pacote Java | Entidade | Database | Tabela |
|---|---|---|---|
| `com.cultivaclub.monolito.usuarios.domain` | `Usuario` | **usuarios** | `usuario` |
| `com.cultivaclub.monolito.usuarios.repository` | `UsuarioRepository` | **usuarios** | — |
| `com.cultivaclub.monolito.objetos.domain` | `Cards` | **objetos** | `cards` |
| `com.cultivaclub.monolito.objetos.domain` | `Tarefas` | **objetos** | `tarefas` |
| `com.cultivaclub.monolito.objetos.repository` | `CardsRepository`, `TarefasRepository` | **objetos** | — |

---

## 3. Como a Ligacao Usuario ↔ Card e Garantida

PostgreSQL **nao suporta FK entre databases**. A coluna `cards.id_usuario` e apenas UUID + indice — sem `FOREIGN KEY`. A integridade e mantida em 3 camadas da aplicacao:

1. **Rota Next.js (`src/app/api/cards/**`)** le o cookie `user-info`, extrai `id`, e injeta `idUsuario` no body/query.
2. **Controller do monolito (`CardsController`)** recebe `idUsuario` e repassa ao service.
3. **Service (`CardsService`)** filtra toda consulta de Cards por `id_usuario` (principio do "tenant implicito"). Em caso de usuario deletado, um job de limpeza (TODO, ver [[Pendencias/TODO - CultivaClub]]) remove os cards orfaos.

```
Browser
  │  cookie user-info.id
  ▼
Next.js /api/cards/*  ──► adiciona idUsuario ao payload
  │
  ▼
Monolito /api/cards/*  (CardsController)
  │
  ▼
CardsService ─────── TransactionManager (objetos) ──► DB objetos
                                                     └── tabela cards(id_usuario UUID)

UsuarioService ────── TransactionManager (usuarios) ──► DB usuarios
                                                       └── tabela usuario(id UUID)
```

> **Regra de ouro:** nenhuma transacao cobre as duas DBs ao mesmo tempo. Se precisar (ex.: deletar usuario + cards dele), faca em passos com compensacao na camada de servico.

---

## 4. Arquivos de Configuracao Envolvidos

### 4.1 `application.yaml`
- Bloco `app.datasources.usuarios` → URL/user/password + Hikari.
- Bloco `app.datasources.objetos`  → URL/user/password + Hikari.
- `spring.jpa.hibernate.ddl-auto: validate` em prod (schema criado manualmente).

### 4.2 `common/config/UsuariosDataSourceConfig.java`
- `@Primary` em DataSource/EMF/TransactionManager.
- `@EnableJpaRepositories(basePackages = "com.cultivaclub.monolito.usuarios.repository", ...)`.

### 4.3 `common/config/ObjetosDataSourceConfig.java`
- `@EnableJpaRepositories(basePackages = "com.cultivaclub.monolito.objetos.repository", ...)`.

### 4.4 `common/config/JpaAuditingConfig.java`
- `@EnableJpaAuditing` isolado (por fora dos EMFs).

---

## 5. Variaveis de Ambiente

Definidas em `.env.example` na raiz do monolito. Em produção, cada provider (Railway/Render) tem um painel proprio:

| Variavel | Descricao |
|---|---|
| `DB_USUARIOS_URL` | `jdbc:postgresql://<host>:5432/<db-usuarios>?sslmode=require` |
| `DB_USUARIOS_USERNAME` | Usuario do pooler Supabase (`postgres.<project-ref>`) |
| `DB_USUARIOS_PASSWORD` | Senha do pooler |
| `DB_OBJETOS_URL` | `jdbc:postgresql://<host>:5432/<db-objetos>?sslmode=require` |
| `DB_OBJETOS_USERNAME` | idem |
| `DB_OBJETOS_PASSWORD` | idem |
| `JWT_SECRET` | 48+ caracteres aleatorios |
| `JWT_EXPIRATION` | Em ms (padrao `86400000` = 24h) |
| `FRONTEND_URL` | Lista separada por virgula (localhost + dominio prod) |
| `ADMIN_LOGIN` / `ADMIN_EMAIL` / `ADMIN_PASSWORD` | Conta reservada com role `ADMIN` |
| `JPA_DDL_AUTO` | `validate` em prod, `none` se quiser desligar a checagem |

> **Importante:** `sslmode=require` e obrigatorio no Supabase — o pooler recusa conexoes sem TLS.

---

## 6. Health Checks

O endpoint `/actuator/health` retorna o status das **duas** DBs via `DataSourceHealthIndicator` (gerado automatico por cada Hikari). Use isso no readiness probe do provider:

```
GET /actuator/health
{
  "status": "UP",
  "components": {
    "db": {
      "status": "UP",
      "components": {
        "usuariosDataSource": { "status": "UP" },
        "objetosDataSource":  { "status": "UP" }
      }
    }
  }
}
```

---

## 7. Pendencias Especificas Desta Arquitetura

- [ ] Job de limpeza para `cards` orfaos (usuario deletado → cards ainda existem em outra DB).
- [ ] Endpoint `/admin/consistency-check` que lista `cards.id_usuario` sem `usuario.id` correspondente.
- [ ] Tracing/observabilidade: incluir nome do pool nos logs (`HikariPool-Usuarios` vs `HikariPool-Objetos`) para debugar latencia por DB.

Veja tambem [[Pendencias/Deploy do Monolito]] e [[Pendencias/TODO - CultivaClub]].

---

## 8. Referencias Cruzadas

- [[Arquitetura/Estrutura do Monolito]] — divisao de pacotes do codigo
- [[Banco de Dados/Schema Geral]] — DDL completo das 3 tabelas
- [[Pendencias/Deploy do Monolito]] — checklist de deploy consolidado
- [[Notas Passageiras/Vou estruturar o banco na mao]] — decisao original de fazer DDL manual
