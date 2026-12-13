# Estrutura do Monolito — Implementacao

> Nota de implementacao do monolito `Projeto-CultivaClub-Monolito`.
> Acompanha o design em [[CultivaClub/Arquitetura/Migracao para Monolito]] (2026-04-16).
> Atualizada em 2026-04-18 apos consolidacao de MS-1, MS-2 e Gateway em um unico projeto Spring Boot.

---

## Estado atual

Primeira fase da migracao concluida: **toda a base de codigo de [[CultivaClub/MS-1-Usuarios/Resumo MS-1|MS-1]] e [[CultivaClub/MS-2-Objetos/Resumo MS-2|MS-2]] foi adaptada e reorganizada num unico projeto Spring Boot**, sem conexao com banco de dados e sem mensageria.

A aplicacao compila e sobe sem precisar de Postgres — `DataSourceAutoConfiguration` e `HibernateJpaAutoConfiguration` estao excluidas no `application.yaml`. JPA, entidades, repositorios e `@EnableJpaAuditing` seguem no projeto, prontos para quando o banco for plugado.

| Frente | Status |
|--------|--------|
| Consolidacao de codigo (MS-1 + MS-2 + Gateway) | Concluido |
| Organizacao em pacotes por dominio | Concluido |
| Remocao de RabbitMQ / `UsuarioEventPublisher` / `UsuarioEventListener` | Concluido |
| Remocao de `UsuarioRoleCache` | Concluido |
| `ValidadorCardsPro` usando `UsuarioService` direto | Concluido |
| Conexao com Postgres (Supabase) | Pendente |
| JWT real (hoje `/login` devolve UUID placeholder) | Pendente |
| Protecao dos endpoints por role | Pendente |
| Testes de integracao | Pendente |

---

## Divergencias vs. design original

O design em [[CultivaClub/Arquitetura/Migracao para Monolito]] previa varias coisas que ficaram para a proxima fase ou foram ajustadas durante a implementacao.

| Aspecto | Design (2026-04-16) | Implementado (2026-04-18) |
|---------|---------------------|---------------------------|
| **Banco de dados** | 2 datasources separados (dual Supabase) | Nenhum datasource — autoconfigure excluida |
| **JWT** | Implementacao completa (geracao, filtro, protecao) | Placeholder (UUID no `LoginController`, dependencias `jjwt-*` no `pom.xml`) |
| **RabbitMQ** | Infraestrutura mantida, comunicacao interna removida | Starter `spring-boot-starter-amqp` removido do `pom.xml` |
| **Modulo ex-MS-2** | `cards/` | `objetos/` (o nome do dominio no projeto original era "Objetos") |
| **Camadas por pacote** | `controller/`, `service/`, `model/`, ... | `web/`, `service/`, `domain/`, `repository/`, `validator/` |
| **Validador Pro** | `ValidatorPRO` | Renomeado para `ValidadorCardsPro` (nomenclatura PT-BR consistente) |
| **Endpoints publicos** | `/cadastro`, `/login`, `/actuator/**` | Idem + `/api/cards/**` liberado provisoriamente ate o JWT entrar |

Nenhuma dessas mudancas invalida o design — sao decisoes de execucao para manter o projeto compilando enquanto o banco nao esta plugado.

---

## Estrutura de pacotes (real)

```
com.cultivaclub.monolito
|
|-- CultivaClubApplication.java         (entry point Spring Boot)
|
|-- common/                             (cross-cutting)
|   |-- config/
|   |   |-- CorsConfig.java             (unificado de MS-1 + Gateway)
|   |   `-- SecurityConfiguration.java  (unificado de MS-1 + MS-2)
|   |-- exception/
|   |   |-- OperacaoNaoPermitida.java
|   |   |-- RecursoNaoEncontrado.java
|   |   `-- RegistroDuplicado.java
|   `-- web/
|       |-- GlobalExceptionHandler.java
|       `-- dto/
|           |-- ErroCampoDTO.java
|           `-- ErroRespostaDTO.java
|
|-- usuarios/                           (dominio ex-MS-1)
|   |-- domain/
|   |   |-- Usuario.java
|   |   `-- ROLES.java
|   |-- repository/
|   |   `-- UsuarioRepository.java
|   |-- service/
|   |   `-- UsuarioService.java         (expoe isUsuarioPro(UUID))
|   |-- validator/
|   |   `-- ValidatorUsuario.java
|   `-- web/
|       |-- UsuarioController.java      (/cadastro)
|       |-- LoginController.java        (/login)
|       |-- dto/                        (UsuarioDTO, LoginDTO, ...)
|       `-- mapper/
|           `-- UsuarioMapper.java
|
`-- objetos/                            (dominio ex-MS-2)
    |-- domain/
    |   |-- Cards.java
    |   |-- Tarefas.java
    |   `-- TIPO_ALIMENTOS.java
    |-- repository/
    |   |-- CardsRepository.java
    |   |-- TarefasRepository.java
    |   `-- spec/
    |       `-- CardsSpec.java
    |-- service/
    |   `-- CardsService.java
    |-- validator/
    |   `-- ValidadorCardsPro.java      (ex: validatorPRO)
    `-- web/
        |-- CardsController.java        (/api/cards)
        |-- dto/
        `-- mapper/
            `-- CardMapper.java
```

Camadas dentro de cada dominio seguem o mesmo padrao: `domain -> repository -> service -> validator -> web (controller + dto + mapper)`. Nada cruza entre `usuarios/` e `objetos/` por repositorio — a comunicacao entre os dominios passa exclusivamente pelo **`UsuarioService`**.

---

## Principais decisoes de arquitetura

**Separacao por dominio.** Dois modulos principais (`usuarios` e `objetos`) espelham os [[CultivaClub/MS-1-Usuarios/Resumo MS-1|microsservicos originais]], mas convivem num unico deploy. Regra: zero vazamento entre dominios; `objetos` nunca enxerga `UsuarioRepository` diretamente.

**Common para cross-cutting.** Exceptions de negocio, DTOs de erro, `GlobalExceptionHandler`, `CorsConfig` e `SecurityConfiguration` ficam em `common/`, eliminando a duplicacao que existia entre MS-1 e MS-2.

**Sem mensageria.** `UsuarioEventPublisher`, `UsuarioEventListener`, filas RabbitMQ e a tabela `UsuarioRoleCache` foram removidos. Eles so existiam para comunicar MS-1 e MS-2 atraves de broker. No monolito, o `ValidadorCardsPro` consulta o `UsuarioService` **via chamada de metodo** para checar se o usuario e Pro:

```java
@Component
@RequiredArgsConstructor
public class ValidadorCardsPro {
    private static final int LIMITE_CARDS_USUARIO = 5;
    private final UsuarioService usuarioService;
    private final CardsRepository cardsRepository;

    public boolean isUsuarioPro(UUID userId) {
        return usuarioService.isUsuarioPro(userId);
    }

    public void validarLimiteCards(UUID userId) {
        if (isUsuarioPro(userId)) return;
        if (cardsRepository.countByIdUsuario(userId) >= LIMITE_CARDS_USUARIO) {
            throw new OperacaoNaoPermitida("Limite de " + LIMITE_CARDS_USUARIO + " cards atingido...");
        }
    }
}
```

**Sem gateway.** As rotas `/cadastro`, `/login` e `/api/cards` passam a ser servidas pela propria aplicacao na porta 8080. CORS e configurado diretamente contra o frontend via `app.cors.frontend-url`.

**JPA dormente.** Entidades, repositorios e `@EnableJpaAuditing` continuam no projeto, prontos para quando o Postgres for plugado. Enquanto isso, `DataSourceAutoConfiguration` e `HibernateJpaAutoConfiguration` estao excluidas no `application.yaml`.

**Nomenclatura PT-BR.** Pacotes e classes seguem o idioma do dominio (`usuarios`, `objetos`, `ValidadorCardsPro`, `Usuario`, `Cards`, `Tarefas`). Evita mistura EN/PT que existia antes.

---

## Endpoints

Herdados sem mudanca de contrato.

### Usuarios (ex-MS-1)

| Metodo | Rota | Descricao |
|--------|------|-----------|
| POST | `/cadastro` | Criar usuario |
| GET | `/cadastro` | Listar usuarios |
| GET | `/cadastro/{id}` | Buscar por id |
| PUT | `/cadastro/{id}` | Atualizar usuario |
| PATCH | `/cadastro/{id}/role` | Atualizar role |
| DELETE | `/cadastro/{id}` | Remover usuario |
| POST | `/login` | Autenticar (retorna UUID placeholder por enquanto) |

### Objetos (ex-MS-2)

| Metodo | Rota | Descricao |
|--------|------|-----------|
| POST | `/api/cards` | Criar card |
| GET | `/api/cards` | Pesquisar paginado |
| GET | `/api/cards/{id}` | Buscar por id |
| PUT | `/api/cards/{id}` | Atualizar card |
| DELETE | `/api/cards/{id}` | Remover card |
| POST | `/api/cards/{cardId}/tarefas` | Criar tarefa |
| PUT | `/api/cards/{cardId}/tarefas/{tarefaId}` | Atualizar tarefa |
| DELETE | `/api/cards/{cardId}/tarefas/{tarefaId}` | Remover tarefa |
| PATCH | `/api/cards/{cardId}/tarefas/{tarefaId}/concluir` | Alternar conclusao |
| GET | `/api/cards/tarefas/calendario` | Tarefas por data |

---

## Dependencias relevantes (`pom.xml`)

- `spring-boot-starter-parent` **4.0.5**, Java 21
- `spring-boot-starter-webmvc`, `spring-boot-starter-data-jpa`, `spring-boot-starter-security`, `spring-boot-starter-validation`, `spring-boot-starter-actuator`
- `postgresql` (runtime) — pronto para quando o banco for plugado
- `jjwt-api`, `jjwt-impl`, `jjwt-jackson` **0.12.6** — ainda nao utilizadas em codigo
- `mapstruct` 1.6.3 + `lombok` + `lombok-mapstruct-binding`
- **Removido:** `spring-boot-starter-amqp` (RabbitMQ nao faz mais sentido no monolito)

---

## Configuracao (`application.yaml`)

```yaml
server:
  port: ${SERVER_PORT:8080}

spring:
  application:
    name: CultivaClub-Monolito
  autoconfigure:
    exclude:
      - org.springframework.boot.autoconfigure.jdbc.DataSourceAutoConfiguration
      - org.springframework.boot.autoconfigure.orm.jpa.HibernateJpaAutoConfiguration

app:
  jwt:
    secret: ${JWT_SECRET:changeme-dev-secret}
    expiration: ${JWT_EXPIRATION:86400000}
  cors:
    frontend-url: ${FRONTEND_URL:http://localhost:3000}
```

Para plugar o banco basta remover o bloco `spring.autoconfigure.exclude` e preencher `spring.datasource` com URL/usuario/senha do Supabase.

---

## O que foi removido

- `UsuarioEventPublisher` (MS-1) e `UsuarioEventListener` (MS-2)
- Tabela / entidade / repositorio `UsuarioRoleCache`
- `RabbitMQConfig` em ambos os lados
- Filas `usuario.criado`, `usuario.deletado`, `roleAtualizada` e `gateway.exchange`
- Dependencia `spring-boot-starter-amqp` no `pom.xml`
- Projeto `Gateway-CultivaClub` inteiro (rotas, CORS duplicada)

Todos substituidos pela chamada direta `UsuarioService.isUsuarioPro(UUID)`.

---

## Proximos passos

1. **Plugar Postgres** — remover `spring.autoconfigure.exclude` e adicionar as propriedades de `spring.datasource` (`url`, `username`, `password`, SSL para Supabase).
2. **JWT real** — substituir o token UUID devolvido pelo `LoginController` por JWT assinado (dependencias `jjwt-*` ja estao no `pom.xml`). Criar `JwtService` + `JwtAuthenticationFilter`.
3. **Proteger endpoints** — ajustar `SecurityConfiguration` para exigir token em `/api/cards/**` e restringir `DELETE /cadastro/{id}` a `ADMIN` assim que o JWT estiver em uso.
4. **Testes de integracao** — cobrir fluxo de criacao de usuario e de card com validacao de limite Pro (`ValidadorCardsPro`).
5. **Alinhar enum `ROLES`** — garantir que `ADMIN`, `Usuario`, `UsuarioPro` sao os unicos valores aceitos no banco (ver [[CultivaClub/Pendencias/TODO - CultivaClub]]).

---

## Referencias cruzadas

- [[CultivaClub/Arquitetura/Migracao para Monolito]] — design original (2026-04-16)
- [[CultivaClub/Arquitetura/Visao Geral da Arquitetura]] — stack geral
- [[CultivaClub/MS-1-Usuarios/Resumo MS-1]] — origem do modulo `usuarios/`
- [[CultivaClub/MS-2-Objetos/Resumo MS-2]] — origem do modulo `objetos/`
- [[CultivaClub/Pendencias/TODO - CultivaClub]] — pendencias por area
- [[CultivaClub/Changelog/Log de Mudancas]] — entrada de 2026-04-18

---
*Criado em: 2026-04-18 — Primeira fase da migracao para monolito concluida (codigo consolidado, sem banco, sem mensageria)*
