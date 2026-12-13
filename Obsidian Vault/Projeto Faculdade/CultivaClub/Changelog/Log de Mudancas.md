# Log de Mudancas — CultivaClub

Registro cronologico de implementacoes, decisoes e revisoes do projeto.

---

## 2026-04-18

### Ajuste final para deploy — multi-datasource no monolito
- **Agente:** assistente tecnico (Cowork)
- **Descricao:** Monolito passou a consumir **duas databases Supabase distintas** (usuarios e objetos) dentro do mesmo projeto. Preparacao final para deploy em producao.
- **Itens implementados:**
  - `application.yaml` reescrito: removido o `spring.autoconfigure.exclude` de DataSource/JPA, incluidos blocos `app.datasources.usuarios` e `app.datasources.objetos` com Hikari pool por DB, `spring.jpa.hibernate.ddl-auto: validate` em prod.
  - Nova classe `common/config/UsuariosDataSourceConfig` (DataSource `@Primary` + EMF + TransactionManager + `@EnableJpaRepositories` escopado em `usuarios.repository`).
  - Nova classe `common/config/ObjetosDataSourceConfig` (idem para `objetos.repository`).
  - Nova classe `common/config/JpaAuditingConfig` isolando `@EnableJpaAuditing` (fora do main para nao colidir com os dois EMFs).
  - `CorsConfig` passa a aceitar lista de origens separada por virgula em `FRONTEND_URL`.
  - `CultivaClubApplication` limpo — sem `@EnableJpaAuditing` (movido para a config dedicada).
  - Criado `.env.example` na raiz do monolito com todas as variaveis (DB_USUARIOS_*, DB_OBJETOS_*, JWT_*, ADMIN_*, FRONTEND_URL, JPA_DDL_AUTO, logs).
  - Criado `.env.example` no frontend documentando `GATEWAY_URL`.
  - `.gitignore` de ambos os projetos liberando o `.env.example`.
- **Notas atualizadas:**
  - Criada [[CultivaClub/Arquitetura/Fluxo Multi-Database]] — arquitetura, mapa pacote×DB, variaveis, health checks.
  - [[CultivaClub/Banco de Dados/Schema Geral]] reescrita refletindo as duas databases e o schema real pos-migracao.
  - [[CultivaClub/Pendencias/Deploy do Monolito]] atualizada com status.
  - [[CultivaClub/_INDEX|_INDEX]] com link para a nova nota de multi-DB.

---

### Primeira fase da migracao para monolito concluida
- **Agente:** assistente tecnico (Cowork)
- **Descricao:** Consolidacao de MS-1-Usuarios, MS-2-Objetos e Gateway-CultivaClub em um unico projeto Spring Boot `Projeto-CultivaClub-Monolito`. Nenhum banco de dados conectado nesta fase — foco exclusivo em reorganizar e adaptar o codigo existente.
- **Escopo:**
  - Codigo de MS-1 e MS-2 portado para os pacotes `com.cultivaclub.monolito.usuarios` e `com.cultivaclub.monolito.objetos`, organizado em camadas `domain / repository / service / validator / web (controller + dto + mapper)`.
  - Cross-cutting (CORS, Security, ExceptionHandler, DTOs de erro, exceptions de negocio) movido para `common/`.
  - `UsuarioEventPublisher`, `UsuarioEventListener`, `UsuarioRoleCache`, `RabbitMQConfig` e todas as filas (`usuario.criado`, `usuario.deletado`, `roleAtualizada`, `gateway.exchange`) **removidos**. A validacao de plano Pro passa a ser feita via chamada direta `UsuarioService.isUsuarioPro(UUID)` a partir do `ValidadorCardsPro` (ex-`validatorPRO`).
  - `spring-boot-starter-amqp` removido do `pom.xml`.
  - Gateway-CultivaClub descontinuado — as rotas `/cadastro`, `/login` e `/api/cards` sao servidas direto pelo monolito na porta 8080.
  - `application.yaml` com `spring.autoconfigure.exclude` para `DataSourceAutoConfiguration` e `HibernateJpaAutoConfiguration` — a app sobe sem Postgres. JPA, entidades e `@EnableJpaAuditing` continuam no projeto.
- **Divergencias vs. design (2026-04-16):**
  - Nada de JWT real ainda — `LoginController` retorna UUID placeholder. Dependencias `jjwt-*` presentes no `pom.xml` para a proxima fase.
  - Nada de dual datasource por enquanto — decidido postergar ate a conexao com o Supabase.
  - Modulo ex-MS-2 chamado `objetos/` (nao `cards/`) para casar com o nome do dominio original.
  - Validador renomeado para `ValidadorCardsPro` (nomenclatura PT-BR consistente).
- **Pendencias imediatas:** plugar Postgres, implementar JWT, proteger `/api/cards/**` e `DELETE /cadastro/{id}`, escrever testes de integracao para criacao de card + validacao de limite Pro.
- **Notas atualizadas:**
  - Criada [[CultivaClub/Arquitetura/Estrutura do Monolito]] com o estado real do codigo.
  - [[CultivaClub/Arquitetura/Migracao para Monolito]] anotada com status e link para a nova nota.
  - [[CultivaClub/_INDEX|_INDEX]] atualizado.

---

## 2026-04-14

### Fix de bloqueadores e bug de double-submit no cadastro — MS-1
- **Agente:** backend-developer (fix) / code-reviewer (validacao e documentacao)
- **Descricao:** Correcao de todos os bloqueadores de compilacao e startup do MS-1-Usuarios, mais fix do bug de double-submit no cadastro.
- **Itens corrigidos:**
  - `UsuarioMapper.java`: typo `emai` -> `email` na anotacao `@Mapping` corrigido
  - `Ms1UsuariosApplication.java`: adicionado `@EnableJpaAuditing` — `@CreatedDate`/`@LastModifiedDate` agora funcionam
  - `application.yaml`: datasource configurado via variaveis de ambiente (`DB_URL`, `DB_USERNAME`, `DB_PASSWORD`) com SSL para Supabase; credenciais RabbitMQ tambem via env vars — sem secrets hardcoded
  - `GlobalExceptionHandler.java`: implementado com `@RestControllerAdvice` — handlers para `RegistroDuplicado` (409), `RecursoNaoEncontrado` (404), `OperacaoNaoPermitida` (403), `MethodArgumentNotValidException` (422)
  - `Usuario.java`: campo `role` adicionado com `@Enumerated(EnumType.STRING)`, `nullable = false`, default `ROLES.Usuario`
  - `UsuarioMapper.java`: mapeamento de `role` -> `roles` adicionado no `toDTO`; `role` ignorado no `toEntity`
  - `UsuarioService.java`: `publicarUsuarioDeletado` implementado e chamado em `deletar`; `publicarRoleAtualizada` implementado e chamado em `atualizarRole`
- **Fix de double-submit no frontend:** Bug de duplo envio no formulario de cadastro corrigido com `useRef` guard no formulario — impede multiplos submits enquanto o request esta em andamento.
- **Fix: `@RequestMapping` duplo no `UsuarioController`** — havia duas anotacoes conflitantes (`"/cadastro"` e `"/cadastro/"`) que causavam ambiguidade de roteamento. Removida a duplicada.
- **Fix: predicados sobrepostos no Gateway `RoutesConfig`** — rotas com predicados conflitantes corrigidas para evitar que requests fossem roteados para o microsservico errado.
- **Novo endpoint documentado:** `PATCH /cadastro/{id}/role` — atualiza a role de um usuario (ja estava implementado, nao estava documentado no vault)
- **Notas atualizadas:** Resumo MS-1, TODO - CultivaClub (secao MS-1)

---

## 2026-04-12

### Revisao completa do backend (ciclo 2)
- **Agente:** code-reviewer
- **Descricao:** Releitura integral de todos os `.java` e `application.yaml` de MS-1, MS-2 e Gateway. Atualizado vault com endpoints, entidades, schema de banco e fluxos de mensageria detalhados. Corrigidos itens do checklist que estavam errados.
- **Novos bugs encontrados:**
  - MS-1: `UsuarioMapper.java:15` ainda tem typo `emai` (checklist anterior dizia corrigido, nao estava)
  - MS-1 e MS-2: `@EnableJpaAuditing` ausente em ambas as Application classes — auditing nao funciona
  - MS-1 e MS-2: `application.yaml` sem configuracao de datasource — apps nao conectam ao Supabase
  - MS-2: `DicasModels` com `@Entity` mas sem `@Id` — causa erro no startup
  - MS-2: `Cards.alimentos` sem `@Enumerated` — JPA salva ordinal em vez de string
  - MS-2: `Cards.id_usuario` com `@Column(length = 100)` em campo UUID (inconsistente)
- **Checklist corrigido:**
  - `ValidatorUsuario` ja tinha `@Component` — removido item falso-positivo do checklist
- **Notas atualizadas:** Resumo MS-1, Resumo MS-2, Resumo Gateway, Fluxos de Mensageria, Schema Geral, TODO

### Nota de pendencias criada no vault
- **Agente:** code-reviewer
- **Descricao:** Criada nota `Pendencias/TODO - CultivaClub.md` com analise completa do estado atual do codigo-fonte. Todos os itens foram verificados diretamente nos arquivos antes de listar — nada foi incluido se ja estava implementado.
- **Arquivos lidos:** todos os `.java` de MS-1 e MS-2, `application.yaml` dos tres servicos, `CardsController`, `CardsService`, `DicasModels`, `CardsSpec`, `CardsRepository`, `SecurityConfiguration` de ambos os MS, `RabbitMQConfig` de todos, route handlers e paginas do frontend Next.js.
- **Principais achados:**
  - MS-1: sem JWT, sem campo `role` na entidade, publisher `usuario.deletado` nao implementado
  - MS-2: `CardsController`/`CardsService` vazios, `DicasModels` sem campos, `CardsRepository` sem generics (nao compila), `CardsSpec` com import errado (`javax.smartcardio.Card`), `SecurityConfiguration` vazia
  - Gateway: sem nenhuma rota HTTP configurada, sem CORS
  - Frontend: dashboard so tem placeholders, sem `middleware.ts`
- **`_INDEX.md` atualizado** com link para a nova nota de pendencias.

### Revisao do frontend — paginas de login, cadastro e melhorias
- **Agente:** code-reviewer
- **Descricao:** Ciclo de revisao completo com o frontend-developer-3. Primeira revisao identificou 2 bloqueadores (rotas de API inexistentes, `/dashboard` ausente) e 8 pontos de melhoria. Segunda revisao confirmou todos os 10 pontos corrigidos. Codigo aprovado para merge.
- **Arquivos revisados:** `src/app/login/page.tsx`, `src/app/cadastro/page.tsx`, `src/app/dashboard/page.tsx`, `src/app/api/auth/login/route.ts`, `src/app/api/auth/cadastro/route.ts`, `src/app/api/auth/logout/route.ts`, `src/components/landing/Navbar.tsx`, `Hero.tsx`, `CTAFinal.tsx`, `Depoimentos.tsx`, `Calculadora.tsx`
- **Decisoes tecnicas aprovadas:**
  - Token JWT salvo em cookie `HttpOnly` via route handler server-side (nao exposto ao JS cliente)
  - `router.push` do `next/navigation` em vez de `window.location.href`
  - `Suspense` com `LoginFormSkeleton` para evitar layout shift
  - `role="alert"` nos feedbacks de erro, `role="status" aria-live="polite"` no feedback de sucesso
- **Pendencia de backend:** endpoint `/login` no MS-1 ainda nao implementado — route handler do Next.js retorna 503 ate o backend estar pronto. Quando o MS-1 tiver autenticacao, o `dashboard/page.tsx` devera migrar para validacao JWT via `middleware.ts`.

---

## 2026-04-11

### Migracao e reorganizacao do vault
- **Agente:** code-reviewer
- **Descricao:** Migradas 8 notas antigas das pastas `00-04` para dentro da estrutura `CultivaClub/`. Conteudo mesclado sem duplicacao. Excalidraw files preservados em `_Excalidraw/`. Pastas antigas arquivadas em `_Arquivo/`. Senha em texto plano removida da nota de infraestrutura.
- **Notas migradas:**
  - `Ideia do Projeto` -> `Arquitetura/Proposta e Jornada do Usuario`
  - `Pensamento do plano pro` -> `Arquitetura/Sistema de Roles e Planos`
  - `Arquitetura Projeto Faculdade` -> `Arquitetura/_Excalidraw/` (copia)
  - `Arquitetura de roles` -> `Arquitetura/_Excalidraw/` (copia)
  - `Sobre o MS-2 Objetos` -> mesclado em `MS-2-Objetos/Resumo MS-2`
  - `Ferramentas que vamos usar` -> mesclado em `Banco de Dados/Schema Geral` e `RabbitMQ/`
  - `Conexao de brokers entre api` -> mesclado em `RabbitMQ/Fluxos de Mensageria`
  - `Terminar MS-1` -> mesclado em `MS-1-Usuarios/Resumo MS-1`
  - `Terminar MS-2` -> mesclado em `MS-2-Objetos/Resumo MS-2`

### Estrutura do Vault criada
- **Agente:** code-reviewer
- **Descricao:** Criada estrutura base de documentacao tecnica no Obsidian vault com pastas para Arquitetura, MS-1, MS-2, Gateway, Banco de Dados, RabbitMQ e Changelog.
- **Motivo:** Organizar documentacao tecnica do projeto para facilitar rastreabilidade de decisoes e mudancas.
