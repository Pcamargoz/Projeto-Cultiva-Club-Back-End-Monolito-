# CultivaClub — Documentacao Tecnica

Documentacao tecnica mantida pelo agente **code-reviewer** do time CultivaClub.
Atualizada apos revisoes de codigo e mudancas significativas no projeto.

---

## Arquitetura
- [[CultivaClub/Arquitetura/Visao Geral da Arquitetura]] — Stack, microsservicos, comunicacao entre componentes
- [[CultivaClub/Arquitetura/Proposta e Jornada do Usuario]] — Visao do produto, jornada do usuario
- [[CultivaClub/Arquitetura/Sistema de Roles e Planos]] — Logica de roles USUARIO/USUARIOPRO
- [[CultivaClub/Arquitetura/_Excalidraw/Arquitetura Projeto Faculdade]] — Diagrama geral (Excalidraw)
- [[CultivaClub/Arquitetura/_Excalidraw/Arquitetura de roles]] — Diagrama de roles (Excalidraw)
- [[CultivaClub/Arquitetura/Migracao para Monolito]] — Decisao e design da migracao de microsservicos para monolito (2026-04-16)
- [[CultivaClub/Arquitetura/Estrutura do Monolito]] — Estado real do codigo apos a 1a fase da migracao (2026-04-18) — pacotes, divergencias vs. design, pendencias
- [[CultivaClub/Arquitetura/Fluxo Multi-Database]] — Como o monolito consome duas databases separadas (usuarios, objetos) dentro do mesmo projeto Supabase (2026-04-18)

## MS-1-Usuarios
- [[CultivaClub/MS-1-Usuarios/Resumo MS-1]] — Endpoints, entidades, checklist de pendencias

## MS-2-Objetos
- [[CultivaClub/MS-2-Objetos/Resumo MS-2]] — Endpoints, entidades, notas de design, checklist de pendencias

## Gateway
- [[CultivaClub/Gateway/Resumo Gateway]] — Rotas, configuracao, seguranca

## Banco de Dados
- [[CultivaClub/Banco de Dados/Schema Geral]] — Tabelas, relacionamentos, Supabase config

## RabbitMQ
- [[CultivaClub/RabbitMQ/Fluxos de Mensageria]] — Exchanges, filas, bindings, status de integracao

## Pendencias
- [[CultivaClub/Pendencias/TODO - CultivaClub]] — Lista completa de pendencias por area (MS-1, MS-2, Gateway, Frontend) com prioridade

## Changelog
- [[CultivaClub/Changelog/Log de Mudancas]] — Registro cronologico de implementacoes e decisoes
