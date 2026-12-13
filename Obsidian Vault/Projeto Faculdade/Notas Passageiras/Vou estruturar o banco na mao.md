Vou montar o schema do banco do monolito eu mesmo, sem deixar a IA decidir. Quero que a modelagem seja decisao minha — a IA so ajuda a revisar depois.

## Dica para tirar a ideia do papel

Abre o projeto e vai em `Projeto-CultivaClub-Monolito/src/main/java/com/cultivaclub/monolito/` — **as entidades JPA ja sao quase um DER pronto**. Cada classe `@Entity` e uma tabela, cada `@Column` e uma coluna, cada `@ManyToOne` / `@OneToMany` e uma FK. Voce nao precisa inventar do zero, so **transcrever**:

- `usuarios/domain/Usuario.java` -> tabela `usuario` (id UUID, login UNIQUE, email UNIQUE, senha, nome, role, data_cadastro, data_atualizacao).
- `objetos/domain/Cards.java` -> tabela `cards` (id UUID, id_usuario UUID FK -> usuario.id, alimento VARCHAR, anotacoes, datas de auditoria).
- `objetos/domain/Tarefas.java` -> tabela `tarefas` (FK pra cards).

Passo a passo que funciona bem para mim:

1. **Abrir as 3 classes lado a lado** e listar os campos num papel / tldraw / Excalidraw.
2. Desenhar as 3 caixas e ligar com setas (1 Usuario -> N Cards -> N Tarefas).
3. Para cada coluna, decidir: tipo, nullable, default, unique, tamanho. Se a entidade ja diz (`@Column(nullable = false, unique = true)`), respeita.
4. **Remover o que nao existe mais**: nao cria `usuario_role_cache` e nao cria `dicas`. O monolito matou essas duas tabelas.
5. Rodar o CREATE TABLE no Supabase e **so depois** subir a app com `ddl-auto: validate` — assim a propria Hibernate confirma pra mim se o schema bateu com as entidades.

Se der vontade de overthinkar, lembrar: **o DER segue o codigo, nao o contrario**. O codigo ja ta escrito, o banco so precisa refletir ele.

Ligado em [[CultivaClub/Pendencias/Deploy do Monolito]] (passo 1) e [[CultivaClub/Banco de Dados/Schema Geral]] (atualizar depois que eu decidir).
