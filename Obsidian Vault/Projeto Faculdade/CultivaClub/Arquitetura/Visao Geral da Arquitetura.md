# Visao Geral da Arquitetura

## Stack
- **Backend:** Spring Boot (Java) — Microsservicos
- **Gateway:** Spring Cloud Gateway
- **Banco de Dados:** Supabase (PostgreSQL) — project_ref: `unionjqhmxckdxmaugzd`
- **Broker:** RabbitMQ via CloudAMQP (host: `fuji.lmq.cloudamqp.com`, vhost: `pheejsso`)
- **Deploy microsservicos:** Railway
- **Deploy frontend:** Vercel (futuro)

## Repositorios
| Servico | Repositorio |
|---------|-------------|
| MS-1-Usuarios | [GitHub](https://github.com/Pcamargoz/MS-1-CULTIVACLUB) |
| MS-2-Objetos | [GitHub](https://github.com/Pcamargoz/MS-2-CULTIVACLUB) |
| Gateway | [GitHub](https://github.com/Pcamargoz/Gateway-CultivaClub) |

## Componentes
```
Frontend (futuro — Vercel)
    |
Gateway-CultivaClub
    |
    +--- MS-1-Usuarios (autenticacao, perfis, roles)
    |         |
    |         +--- publica eventos via RabbitMQ (ex: usuario.criado)
    |
    +--- MS-2-Objetos (catalogo, horta, cards)
    |         |
    |         +--- consome eventos do MS-1 via RabbitMQ
    |
Supabase (PostgreSQL — cada MS tem seu proprio database)
```

## Diagramas Excalidraw (notas originais)
- [[CultivaClub/Arquitetura/_Excalidraw/Arquitetura Projeto Faculdade]] — Diagrama geral dos componentes
- [[CultivaClub/Arquitetura/_Excalidraw/Arquitetura de roles]] — Diagrama do fluxo de roles por plano

## Pastas locais
- `C:\Users\pedro\OneDrive\Desktop\Projeto Faculdade\`

---
*Ultima atualizacao: 2026-04-11 — Migrado conteudo das notas antigas pelo code-reviewer*
