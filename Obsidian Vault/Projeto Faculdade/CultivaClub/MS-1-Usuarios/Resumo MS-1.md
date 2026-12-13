# MS-1-Usuarios

Microsservico responsavel por autenticacao, gerenciamento de usuarios e controle de roles/planos.

## Repositorio
- [GitHub](https://github.com/Pcamargoz/MS-1-CULTIVACLUB)

## Responsabilidades
- Cadastro e autenticacao de usuarios
- Gerenciamento de perfis e roles
- Publicacao de eventos via RabbitMQ (`usuario.criado`, `usuario.roleAtualizada`, `usuario.deletado`)

## Endpoints (estado atual)

| Metodo | Path | Descricao | Status |
|--------|------|-----------|--------|
| POST | `/cadastro` | Criar usuario | Implementado |
| GET | `/cadastro` | Listar todos | Implementado (sem filtro) |
| GET | `/cadastro/{id}` | Buscar por ID | Implementado |
| PUT | `/cadastro/{id}` | Atualizar usuario | Implementado |
| PATCH | `/cadastro/{id}/role` | Atualizar role do usuario | Implementado |
| DELETE | `/cadastro/{id}` | Deletar usuario | Implementado |
| POST | `/login` | Autenticar e retornar token | Implementado (token UUID, nao JWT) |

## Entidades

### Usuario
| Campo | Tipo | Restricoes |
|-------|------|------------|
| id | UUID | PK, auto-gerado |
| login | String(50) | NOT NULL, UNIQUE |
| email | String(100) | NOT NULL, UNIQUE |
| senha | String(255) | NOT NULL, BCrypt strength 11 |
| nome | String(150) | nullable |
| role | ROLES | NOT NULL, `@Enumerated(STRING)`, default `ROLES.Usuario` |
| dataCadastro | LocalDateTime | `@CreatedDate`, nao atualizavel |
| dataAtualizacao | LocalDateTime | `@LastModifiedDate` |

### Enum ROLES
```java
ADMIN, Usuario, UsuarioPro
```
> **Atencao:** Convencao inconsistente (UPPER_CASE vs PascalCase). O MS-2 compara com a string `"USUARIOPRO"` no `validatorPRO` — incompatibilidade silenciosa que precisa ser resolvida ao integrar autorizacao por role.

## DTOs

| DTO | Campos | Uso |
|-----|--------|-----|
| `UsuarioDTO` | `nome`, `login`, `senha`, `email` (todos `@NotBlank`, email `@Email`) | Entrada para POST/PUT /cadastro |
| `ResultadoPesquisaDeUsuarioDTO` | `id`, `login`, `email`, `nome`, `dataCadastro`, `roles` | Saida de todos os endpoints de cadastro |
| `LoginDTO` | `login`, `senha` (ambos `@NotBlank`) | Entrada para POST /login |
| `LoginRespostaDTO` | `id`, `login`, `email`, `nome`, `role`, `token` | Saida de POST /login |
| `AtualizarRoleDTO` | `role` (ROLES) | Entrada para PATCH /cadastro/{id}/role |
| `ErroCampoDTO` | `mensagem`, `campo` | Componente de erro de validacao |
| `ErroRespostaDTO` | `status`, `mensagem`, `erros` | Envelope de erro padrao |

## Seguranca

- CSRF desabilitado, sessao STATELESS
- `POST /cadastro` e `POST /cadastro/`: public
- `/actuator/**`: public
- Todos os demais: `anyRequest().permitAll()` — **sem autenticacao real aplicada**
- Token retornado pelo `/login` e `UUID.randomUUID()` — **nao e JWT**, nao e validado em nenhum filtro

## Validacoes

`ValidatorUsuario` verifica duplicidade de `login` e `email` antes de salvar/atualizar. Lanca `RegistroDuplicado` para cada caso. Ignora o proprio `id` do registro em atualizacoes (nao bloqueia atualizar o proprio login/email).

## Tratamento de Erros

`GlobalExceptionHandler` (`@RestControllerAdvice`) com handlers:
- `RegistroDuplicado` → 409 Conflict
- `RecursoNaoEncontrado` → 404 Not Found
- `OperacaoNaoPermitida` → 403 Forbidden
- `MethodArgumentNotValidException` → 422 Unprocessable Entity (lista de `ErroCampoDTO`)

> **Pendencia:** `DataIntegrityViolationException` nao capturada — violacao de UNIQUE por race condition resulta em 500.

## Mensageria RabbitMQ

Exchange: `usuario.exchange` (TopicExchange, duravel)

| Evento | Routing Key | Fila | Payload | Quando |
|--------|-------------|------|---------|--------|
| usuario.criado | `usuario.criado` | `usuario.criado` | `{userId, login, role}` | Apos `salvar` |
| usuario.roleAtualizada | `usuario.roleAtualizada` | `usuario-role-atualizada` | `{userId, login, role}` | Apos `atualizarRole` |
| usuario.deletado | `usuario.deletado` | `usuario.deletado` | `{userId}` | Apos `deletar` |

## Repository

`UsuarioRepository extends JpaRepository<Usuario, UUID>` com:
- `findByLogin(String login)`
- `findByEmail(String email)`

## Infraestrutura

- `@EnableJpaAuditing` presente
- Datasource via env vars: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` (SSL obrigatorio, Hikari max 5 conexoes)
- RabbitMQ via env vars: `RABBITMQ_HOST`, `RABBITMQ_PORT`, `RABBITMQ_USERNAME`, `RABBITMQ_PASSWORD`, `RABBITMQ_VHOST` (SSL)
- DDL: `${DDL_AUTO:update}` (default update)
- CORS configurado em `CorsConfig`

## Checklist de Pendencias

### Sem bloqueadores de compilacao ou startup conhecidos.

### Alta prioridade

- [ ] **Substituir token UUID por JWT real**
  O `/login` retorna `UUID.randomUUID()`. Nao ha filtro que valide esse token. Implementar JWT com `OncePerRequestFilter`.

- [ ] **Proteger endpoints com autenticacao real**
  `anyRequest().permitAll()` — todos abertos. Restringir: `DELETE` e `PATCH /role` a `ADMIN`, `GET` listagem a `ADMIN`.

- [ ] **Padronizar enum `ROLES`**
  `Usuario` e `UsuarioPro` em PascalCase — alinhar para `USUARIO` e `USUARIO_PRO` e sincronizar com MS-2.

- [ ] **Capturar `DataIntegrityViolationException` no `GlobalExceptionHandler`**
  Race condition em cadastro simultâneo pode causar 500 em vez de 409.

### Media prioridade

- [ ] Busca com filtros via Specs no `GET /cadastro` (por `login`, `email`, `role`)
- [ ] Escrever testes unitarios para `UsuarioService` e `ValidatorUsuario`

### Itens resolvidos
- [x] TYPO `emai` -> `email` no `UsuarioMapper`
- [x] `@EnableJpaAuditing` adicionado em `Ms1UsuariosApplication`
- [x] Datasource configurado via env vars com SSL
- [x] `GlobalExceptionHandler` implementado com 4 handlers
- [x] Campo `role` adicionado na entidade `Usuario`
- [x] Publishers `publicarUsuarioDeletado` e `publicarRoleAtualizada` implementados
- [x] `LoginController` implementado com `POST /login`
- [x] Double-submit no frontend corrigido com `useRef` guard
- [x] `@RequestMapping` duplo removido do `UsuarioController`

---
*Ultima atualizacao: 2026-04-14 — Releitura completa do codigo pelo code-reviewer (ciclo 3)*
