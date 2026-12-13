# TODO — CultivaClub

> Atualizado em 2026-04-14 pelo agente **code-reviewer** apos releitura do MS-1-Usuarios.
> Somente itens **ainda nao implementados** estao listados aqui.

---

## MS-1 — Usuarios

### Bloqueadores de compilacao / startup
- Nenhum bloqueador conhecido. Todos os itens anteriores foram corrigidos em 2026-04-14.

### Alta prioridade

- [ ] **Implementar autenticacao JWT**
  O `SecurityConfiguration` so tem `BCryptPasswordEncoder`. Nao ha filtro JWT, endpoint `/login`, nem geracao de token. O `UsuarioService` ja tem `obterPorLoginAndSenha` mas nenhum endpoint HTTP o expoe.
  - Criar `POST /login` que recebe `{ login, senha }` e retorna `{ token }`
  - Criar filtro JWT (`OncePerRequestFilter`) que valida o token em cada request
  - Configurar `SecurityFilterChain` com regras de acesso por role

- [ ] **Padronizar valores da enum `ROLES`**
  Valores atuais: `ADMIN`, `Usuario`, `UsuarioPro`. O MS-2 usa a string `"USUARIOPRO"` no `validatorPRO`. Alinhar os valores entre os dois microsservicos para evitar bugs silenciosos de autorizacao.

- [ ] **`GlobalExceptionHandler` nao captura `DataIntegrityViolationException`**
  Ja tem handlers para as exceptions customizadas (409, 404, 403, 422), mas se a constraint UNIQUE do banco for violada sem passar pelo validator (ex: race condition / double-submit), o JPA lanca `DataIntegrityViolationException` que resulta em 500 em vez de 409. Adicionar handler para essa exception.

### Media prioridade

- [ ] **Busca com filtros via Specs no `UsuarioController`**
  O `GET /cadastro` retorna todos sem filtro. Adicionar parametros de query (`login`, `email`, `role`) via `JpaSpecificationExecutor` para uso admin.

- [ ] **Proteger endpoints apos autenticacao configurada**
  `DELETE /cadastro/{id}` deve ser restrito a `ADMIN`. `GET /cadastro` (listagem) nao deve ser publico.

### Baixa prioridade

- [ ] **Escrever testes para `UsuarioService` e `UsuarioController`**
  So ha o teste de contexto (`Ms1UsuariosApplicationTests`). Adicionar testes unitarios para o service e testes de integracao para o controller.

### Itens resolvidos em 2026-04-14
- [x] TYPO `emai` -> `email` no `UsuarioMapper.java` corrigido
- [x] `@EnableJpaAuditing` adicionado em `Ms1UsuariosApplication`
- [x] Datasource configurado no `application.yaml` via variaveis de ambiente (SSL para Supabase)
- [x] `GlobalExceptionHandler` implementado com `@RestControllerAdvice` (handlers: 409, 404, 403, 422)
- [x] Campo `role` adicionado na entidade `Usuario` com `@Enumerated(EnumType.STRING)`, default `ROLES.Usuario`
- [x] `UsuarioMapper` atualizado para mapear `role`
- [x] Publisher `publicarUsuarioDeletado` implementado e chamado em `UsuarioService.deletar`
- [x] Publisher `publicarRoleAtualizada` implementado e chamado em `UsuarioService.atualizarRole`
- [x] Double-submit no formulario de cadastro corrigido com `useRef` guard no frontend
- [x] `@RequestMapping` duplo (`"/cadastro"` e `"/cadastro/"`) removido do `UsuarioController`
- [x] Predicados sobrepostos no Gateway `RoutesConfig` corrigidos

---

## MS-2 — Objetos (Cards e Dicas)

### Bloqueadores de compilacao / startup

- [ ] **`CardsRepository` sem generics** — `extends JpaRepository` sem `<Cards, UUID>`. Nao compila.

- [ ] **`CardsSpec` importa `javax.smartcardio.Card`** — deveria importar `com.example.MS_2.Objetos.models.Cards`. Todas as specs estao tipadas errado.

- [ ] **`DicasModels` sem `@Id`** — entidade com `@Entity` mas sem nenhum campo. Causa `AnnotationException` no startup.

- [ ] **`@EnableJpaAuditing` ausente em `Ms2ObjetosApplication`** — `@CreatedDate`/`@LastModifiedDate` nao funcionam.

- [ ] **Sem configuracao de datasource no `application.yaml`** — Nao ha `spring.datasource.url`, `spring.jpa.hibernate.ddl-auto`, etc.

- [ ] **`Cards.alimentos` sem `@Enumerated`** — JPA salva ordinal do enum em vez da string. Adicionar `@Enumerated(EnumType.STRING)`.

### Alta prioridade

- [ ] **Completar entidade `DicasModels`**
  O arquivo existe mas esta completamente vazio — sem campos, sem `@Id`. Adicionar:
  - `@Id @GeneratedValue(strategy = GenerationType.UUID) private UUID id`
  - `private String titulo`
  - `private String conteudo`
  - `@Enumerated(EnumType.STRING) private ALIMENTOS alimento`
  - `private String fonte`
  - `@CreatedDate private LocalDateTime dataCadastro`

- [ ] **CRUD completo de Cards — `CardsController` e `CardsService`**
  O controller esta vazio (apenas anotacao e comentario `// fazer crud`). O service tambem esta vazio. Implementar:
  - `POST /api/cards` — criar card (`alimentos`, `anotacoes`; `id_usuario` extraido do token JWT)
  - `GET /api/cards` — listar com filtros via `CardsSpec` (por `usuarioId`, `alimentos`, `anotacoes`, `dataCadastro`)
  - `GET /api/cards/{id}` — buscar por ID
  - `PUT /api/cards/{id}` — atualizar
  - `DELETE /api/cards/{id}` — deletar
  - Autorizacao: usuario so acessa/edita seus proprios cards

- [ ] **Preencher `CardDTO` e `ResultadoDePesquisaCardsDTO`**
  Ambos os records estao vazios com comentarios. Definir os campos de entrada e saida.

- [ ] **Implementar `CardMapper`**
  Interface vazia. Implementar conversao `Cards <-> CardDTO` e `Cards <-> ResultadoDePesquisaCardsDTO`.

- [ ] **Corrigir `CardsRepository`**
  `extends JpaRepository` sem generics `<Cards, UUID>` — nao compila. Corrigir e adicionar `JpaSpecificationExecutor<Cards>` para suportar as Specs.

- [ ] **CRUD de Dicas — `DicasController`, `DicasService`, `DicasRepository`**
  Nenhum desses existe. Apos completar `DicasModels`, criar:
  - `POST /api/dicas` — restrito a `ADMIN`
  - `GET /api/dicas` — listagem com filtro por `alimento`
  - `GET /api/dicas/{id}` — buscar por ID
  - `PUT /api/dicas/{id}` — restrito a `ADMIN`
  - `DELETE /api/dicas/{id}` — restrito a `ADMIN`
  - Criar `DicasRepository`, `DicasDTO`, `ResultadoPesquisaDicasDTO`, `DicasMapper`

- [ ] **Autorização por role via `UsuarioRoleCache`**
  O cache e populado corretamente via RabbitMQ e o `validatorPRO` ja consulta a role, mas nenhum controller usa isso. Implementar:
  - Usuario autenticado so acessa/edita seus proprios cards (checar `id_usuario`)
  - Apenas `ADMIN` cria, edita e deleta Dicas
  - Definir com o time o que `UsuarioPRO` pode fazer a mais

- [ ] **Configurar `SecurityConfiguration` do MS-2**
  O arquivo e uma classe Java pura sem nenhuma anotacao. Adicionar `@Configuration`, `@EnableWebSecurity` e configurar `SecurityFilterChain` com filtro JWT.

### Media prioridade

- [ ] **Corrigir `CardsSpec` — import errado (`javax.smartcardio.Card`)**
  Importa `javax.smartcardio.Card` (API de smart card do Java SE) em vez de `com.example.MS_2.Objetos.models.Cards`. Todas as specs estao tipadas errado. Corrigir imports e generics de `Specification<Card>` para `Specification<Cards>`.

- [ ] **Corrigir spec `AlimentosLike`**
  O campo `alimentos` e um enum. Usar `cb.equal` em vez de `cb.like` para comparacao de enum.

- [ ] **Corrigir spec `dataLike`**
  `LocalDateTime` nao e comparavel com `cb.like`. Usar `cb.between` ou `cb.equal`.

- [ ] **Implementar listener para `usuario.deletado` no MS-2**
  Quando um usuario for deletado no MS-1, o `UsuarioRoleCache` correspondente deve ser removido. O MS-2 nao tem listener para essa fila ainda.

- [ ] **Completar `ValidatorPorDica`**
  Os metodos de validacao por tipo de alimento estao todos com blocos `if` vazios. Definir e implementar as regras de validacao para cada categoria de `ALIMENTOS`.

### Baixa prioridade

- [ ] **Publicar eventos `objeto.criado` e `objeto.deletado`**
  O `RabbitMQConfig` do MS-2 declara as filas, mas nenhum publisher existe. Implementar quando o CRUD de Cards estiver funcional.

- [ ] **Escrever testes para `validatorPRO` e `CardsService`**

---

## Gateway — CultivaClub

### Alta prioridade

- [ ] **Configurar roteamento HTTP para MS-1 e MS-2**
  O Gateway so tem `RabbitMQConfig`. Nao ha nenhuma rota HTTP configurada no `application.yaml`. Adicionar via `spring.cloud.gateway.routes` ou `RouteLocatorBuilder`:
  - `/cadastro/**` → MS-1
  - `/login` → MS-1
  - `/api/cards/**` → MS-2
  - `/api/dicas/**` → MS-2

- [ ] **Configurar CORS**
  O frontend (Next.js) faz requests para o Gateway. Sem CORS configurado, as chamadas sao bloqueadas pelo browser em producao.

- [ ] **Definir estrategia de JWT no Gateway**
  Decisao arquitetural: o Gateway deve validar o JWT e repassar claims (`userId`, `role`) como headers para os microsservicos, evitando que cada MS implemente seu proprio filtro.

### Media prioridade

- [ ] **Mover credenciais do RabbitMQ para variaveis de ambiente**
  As credenciais estao em texto plano no `application.yaml`. Usar `${RABBITMQ_PASSWORD}` e configurar via variavel de ambiente.
  - **Afeta tambem MS-1 e MS-2** com o mesmo problema.

- [ ] **Verificar dependencia `spring-cloud-starter-gateway` no `pom.xml`**
  Sem essa dependencia, o projeto nao funciona como gateway mesmo compilando.

- [ ] **Configurar rate limiting nos endpoints de autenticacao**
  Proteger `/login` e `/cadastro` contra brute force.

### Baixa prioridade

- [ ] **Renomear pacote interno de `Al_tacadao` para `CultivaClub`**
  O pacote `com.example.Gateway.Al_tacadao` e o nome da aplicacao `GatewayAlTacadaoApplication` ainda usam o nome antigo.

- [ ] **Definir proposito da fila `gateway.eventos` ou remover**
  A fila e declarada mas sem listener nem publisher.

---

## Frontend — Next.js

### Alta prioridade

- [ ] **Criar `middleware.ts` para protecao real de rotas**
  O `dashboard/page.tsx` so verifica se o cookie `session` existe, sem validar o JWT. Criar `src/middleware.ts` com validacao real do token quando o backend estiver pronto.

- [ ] **Implementar Dashboard com integracao real ao MS-2**
  Atualmente o dashboard tem apenas cards placeholder. Integrar com `GET /api/cards` para exibir e gerenciar os cards do usuario autenticado.

### Media prioridade

- [ ] **Criar pagina `/recuperar-senha`**
  O link "Esqueci minha senha" no login aponta para `/recuperar-senha`, mas a rota nao existe.

- [ ] **Conectar secao de Dicas da landing com `GET /api/dicas`**
  Quando o MS-2 tiver o endpoint de dicas funcional, integrar com o frontend.

- [ ] **Criar `.env.local.example`**
  Documentar a variavel `GATEWAY_URL` necessaria para rodar o projeto localmente.

### Baixa prioridade

- [ ] **Pagina de perfil do usuario**
  Criar `src/app/dashboard/perfil/page.tsx` integrada com `GET /cadastro/{id}` e `PUT /cadastro/{id}` do MS-1.

- [ ] **Tratamento automatico de 401 (token expirado)**
  Quando a API retornar 401, redirecionar para `/login`. Implementar wrapper de fetch ou interceptor.

---

## Infraestrutura / Geral

### Alta prioridade

- [ ] **Mover credenciais do RabbitMQ para variaveis de ambiente**
  As credenciais do CloudAMQP estao em texto plano nos `application.yaml` de MS-1, MS-2 e Gateway. Usar `${RABBITMQ_HOST}`, `${RABBITMQ_USERNAME}`, `${RABBITMQ_PASSWORD}` e configurar via `.env` ou secrets de deploy.

- [ ] **Criar `docker-compose.yml` para desenvolvimento local**
  Nao ha orquestracao local. Criar um compose que suba MS-1, MS-2, Gateway e o frontend juntos.

### Media prioridade

- [ ] **Documentar portas de cada servico**
  Sem documentacao das portas. O frontend assume `http://localhost:8080` por default — definir e documentar se e o Gateway ou acesso direto ao MS-1.

- [ ] **Criar scripts de migracao de banco (Flyway ou Liquibase)**
  As tabelas `Usuario`, `Cards`, `Dicas`, `usuario_role_cache` dependem do `ddl-auto` do Hibernate. Criar scripts SQL versionados para o Supabase.

---

*Ultima atualizacao: 2026-04-12 — Gerado pelo code-reviewer apos analise completa do codigo-fonte*
