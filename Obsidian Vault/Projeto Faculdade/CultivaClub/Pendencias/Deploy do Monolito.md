# Deploy do Monolito — Checklist

> **Ultima atualizacao:** 2026-04-18 (tarde) — apos ajuste multi-datasource.
> Base: [[CultivaClub/Arquitetura/Estrutura do Monolito]] + [[CultivaClub/Arquitetura/Fluxo Multi-Database]].

---

## Infra alvo

| Camada | Servico | Observacao |
|---|---|---|
| Banco de dados | Supabase | **1 projeto, 2 databases**: `cultivaclub_usuarios` + `cultivaclub_objetos` |
| Backend (monolito) | Railway / Render | 1 unico deploy do jar `cultivaclub-monolito-0.0.1-SNAPSHOT.jar` |
| Frontend (Next.js) | Vercel | Apontar `GATEWAY_URL` pro Railway |
| Mensageria | — | Nao precisa (RabbitMQ removido) |

---

## Checklist ordenado

### 1. Banco de dados — **DONE**
- [x] Criar as duas databases no Supabase (`cultivaclub_usuarios`, `cultivaclub_objetos`).
- [x] Rodar DDL manual das tabelas `usuario`, `cards`, `tarefas` (scripts em [[Notas Passageiras/Vou estruturar o banco na mao]]).
- [x] Decisao documentada em [[Banco de Dados/Schema Geral]] e [[Arquitetura/Fluxo Multi-Database]].
- [ ] **Smoke test:** abrir cada database no SQL Editor e rodar `SELECT * FROM usuario LIMIT 1;` / `SELECT * FROM cards LIMIT 1;` pra garantir que nao ha erro de schema.

### 2. Tirar o modo "sem banco" — **DONE**
- [x] Removido o bloco `spring.autoconfigure.exclude`.
- [x] `application.yaml` reescrito com `app.datasources.usuarios` e `app.datasources.objetos`, cada um apontando pra sua DB.
- [x] `UsuariosDataSourceConfig` (primary) e `ObjetosDataSourceConfig` criadas em `common/config/`.
- [x] `JpaAuditingConfig` isolada (fora do main).
- [x] `CorsConfig` aceita lista de origens.

### 3. JWT real (pre-requisito — **PENDENTE**)
- [ ] Criar `JwtService` (gerar + validar) usando `jjwt-api`.
- [ ] Criar `JwtAuthenticationFilter extends OncePerRequestFilter`.
- [ ] `LoginController` retornando JWT de verdade no campo `token` (hoje: UUID placeholder).
- [ ] `app.jwt.secret` via env (`JWT_SECRET`) — **nunca commitar**.
- [ ] Gerar secret para prod: `openssl rand -base64 48`.

### 4. Proteger endpoints no `SecurityConfiguration` — **PENDENTE**
Hoje tudo esta `permitAll()`. Ajustar para:
- [ ] Publico: `POST /cadastro`, `POST /login`, `/actuator/health`.
- [ ] Autenticado: `/api/cards/**`.
- [ ] Somente `ADMIN`: `DELETE /cadastro/{id}`, `PATCH /cadastro/{id}/role`, `GET /cadastro`.
- [ ] Registrar `JwtAuthenticationFilter` antes de `UsernamePasswordAuthenticationFilter`.

### 5. CORS para producao — **DONE (precisa so da env)**
- [x] `CorsConfig` le lista separada por virgula.
- [ ] Setar `FRONTEND_URL=http://localhost:3000,https://<seu-dominio>.vercel.app` no provider.
- [ ] Sem barra no final — o browser e implacavel.

### 6. Build e healthcheck — **DONE + etapa final**
- [x] `spring-boot-starter-actuator` no `pom.xml`.
- [x] `/actuator/health` inclui status das 2 DBs (`usuariosDataSource`, `objetosDataSource`).
- [ ] Rodar `./mvnw clean package -DskipTests` localmente → verificar se o jar gera sem erro.
- [ ] Start command no Railway: `java -jar target/cultivaclub-monolito-0.0.1-SNAPSHOT.jar`.
- [ ] `SERVER_PORT=${PORT}` — Railway injeta `PORT`, `application.yaml` usa `${SERVER_PORT:8080}`.

### 7. Variaveis de ambiente no Railway — **PENDENTE**

Arquivo de referencia: `Projeto-CultivaClub-Monolito/.env.example`.

| Nome | Valor | Onde achar |
|---|---|---|
| `SERVER_PORT` | `${PORT}` | Railway injeta |
| `DB_USUARIOS_URL` | `jdbc:postgresql://<host>:5432/cultivaclub_usuarios?sslmode=require` | Supabase > Database > Connection pooling (Session) |
| `DB_USUARIOS_USERNAME` | `postgres.<project-ref>` | Supabase |
| `DB_USUARIOS_PASSWORD` | (do Supabase) | Supabase |
| `DB_OBJETOS_URL` | `jdbc:postgresql://<host>:5432/cultivaclub_objetos?sslmode=require` | Supabase |
| `DB_OBJETOS_USERNAME` | `postgres.<project-ref>` | Supabase |
| `DB_OBJETOS_PASSWORD` | (do Supabase) | Supabase |
| `JPA_DDL_AUTO` | `validate` | fixo |
| `JWT_SECRET` | 48+ chars aleatorios | `openssl rand -base64 48` |
| `JWT_EXPIRATION` | `86400000` | 24h |
| `FRONTEND_URL` | `http://localhost:3000,https://<app>.vercel.app` | Vercel |
| `ADMIN_LOGIN` / `ADMIN_EMAIL` / `ADMIN_PASSWORD` | opcional | voce define |
| `LOG_LEVEL_ROOT` / `LOG_LEVEL_APP` | `INFO` | fixo |

### 8. Frontend (Vercel) — **PENDENTE**
- [ ] Setar `GATEWAY_URL=https://<monolito>.up.railway.app` nas env vars do projeto.
- [ ] Confirmar que os route handlers do Next.js (13 arquivos em `src/app/api/**`) usam `process.env.GATEWAY_URL` — **ja usam**.
- [ ] Rebuild/redeploy **depois** que o backend estiver UP.

### 9. Testes de fumaca pos-deploy
- [ ] `GET /actuator/health` → 200 com `usuariosDataSource` e `objetosDataSource` UP.
- [ ] `POST /cadastro` cria usuario (checar na tabela `usuario` no database de usuarios).
- [ ] `POST /login` devolve token + id + nome.
- [ ] `POST /api/cards` cria card (checar em `cards` no database de objetos).
- [ ] `GET /api/cards` lista os proprios cards.
- [ ] `POST /api/cards/{id}/tarefas` cria tarefa.
- [ ] `PATCH /api/cards/{id}/tarefas/{tarefaId}/concluir` marca concluida.
- [ ] `GET /api/cards/tarefas/calendario?data=2026-04-18` retorna tarefas do dia.
- [ ] Frontend consegue logar, criar card, criar tarefa, marcar concluida — fluxo end-to-end.

---

## Atalhos para quando algo quebrar

- **`DataSourceProperties`: Failed to determine a suitable driver class**
  → env var `DB_*_URL` nao foi carregada. Conferir se esta setada no provider.
- **`org.hibernate.tool.schema.spi.SchemaManagementException: Schema-validation: missing table`**
  → tabela nao existe na database certa. O Hibernate olhou no DS errado. Confirmar que a entidade esta no pacote certo (`usuarios/domain` vs `objetos/domain`).
- **`HikariPool-Usuarios - Connection is not available`**
  → senha ou host errados, ou nao passou `sslmode=require`.
- **401 em tudo (depois do JWT):** secret diferente entre deploy e local.
- **CORS bloqueando:** `FRONTEND_URL` com barra final, ou origem nao listada.

---

## Referencias

- [[Arquitetura/Estrutura do Monolito]]
- [[Arquitetura/Fluxo Multi-Database]] — **leitura obrigatoria antes do deploy**
- [[Arquitetura/Migracao para Monolito]]
- [[Banco de Dados/Schema Geral]]
- [[Pendencias/TODO - CultivaClub]]
- [[Notas Passageiras/Vou estruturar o banco na mao]]
