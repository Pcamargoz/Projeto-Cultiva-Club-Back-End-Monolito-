
Ms-1 em andamento mas sempre verificar código inteiro para mim saber o que esta faltando.

## Checklist de pendências

### Classes vazias / incompletas
- [x] **`ROLES.java`** — enum vazio, definir as roles do sistema (ex: `ADMIN`, `USER`)
- [ ] **`GlobalExceptionHandler.java`** — classe sem implementação, adicionar `@RestControllerAdvice` e handlers para `RegistroDuplicado`, `RecursoNaoEncontrado`, `OperacaoNaoPermitida` e `MethodArgumentNotValidException`
- [ ] **`ValidatorUsuario.java`** — falta anotação `@Component` para ser injetado pelo Spring

### Pastas vazias
- [ ] **`security/`** — pasta vazia em `controller/`, definir o que vai aqui (ex: filtros JWT, `UserDetailsService`)
- [ ] **`repository/specs/`** — pasta vazia, implementar `Specification<Usuario>` se precisar de filtros dinâmicos de busca

### Outras pendências observadas
- [ ] **`SecurityConfiguration.java`** — sem `SecurityFilterChain` configurado, o Spring Security vai bloquear todos os endpoints por padrão
- [x] **`UsuarioDTO.java`** — campo `emai` está com typo (falta o `l`), corrigir para `email`
- [x] **`ResultadoPesquisaDeUsuarioDTO.java`** — campo `roles` retorna `List<String>` mas `ROLES.java` é um enum, alinhar o tipo quando o enum for implementado
- [ ] Escrever testes para `UsuarioService` e `UsuarioController`
