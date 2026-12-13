# Fluxos de Mensageria — RabbitMQ

## Provedor
- **CloudAMQP**
- Host: `fuji.lmq.cloudamqp.com`
- VHost: `pheejsso`
- Instancia: `CultivaClub`

## Status da Integracao

- Instancia ja criada e configurada dentro do MS-1, MS-2 e Gateway do projeto CultivaClub
- Conexao SSL na porta 5671
- **Credenciais em texto plano** nos tres `application.yaml` — mover para env vars

## Exchanges

| Exchange | Tipo | Declarado em | Durable |
|----------|------|-------------|---------|
| `usuario.exchange` | Topic | MS-1, MS-2 | Sim |
| `objeto.exchange` | Topic | MS-2 | Sim |
| `gateway.exchange` | Topic | Gateway | Sim |

## Filas

| Fila | Declarado em | Listener | Status |
|------|-------------|----------|--------|
| `usuario.criado` | MS-1 | Nenhum no MS-1 | Declarada (binding com `usuario.exchange`) |
| `usuario.deletado` | MS-1 | Nenhum | Declarada, sem publisher nem consumer |
| `ms2.usuario.criado` | MS-2 | `UsuarioEventListener` | FUNCIONAL — consome eventos de `usuario.exchange` |
| `objeto.criado` | MS-2 | Nenhum | Declarada, sem publisher |
| `objeto.deletado` | MS-2 | Nenhum | Declarada, sem publisher |
| `gateway.eventos` | Gateway | Nenhum | Declarada, sem uso |

## Fluxos Implementados

### usuario.criado (FUNCIONAL)
```
MS-1 UsuarioService.salvar()
  -> UsuarioEventPublisher.publicarUsuarioCriado()
  -> usuario.exchange (routing key: usuario.criado)
  -> ms2.usuario.criado (fila do MS-2)
  -> MS-2 UsuarioEventListener.onUsuarioCriado()
  -> Salva UsuarioRoleCache(userId, role)
```

**Payload:**
```json
{ "userId": "uuid", "login": "string", "role": "USER" }
```
> **Problema:** o campo `role` e hardcoded como `"USER"` no publisher. Deveria ler da entidade.

## Fluxos Pendentes

### usuario.deletado
Fila declarada no MS-1 mas sem publisher. MS-2 nao tem listener. Quando implementado, deve limpar o `UsuarioRoleCache`.

### usuario.upgradePro
Nao existe em nenhum servico. Necessario para atualizar o cache de role no MS-2 quando o usuario assinar o plano PRO.

### objeto.criado / objeto.deletado
Filas declaradas no MS-2 mas sem publisher nem consumer.

### gateway.eventos
Fila declarada no Gateway sem proposito definido.

---
*Ultima atualizacao: 2026-04-12 — Revisao completa pelo code-reviewer (ciclo 2)*
