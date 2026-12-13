# Plano de Implementacao MS-2 — CultivaClub

## Conceito
Cards estilo Kanban para organizar cuidados diarios com plantas/alimentos. Cada card tem sua propria lista de tarefas. Calendario para visualizar tarefas por data.

## Entidade Cards (ja existe, sera corrigida)
| Campo | Tipo | Restricoes |
|-------|------|------------|
| id | UUID | PK, auto-gerado |
| titulo | VARCHAR(100) | NOT NULL |
| alimento | ENUM TIPO_ALIMENTOS | NOT NULL, `@Enumerated(STRING)` |
| id_usuario | UUID | NOT NULL — referencia logica ao MS-1 |
| anotacoes | VARCHAR(1000) | NOT NULL |
| tarefas | List\<Tarefas\> | `@OneToMany(cascade=ALL, orphanRemoval=true)` |
| dataCadastro | LocalDateTime | `@CreatedDate`, nao atualizavel |
| dataAtualizacao | LocalDateTime | `@LastModifiedDate` |

## Entidade Tarefas (sera implementada do zero)
| Campo | Tipo | Restricoes |
|-------|------|------------|
| id | UUID | PK, auto-gerado |
| titulo | VARCHAR(150) | NOT NULL |
| descricao | VARCHAR(500) | nullable |
| concluida | BOOLEAN | default false |
| dataLimite | LocalDateTime | nullable |
| card_id | UUID | FK para Cards — `@ManyToOne` |
| dataCadastro | LocalDateTime | `@CreatedDate`, nao atualizavel |
| dataAtualizacao | LocalDateTime | `@LastModifiedDate` |

## Regras de Negocio
- **Limite de cards:** Usuario com role `Usuario` = maximo 5 cards. Role `UsuarioPro` = sem limite.
- **Validacao via UsuarioRoleCache** — consulta o cache local (sincronizado via RabbitMQ) para verificar role.
- **Dicas de cuidado:** Responsabilidade do frontend. O backend fornece o enum TIPO_ALIMENTOS, o frontend mapeia dicas por tipo.

## Endpoints planejados (CardsController)

### Cards
| Metodo | Path | Descricao |
|--------|------|-----------|
| POST | `/api/cards` | Criar card (valida limite por role) |
| GET | `/api/cards` | Listar cards do usuario |
| GET | `/api/cards/{id}` | Buscar card por ID |
| PUT | `/api/cards/{id}` | Atualizar card |
| DELETE | `/api/cards/{id}` | Deletar card |

### Tarefas (sub-recurso de Cards)
| Metodo | Path | Descricao |
|--------|------|-----------|
| POST | `/api/cards/{id}/tarefas` | Criar tarefa no card |
| PUT | `/api/cards/{cardId}/tarefas/{tarefaId}` | Atualizar tarefa |
| DELETE | `/api/cards/{cardId}/tarefas/{tarefaId}` | Deletar tarefa |
| PATCH | `/api/cards/{cardId}/tarefas/{tarefaId}/concluir` | Marcar tarefa como concluida |

### Calendario
| Metodo | Path | Descricao |
|--------|------|-----------|
| GET | `/api/cards/tarefas/calendario?data=YYYY-MM-DD` | Buscar tarefas por data |

## Correcoes necessarias (bugs existentes)

1. **`Tarefas.java`** — adicionar `@Id`, campos completos (titulo, descricao, concluida, dataLimite, card_id)
2. **`Cards.tarefas`** — trocar `@Column` por `@OneToMany(cascade=ALL, orphanRemoval=true)`
3. **`CardsSpec.TituloLike`** — corrigir campo (busca em `"anotacoes"` em vez de `"titulo"`)
4. **`CardsSpec.dataLike`** — trocar `cb.like` por range query em `LocalDateTime`
5. **`SecurityConfiguration`** — implementar (`@Configuration`, `@EnableWebSecurity`, `SecurityFilterChain`)
6. **`GlobalExceptionHandler`** — implementar handlers para exceptions customizadas
7. **`CardsController` e `CardsService`** — implementar CRUD completo
8. **Listeners RabbitMQ** — adicionar listener para `usuario.roleAtualizada` e `usuario.deletado`
9. **Datasource** — adicionar SSL (`sslmode=require`)
10. **Dockerfile** — criar para deploy no Railway

## Status
- **Data:** 2026-04-15
- **Estado:** Em implementacao
- **Baseado em:** [[Ideia Estrutura MS-2]] (Excalidraw)
