# Migracao para Monolito — Design

> Decisao tomada em 2026-04-16. Unificar Gateway, MS-1 (Usuarios) e MS-2 (Objetos) em um unico projeto Spring Boot.
>
> **Status:** Primeira fase da implementacao concluida em 2026-04-18 — ver [[CultivaClub/Arquitetura/Estrutura do Monolito]] para o estado real do codigo (divergencias vs. design, pacotes implementados, o que ficou pendente).

## Motivacao

Simplificar a arquitetura do CultivaClub, eliminando a complexidade de 3 servicos separados + mensageria interna para um projeto de faculdade.

## Decisoes de Design

| Aspecto | Decisao |
|---------|---------|
| **Banco de dados** | 2 datasources separados (Supabase MS-1 + Supabase MS-2) |
| **RabbitMQ** | Infraestrutura mantida, comunicacao interna removida (chamadas diretas entre services) |
| **UsuarioRoleCache** | Eliminado — CardsService injeta UsuarioRepository diretamente |
| **JWT** | Implementar completo (geracao, validacao, filtro, protecao de endpoints) |
| **Endpoints** | Mantidos: `/cadastro/**`, `/login`, `/api/cards/**` |
| **Porta** | 8080 (substituicao direta do Gateway) |
| **Organizacao** | Pacotes por dominio (usuarios/, cards/) |

## Estrutura de Pacotes

```
com.cultivaclub.monolito/
├── CultivaClubApplication.java
├── usuarios/
│   ├── controller/   (UsuarioController, LoginController)
│   ├── service/      (UsuarioService)
│   ├── model/        (Usuario, ROLES)
│   ├── repository/   (UsuarioRepository)
│   ├── dto/          (UsuarioDTO, LoginDTO, LoginRespostaDTO, etc.)
│   ├── mapper/       (UsuarioMapper)
│   └── validator/    (ValidatorUsuario)
├── cards/
│   ├── controller/   (CardsController)
│   ├── service/      (CardsService)
│   ├── model/        (Cards, Tarefas, TIPO_ALIMENTOS)
│   ├── repository/   (CardsRepository, TarefasRepository, specs/)
│   ├── dto/          (CardDTO, CardRespostaDTO, TarefaDTO, etc.)
│   ├── mapper/       (CardMapper)
│   └── validator/    (ValidatorPRO)
├── config/
│   ├── SecurityConfiguration.java
│   ├── JwtService.java
│   ├── JwtAuthenticationFilter.java
│   ├── CorsConfig.java
│   ├── UsuariosDataSourceConfig.java
│   ├── CardsDataSourceConfig.java
│   └── RabbitMQConfig.java
└── common/
    ├── exception/
    └── dto/
```

## Arquitetura

```
Frontend (Next.js) → :8080
    │
CultivaClub Monolito (Spring Boot)
    ├── modulo usuarios/  (ex-MS-1)
    ├── modulo cards/     (ex-MS-2)
    ├── config/           (security, JWT, CORS, dual datasource, RabbitMQ)
    └── common/           (exceptions, DTOs de erro)
    │
    ├── Datasource 1 (Supabase) → DB do MS-1 (tabela Usuario)
    └── Datasource 2 (Supabase) → DB do MS-2 (tabelas Cards, Tarefas)
```

## JWT Design

- **Login** (POST /login): valida credenciais → gera JWT com userId, login, role → retorna token
- **Filtro**: JwtAuthenticationFilter intercepta requests, extrai token do header Authorization: Bearer, valida, popula SecurityContext
- **Endpoints publicos**: POST /cadastro, POST /login, /actuator/**
- **Endpoints protegidos**: todos os outros requerem JWT valido
- **Secret**: via variavel de ambiente JWT_SECRET

## O que foi removido

- Gateway inteiro (proxy, rotas)
- UsuarioRoleCache (entidade + repository)
- UsuarioEventListener no MS-2
- UsuarioEventPublisher no MS-1
- Filas e bindings internos (usuario.criado, usuario.deletado, roleAtualizada)
- gateway.exchange (sem proposito)

## Servicos anteriores (referencia)

| Servico | Repo | Status |
|---------|------|--------|
| MS-1-Usuarios | [GitHub](https://github.com/Pcamargoz/MS-1-CULTIVACLUB) | Substituido pelo monolito |
| MS-2-Objetos | [GitHub](https://github.com/Pcamargoz/MS-2-CULTIVACLUB) | Substituido pelo monolito |
| Gateway | [GitHub](https://github.com/Pcamargoz/Gateway-CultivaClub) | Substituido pelo monolito |

---
*Criado em: 2026-04-16 — Decisao de design aprovada durante sessao de brainstorming*
*Atualizado em: 2026-04-18 — Adicionado link para [[CultivaClub/Arquitetura/Estrutura do Monolito]] com o estado real do codigo apos a primeira fase da migracao*
