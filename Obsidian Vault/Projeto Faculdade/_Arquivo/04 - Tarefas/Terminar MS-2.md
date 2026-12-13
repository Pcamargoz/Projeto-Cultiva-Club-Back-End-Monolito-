MS-2 em andamento — verificar o código e a arquitetura para saber o que está faltando.

## Checklist de pendências

### Arquitetura e escopo (definir antes de codar)

- [ ] **Escopo do modelo `Cards.java`** — classe completamente vazia, definir os campos:
  - `id` (UUID)
  - `titulo` (nome do card, ex: "Como plantar tomate")
  - `descricao` (texto de instrução)
  - `categoriaAlimento` (usar o enum `ALIMENTOS`)
  - `tempoDeCrescimentoDias` (int)
  - `frequenciaDeRegaDias` (int)
  - `previsaoDeColheitaDias` (int)
  - `apenasPro` (boolean — se o card é exclusivo para USUARIOPRO)
  - Pensar se `Cards` pertence a um usuário ou é um catálogo global do sistema

- [ ] **Enum `ALIMENTOS.java`** — já populado, mas validar se as categorias fazem sentido para o domínio do CultivaClub (cultivo doméstico):
  - Revisar se `PROTEINAS`, `LATICINIOS`, `BEBIDAS`, `DOCES_E_SOBREMESAS` fazem sentido num contexto de horta
  - Considerar substituir por categorias mais específicas de cultivo: `HORTALICAS`, `ERVAS_AROMATICAS`, `RAIZES`, etc.

- [ ] **Definir separação de roles dentro do MS-2** — quais endpoints são livres e quais exigem USUARIOPRO:
  - Listar cards do catálogo → livre para USUARIO
  - Acessar cards PRO → exige USUARIOPRO (usar `validatorPRO`)
  - Criar/editar cards → exige ADMIN

### Classes vazias / incompletas

- [ ] **`Cards.java`** — classe vazia, implementar entidade JPA com os campos definidos acima
- [ ] **`SecurityConfiguration.java`** — classe vazia sem anotações, adicionar `@Configuration`, `@EnableWebSecurity` e configurar `SecurityFilterChain` com regras de acesso por role

### Camadas faltando (ainda não existem no projeto)

- [ ] **`CardsRepository.java`** — criar interface `JpaRepository<Cards, UUID>` com queries necessárias (ex: buscar por categoria, buscar por `apenasPro`)
- [ ] **`CardsService.java`** — criar serviço com a lógica de negócio: listar cards, buscar por categoria, verificar se o usuário tem acesso ao card PRO usando `validatorPRO`
- [ ] **`CardsController.java`** — criar controller REST com os endpoints de cards
- [ ] **`CardsDTO.java`** — criar DTO de resposta para não expor a entidade diretamente
- [ ] **`GlobalExceptionHandler.java`** — criar `@RestControllerAdvice` com handlers para `RegistroDuplicado`, `RecursoNaoEncontrado` e `OperacaoNaoPermitida` (as classes de exception já existem, só falta o handler)

### Listener e integração com MS-1

- [ ] **`UsuarioEventListener.java`** — já funcional para o evento `usuario.criado`, verificar se precisa ouvir também evento de `usuario.upgradePro` para atualizar o cache de role quando o usuário assinar o plano PRO
- [ ] Validar se o `UsuarioRoleCache` é atualizado corretamente quando a role muda de `USUARIO` para `USUARIOPRO`

### Outras pendências observadas

- [ ] Falta pasta e camada de `controller/` — nenhum controller existe ainda no MS-2
- [ ] Falta pasta e camada de `service/` — nenhum service existe ainda no MS-2
- [ ] Falta pasta de `dto/` — nenhum DTO existe ainda no MS-2
- [ ] Escrever testes para `validatorPRO` e para `CardsService` quando implementado
