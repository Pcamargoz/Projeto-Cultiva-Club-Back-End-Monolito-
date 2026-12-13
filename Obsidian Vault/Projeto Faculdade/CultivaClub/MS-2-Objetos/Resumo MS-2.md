# MS-2-Objetos

Microsservico responsavel pelo catalogo de culturas, gerenciamento da horta pessoal e cards.

## Repositorio
- [GitHub](https://github.com/Pcamargoz/MS-2-CULTIVACLUB)

## Responsabilidades
- Gerenciamento de cards de cultivo por usuario
- Cache de roles de usuario recebido via RabbitMQ do MS-1
- Validacao de roles (USUARIO vs UsuarioPRO) para controle de acesso futuro

## Endpoints (estado atual)

| Metodo | Path | Descricao | Status |
|--------|------|-----------|--------|
| * | `/api/cards/**` | CRUD de cards | VAZIO — controller e service sem implementacao |

> Nenhum endpoint funcional. O `CardsController` tem apenas as anotacoes e um comentario `// fazer crud`.

## Entidades

### Cards
| Campo | Tipo | Restricoes |
|-------|------|------------|
| id | UUID | PK, auto-gerado |
| alimentos | ALIMENTOS (enum) | NOT NULL, `@Enumerated(STRING)`, length=100 |
| id_usuario | UUID | NOT NULL, length=100 |
| anotacoes | String(1000) | NOT NULL |
| dataCadastro | LocalDateTime | `@CreatedDate`, nao atualizavel |
| dataAtualizacao | LocalDateTime | `@LastModifiedDate` |

### DicasModels
| Campo | Tipo | Restricoes |
|-------|------|------------|
| id | UUID | PK, auto-gerado |

> **Pendencia:** Entidade declarada com `@Entity` e `@Id`, mas sem nenhum campo util. Precisa de campos (`titulo`, `conteudo`, `alimento`, `fonte`, etc.) antes de ser usavel.

### UsuarioRoleCache
| Campo | Tipo | Restricoes |
|-------|------|------------|
| id | UUID | PK, auto-gerado |
| userId | UUID | NOT NULL |
| role | String(50) | NOT NULL |

Constraint UNIQUE em `(user_id, role)`. Populado pelo `UsuarioEventListener` ao receber evento `usuario.criado` do MS-1.

### Enum ALIMENTOS
```
FRUTAS, LEGUMES, VERDURAS, GRAOS_E_CEREAIS, TUBERCULOS,
PROTEINAS, LATICINIOS, BEBIDAS, CONDIMENTOS, DOCES_E_SOBREMESAS
```

## DTOs e Mapper

| Arquivo | Estado |
|---------|--------|
| `CardDTO` | Record vazio — sem campos definidos |
| `ResultadoDePesquisaCardsDTO` | Record vazio — sem campos definidos |
| `CardMapper` | Interface vazia — sem metodos de conversao |

## Seguranca

- `SecurityConfiguration`: classe Java pura **sem nenhuma anotacao** (`@Configuration`, `@EnableWebSecurity` ausentes) — nao e carregada pelo Spring. O MS-2 esta completamente desprotegido.

## Tratamento de Erros

- `GlobalExceptionHandler`: tem `@RestControllerAdvice` mas **sem nenhum `@ExceptionHandler`** — retorna 500 para qualquer exception nao tratada.
- Exceptions customizadas existem (`RegistroDuplicado`, `RecursoNaoEncontrado`, `OperacaoNaoPermitida`) mas nenhuma e capturada pelo handler.

## Mensageria RabbitMQ

### Consome (Listener)

| Evento | Fila | Acao |
|--------|------|------|
| usuario.criado (MS-1) | `ms2.usuario.criado` | Salva `UsuarioRoleCache(userId, role)` se nao existir |

O `UsuarioEventListener` funciona corretamente: valida campo `role`, evita duplicidade, loga erros.

### Publica (Exchange proprio)

Exchange: `objeto.exchange` (TopicExchange, duravel)
Filas declaradas: `objeto.criado`, `objeto.deletado`
**Nenhum publisher implementado** — filas existem mas nunca recebem mensagens.

> **Pendencia:** Nao ha listener para `usuario.deletado` — o `UsuarioRoleCache` nunca e limpo quando um usuario e deletado no MS-1.

## Validators

### `validatorPRO`
- Consulta `UsuarioRoleCacheRepository.existsByUserIdAndRole(userId, "USUARIOPRO")`
- Funcional, mas a string `"USUARIOPRO"` esta hardcoded — incompativel com a enum `ROLES.UsuarioPro` do MS-1 (nome diferente)
- Nenhum controller usa esse validator ainda

### `ValidatorPorDica`
- Estrutura criada: metodo `validar(Cards card)` com `if` para cada valor de `ALIMENTOS`
- Todos os blocos `if` estao **vazios** — nenhuma regra de validacao implementada
- Metodo auxiliar `DicasFrutas()` retorna `new String()` (placeholder)

## Repository

| Repository | Estado |
|------------|--------|
| `CardsRepository extends JpaRepository<Cards, UUID>, JpaSpecificationExecutor<Cards>` | Correto — compila, suporta Specs |
| `UsuarioRoleCacheRepository extends JpaRepository<UsuarioRoleCache, UUID>` | Correto — tem `existsByUserIdAndRole` |

### CardsSpec (bugs conhecidos)

| Spec | Problema |
|------|---------|
| `fornecedorIdEqual(UUID)` | Funcional — `cb.equal` correto |
| `AlimentosLike(ALIMENTOS)` | BUG: usa `cb.like` em campo enum — deve usar `cb.equal` |
| `anotacoesLike(String)` | Funcional — `cb.like` correto para String |
| `dataLike(LocalDateTime)` | BUG: usa `cb.like` em `LocalDateTime` — deve usar `cb.between` ou `cb.equal` |

## Infraestrutura

- `@EnableJpaAuditing` presente em `Ms2ObjetosApplication`
- Datasource via env vars: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD` (sem SSL configurado — diferente do MS-1)
- RabbitMQ via env vars: `RABBITMQ_HOST`, `RABBITMQ_PORT`, `RABBITMQ_USERNAME`, `RABBITMQ_PASSWORD`, `RABBITMQ_VHOST` (SSL)
- DDL: `${DDL_AUTO:validate}` (default validate — nao cria tabelas automaticamente)

## Checklist de Pendencias

### Sem bloqueadores de compilacao ou startup.

> Problemas anteriores ja corrigidos: `CardsRepository` agora tem generics corretos, `CardsSpec` agora importa `Cards` do pacote correto, `@EnableJpaAuditing` presente, datasource configurado, `Cards.alimentos` tem `@Enumerated(STRING)`.

### Alta prioridade

- [ ] **CRUD completo de Cards**
  `CardsController` e `CardsService` vazios. Implementar:
  - `POST /api/cards` — criar card (`alimentos`, `anotacoes`; `id_usuario` do token)
  - `GET /api/cards` — listar com filtros via `CardsSpec`
  - `GET /api/cards/{id}` — buscar por ID
  - `PUT /api/cards/{id}` — atualizar
  - `DELETE /api/cards/{id}` — deletar

- [ ] **Preencher `CardDTO` e `ResultadoDePesquisaCardsDTO`**
  Ambos records vazios. Definir campos de entrada e saida.

- [ ] **Implementar `CardMapper`**
  Interface vazia. Implementar conversao `Cards <-> CardDTO` e `Cards <-> ResultadoDePesquisaCardsDTO`.

- [ ] **Configurar `SecurityConfiguration`**
  Adicionar `@Configuration` e `@EnableWebSecurity`. Definir `SecurityFilterChain` — o MS-2 esta completamente desprotegido atualmente.

- [ ] **Implementar handlers no `GlobalExceptionHandler`**
  Tem `@RestControllerAdvice` mas sem nenhum `@ExceptionHandler`. Adicionar handlers para as exceptions customizadas.

- [ ] **Completar entidade `DicasModels` e criar CRUD de Dicas**
  Adicionar campos uteis a entidade. Criar `DicasRepository`, `DicasService`, `DicasController`.

- [ ] **Implementar listener para `usuario.deletado`**
  Ao deletar usuario no MS-1, o `UsuarioRoleCache` correspondente nao e removido. Criar listener para a fila `usuario.deletado`.

### Media prioridade

- [ ] **Corrigir spec `AlimentosLike`** — substituir `cb.like` por `cb.equal` para campo enum
- [ ] **Corrigir spec `dataLike`** — substituir `cb.like` por `cb.between` ou `cb.equal` para `LocalDateTime`
- [ ] **Completar `ValidatorPorDica`** — definir regras de validacao para cada categoria de `ALIMENTOS`
- [ ] **Sincronizar string de role do `validatorPRO` com enum do MS-1** — `"USUARIOPRO"` vs `ROLES.UsuarioPro`
- [ ] **Implementar publishers** para `objeto.criado` e `objeto.deletado` (filas declaradas, sem publisher)
- [ ] Renomear `validatorPRO` para `ValidatorPro` (convencao Java de nomenclatura de classes)

### Baixa prioridade

- [ ] Escrever testes para `validatorPRO`, `ValidatorPorDica` e `CardsService` (quando implementado)

### Itens resolvidos
- [x] `CardsRepository` com generics corretos `<Cards, UUID>` e `JpaSpecificationExecutor<Cards>`
- [x] `CardsSpec` com import correto de `Cards` (era `javax.smartcardio.Card`)
- [x] `@EnableJpaAuditing` adicionado em `Ms2ObjetosApplication`
- [x] Datasource configurado via env vars
- [x] `Cards.alimentos` com `@Enumerated(EnumType.STRING)`
- [x] `UsuarioEventListener` implementado e funcional para `usuario.criado`

## Decisoes Tecnicas
- Cache de roles no proprio MS-2 via `UsuarioRoleCache` — evita chamada HTTP ao MS-1 para verificar permissao
- `validatorPRO` consulta o cache localmente para verificar se usuario tem role PRO

---
*Ultima atualizacao: 2026-04-14 — Releitura completa do codigo pelo code-reviewer (ciclo 3)*
