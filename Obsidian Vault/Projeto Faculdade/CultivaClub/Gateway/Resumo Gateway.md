# Gateway-CultivaClub

API Gateway que roteia requisicoes para os microsservicos.

## Repositorio
- [GitHub](https://github.com/Pcamargoz/Gateway-CultivaClub)

## Responsabilidades
- Roteamento de requisicoes para MS-1 e MS-2
- Configuracao de CORS
- Potencial autenticacao/autorizacao centralizada

## Estado Atual

O Gateway e essencialmente um shell vazio:
- **Nenhuma rota HTTP configurada** — `application.yaml` so tem config de RabbitMQ
- **Nenhum CORS configurado**
- **Pacote ainda usa nome antigo:** `com.example.Gateway.Al_tacadao`
- **`RabbitMQConfig`** declara exchange `gateway.exchange` e fila `gateway.eventos` sem listener nem publisher
- **`spring.application.name`** e `Gateway-Al-tacadao` em vez de `Gateway-CultivaClub`

## Configuracao (`application.yaml`)

```yaml
spring:
  application:
    name: Gateway-Al-tacadao  # renomear para Gateway-CultivaClub
  rabbitmq:
    host: fuji.lmq.cloudamqp.com
    port: 5671
    # credenciais em texto plano — mover para env vars
```

> **Nenhuma configuracao de rotas existe.** Precisa de `spring.cloud.gateway.routes`.

## Checklist de Pendencias

### Alta prioridade

- [ ] **Configurar roteamento HTTP** via `spring.cloud.gateway.routes`:
  - `/cadastro/**` -> MS-1
  - `/login` -> MS-1
  - `/api/cards/**` -> MS-2
  - `/api/dicas/**` -> MS-2
- [ ] **Configurar CORS** para o frontend Next.js
- [ ] **Verificar dependencia `spring-cloud-starter-gateway`** no `pom.xml`
- [ ] **Definir estrategia de JWT no Gateway** — validar token e repassar claims como headers

### Media prioridade

- [ ] Mover credenciais do RabbitMQ para variaveis de ambiente
- [ ] Rate limiting nos endpoints de autenticacao

### Baixa prioridade

- [ ] Renomear pacote de `Al_tacadao` para `CultivaClub`
- [ ] Renomear `spring.application.name` para `Gateway-CultivaClub`
- [ ] Definir proposito da fila `gateway.eventos` ou remover

---
*Ultima atualizacao: 2026-04-12 — Revisao completa pelo code-reviewer (ciclo 2)*
