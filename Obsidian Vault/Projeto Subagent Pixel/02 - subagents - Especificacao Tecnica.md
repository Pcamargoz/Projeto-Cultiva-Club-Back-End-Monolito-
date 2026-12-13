---
projeto: subagents
tipo: especificacao-tecnica
status: especificacao
tags: [subagents, electron, node-pty, hooks, ipc, backend, frontend, claude-code]
---

# 🛠️ subagents — Especificação Técnica (Backend + Frontend + Hooks)

> O **"como funciona"**. Comece pelo **contrato de IPC** (é a fonte de verdade compartilhada), depois
> implemente fase a fase. Voltar ao índice: [[00 - subagents - LEIA-ME]] · Visual: [[01 - subagents - Especificacao Visual]]
>
> **Regra-mãe:** a UI nunca inventa estado. Backend é a fonte única de verdade. Aprovação é
> **observacional** (hook não bloqueia). Modo **simulação** usa os mesmos canais de IPC.

---

## 🔁 CONTRATO DE IPC (CANÔNICO — backend e frontend espelham isto)

**Eventos (backend → renderer)** via `webContents.send`:

| Canal | Payload |
|---|---|
| `state:full` | `BackendState` (snapshot inicial) |
| `state:patch` | `{ path, value }` ou delta por agent |
| `agent:speech` | `{ agentId, text, ttlMs }` |
| `agent:status` | `{ agentId, status }` |
| `approval:new` | `ApprovalRequest` |
| `approval:resolved` | `{ id, decision }` |
| `terminal:data` | `{ agentId, chunk }` (bytes do PTY p/ xterm) |
| `timeline:event` | `TimelineEvent` |
| `metrics:update` | `AggregateMetrics` |
| `cost:update` | `{ agentId?, tokens, usd, total }` |

**Comandos (renderer → backend)** via `ipcMain.handle` (retornam Promise):

| Canal | Payload | Ação |
|---|---|---|
| `agent:start` | `{ role, repoPath, task }` | spawna `claude` em PTY |
| `agent:pause` | `{ agentId, mode: 'soft'\|'hard' }` | ESC ou SIGSTOP |
| `agent:resume` | `{ agentId }` | SIGCONT |
| `agent:stop` | `{ agentId }` | mata o processo |
| `agent:sendMessage` | `{ agentId, text }` | escreve no stdin |
| `agent:assignTask` | `{ agentId, task }` | injeta novo prompt |
| `approval:decide` | `{ id, decision: 'approve'\|'reject', note? }` | foca o xterm + dispensa o item |
| `agent:moveRoom` | `{ agentId, roomId }` | troca de sala (UI/lógico) |
| `meeting:create` | `{ agentIds, agenda }` | reunião = markdown compartilhado (abstração) |
| `terminal:input` | `{ agentId, data }` | teclado do xterm → PTY |
| `sim:toggle` | `{ enabled }` | alterna live ↔ simulação |

> Não invente campos. Se faltar algo, marque como **TODO** no contrato.

### Modelo de estado (StateStore)

```ts
interface AgentRuntime {
  agent: Agent;              // identity, meters, cost, priority…
  pid?: number;              // processo do SO
  ptyId?: string;            // handle do node-pty
  repoPath: string;          // cwd → "andar" (multi-projeto)
  sessionId?: string;        // CHAVE ESTÁVEL: case os eventos pelo session_id do hook,
                             // NÃO pelo PTY/terminal (evita desync terminal↔agent).
  paused: boolean;
  pauseMode?: 'soft' | 'hard';
  lastEventAt: number;       // watchdog de loop
  repeatedActionCount: number;
}

interface BackendState {
  agents: Record<string, AgentRuntime>;
  approvals: ApprovalRequest[];
  tasks: Task[];
  timeline: TimelineEvent[];
  metrics: AggregateMetrics;
  mode: 'live' | 'sim';
}
```
Toda mutação do estado emite um `state:patch`. **Nada muda na UI sem passar por aqui.**

---

# 🧩 BLOCO A — BACKEND (Electron Main / Orquestração de Processos)

**Papel:** engenheiro de sistemas/desktop sênior (Node.js, Electron, child processes, PTY). Cada "agent"
da UI é um **processo `claude` de verdade**, num PTY, num `repoPath`. O backend é a **fonte única de verdade**.

### Como um "agent" se liga ao Claude Code (3 pontes)
1. **Spawn em PTY** — `node-pty.spawn('claude', [args], { cwd: repoPath, env })`. O PTY dá o texto do
   terminal (xterm) e o `cwd` define o repositório (o "andar do prédio" = multi-projeto).
2. **Hooks → eventos estruturados** — hooks no `~/.claude/settings.json` fazem **POST** ao `HookServer`
   local. (Detalhe completo no **Bloco C — Hooks**.)
3. **`stream-json` → custo e tokens** — para tarefas headless: `claude -p "<prompt>" --output-format
   stream-json`. O evento `result` traz `usage` e `total_cost_usd`. Em sessões interativas no PTY, o
   custo vem por hooks/parse de saída.

> **Decisão de design `[REVISAR]`:** "agent" = **sessão independente do `claude`** que você spawna e
> controla individualmente (pausar, matar, mandar mensagem). **Não** use o subagent nativo (Task tool)
> como unidade principal — ele vive dentro de uma sessão e você perde controle individual. O subagent
> nativo pode aparecer depois como "filhote" dentro de um agent.

### Módulos a construir
- **`AgentManager`** — ciclo de vida `start/pause/resume/stop`; mantém o mapa de PTYs.
  - `pause(soft)` = manda `ESC` pro PTY (interrompe o turno, gracioso).
  - `pause(hard)` = `SIGSTOP` no processo; `resume` = `SIGCONT`.
  - `sendMessage` = escreve no `stdin` do PTY.
- **`HookServer`** — HTTP local (`127.0.0.1:<porta aleatória>` + bearer token). Recebe os POSTs
  (fire-and-forget, responde **200 na hora**) e encaminha ao `EventIngestor`. Escreve
  `~/.<app>/server.json` com `{ port, token }`.
- **`EventIngestor`** — **a camada adaptadora isolada**. `ingestEvent(rawEvent): StateUpdate`. É o
  **ÚNICO** ponto que conhece o formato do Claude Code. Traduz evento bruto → transição de status, bolha
  de fala, animação, item de timeline. **Construa desde a Fase 1**, mesmo que só processe eventos simulados.
- **`ApprovalTracker`** (modelo **OBSERVACIONAL**) — ao chegar `PermissionRequest`/`Notification`, cria
  um `ApprovalRequest` e emite `approval:new` (levanta a mão + bandeja). A **decisão acontece no terminal
  real**: o hook NÃO bloqueia. `approval:decide` no renderer **não controla o Claude** — apenas (a) foca/abre
  o `xterm` daquele agent pra você responder, e (b) dispensa o item da bandeja. O item some sozinho quando
  o próximo hook (`PreToolUse`/`PostToolUse`) confirma a resolução.
  > `[FUTURO/REVISAR]` Aprovação remota real depois (clicar = Claude prossegue): trocar por hook
  > **bloqueante** no `PreToolUse` ou `--permission-prompt-tool`. Fora de escopo agora.
- **`CostTracker`** — acumula tokens/USD por agent (de `stream-json`/hooks) + total agregado.
- **`Watchdog`** — se `repeatedActionCount > X` ou `now - lastEventAt > Y`, marca o agent como
  `looping`/`blocked` e cria um alerta.
- **`Persistence`** — grava a timeline (permite o "rebobinar" da Fase 4).
- **`IpcBridge`** — registra todos os canais do contrato.

> **Nota honesta sobre "Reunião":** sessões `claude` independentes não conversam entre si nativamente.
> Implemente reunião como **arquivo markdown compartilhado** (pauta + notas) que os agents convidados
> leem/escrevem, com o Orquestrador (PM) relayando updates. Não finja comunicação que não existe.

### Fases (backend) — comece pela 0
- **Fase 0 — Esqueleto desktop:** Electron mínimo carregando a UI no renderer; `StateStore` + `IpcBridge`
  + `sim:toggle`; **modo simulação** emitindo eventos falsos pelo `EventIngestor` (mesma porta de entrada
  dos reais). *Critério:* a UI atual roda dentro do Electron consumindo `state:full`/`state:patch` simulados.
- **Fase 1 — Agents reais + bandeja observacional (maior valor):** `claudeHookInstaller` instala hooks
  (idempotente + atômico) e escreve `server.json`; `AgentManager.start` spawna um `claude` real em PTY;
  casa eventos por `session_id`; `HookServer` recebe `PermissionRequest`/`Notification` → `ApprovalTracker`
  cria `ApprovalRequest` e classifica risco por heurística (`rm -rf`, `DROP`, `force push`, escrita fora do
  repo → **high**); `Watchdog` de loop. *Critério:* spawno um agent, ele pede permissão → vejo mão levantada
  + item na bandeja em qualquer tela → clico → o `xterm` daquele agent abre focado pra eu aprovar **no
  terminal** → ao resolver, a bandeja limpa sozinha pelo próximo hook.
- **Fase 2 — Identidade:** ao spawnar, atribua `identity` (cor/badge/acessório) determinística por `role`/`id`.
- **Fase 3 — Custo real:** `CostTracker` lendo `usage`/`total_cost_usd`; emite `cost:update` por agent e
  total. Meters: `energy ← tokens restantes do orçamento`, `focus ← inverso de retentativas`,
  `load ← profundidade da fila de tasks`.
- **Fase 4 — Tempo, sprint, dependências:** `Persistence` grava todos os eventos; IPC para **reconstruir o
  estado em t passado** (replay determinístico da timeline). `Task` com `dependsOn` (DAG) e `sprintId`.
- **Fase 5 — Command surface:** garanta que todos os comandos do contrato funcionam (a Command Palette do
  front chama estes).
- **Fase 6 — Mundo real consolidado:** hardening do `EventIngestor` com TODOS os hooks reais; multi-projeto
  = múltiplos `repoPath` ("andares"); `sim` permanece como fallback/demo selecionável.

### ✅ Critérios de aceitação (backend)
- [ ] `EventIngestor.ingestEvent(raw)` é o **único** ponto que conhece o formato do Claude Code (testável
  isoladamente, com fixtures reais e simulados).
- [ ] Spawnar/pausar(soft+hard)/retomar/matar um agent real funciona ponta a ponta.
- [ ] Um `PermissionRequest` aparece na bandeja em tempo real e some quando resolvido no terminal (modelo
  observacional); o hook nunca bloqueia o Claude.
- [ ] Eventos casados ao agent por `session_id`, não pelo terminal.
- [ ] Custo em USD e tokens por agent vêm de dados reais do Claude Code.
- [ ] É possível reconstruir o estado num instante passado via replay da timeline.
- [ ] `mode: 'sim'` produz uma demo completa sem nenhum `claude` rodando.
- [ ] O contrato de IPC é respeitado byte a byte.

---

# 🎨 BLOCO B — FRONTEND (Renderer / UI Pixel-Art)

**Papel:** engenheiro de frontend sênior + designer de interação. A UI pixel-art (5 telas) já existe —
**evoluir e refinar, nunca substituir**. Plugar a UI no **estado real** vindo do backend via IPC.

**Princípio:** a UI não inventa estado. Tudo vem dos eventos IPC. O modo simulação usa exatamente os
mesmos canais — o front não sabe (nem precisa saber) se os dados são reais ou fake.

### O que já existe (preserve)
As 5 telas, a navegação, os componentes e a linguagem visual pixel-art (escritório vivo, bolhas de fala,
minimapa, inspector lateral, abas de Detalhes, Editor de Ambientes). **Adição e refino, nunca substituição.**

### `stateClient` no renderer
Crie um **`stateClient`** que assina os eventos e expõe os comandos. Toda a UI lê de **um único store**
(Zustand/Redux/Context — escolha um e mantenha) populado **só** por estes eventos:
- **Escuta:** `state:full`, `state:patch`, `agent:speech`, `agent:status`, `approval:new`,
  `approval:resolved`, `terminal:data`, `timeline:event`, `metrics:update`, `cost:update`.
- **Dispara (Promise):** `agent:start`, `agent:pause {mode}`, `agent:resume`, `agent:stop`,
  `agent:sendMessage`, `agent:assignTask`, `approval:decide`, `agent:moveRoom`, `meeting:create`,
  `terminal:input`, `sim:toggle`.

### Fases (frontend) — comece pela 0
- **Fase 0 — Cabeamento ao estado:** substitua qualquer mock por leitura do store alimentado por IPC
  (`state:full` + `state:patch`); `agent:speech`/`agent:status` disparam bolhas e poses já existentes;
  adicione um **toggle Live ↔ Simulação** (`sim:toggle`), visível mas discreto. *Critério:* as 5 telas
  refletem o estado do backend; em modo sim já dá pra demonstrar tudo.
- **Fase 1 — Bandeja observacional (maior buraco do design atual):** modelo **observacional** — a bandeja
  **avisa e roteia**; a decisão acontece no `xterm` real. ⚠️ Exige um `xterm.js` mínimo já aqui (versão
  completa na Fase 6).
  - **Bandeja global** na topbar (ao lado do sino): cada `approval:new` com **motivo + nível de risco
    (cor + ícone + texto)** e botões **Ir para o terminal** (foca/abre o `xterm` do agent) e **Dispensar**.
    Em `approval:resolved`, anima a saída do item.
  - **Sala Principal:** agent em `awaiting_approval` **levanta a mão** com "!" pulsante.
  - **Watchdog visual:** `looping` anda em círculos; `blocked` fica sinalizado.
  - **Dashboard:** contador "Com erro" ganha o irmão **"Aguardando você"** (de `approvals.length`).
  - *Critério:* agent pede permissão → vejo a mão + item na bandeja em qualquer tela → clico **Ir para o
    terminal** → o xterm abre focado e aprovo ali → a bandeja limpa sozinha.
- **Fase 2 — Identidade visual + acessibilidade:** renderize `agent.identity` (cor única + badge de função
  + acessório) na Sala Principal e no minimapa, distinguindo **12 agents de relance, sem ler o nome**.
  **Acessibilidade:** nenhuma info depende **só** de cor (cor + ícone + texto); paleta segura p/ daltônicos;
  respeite `prefers-reduced-motion`.
- **Fase 3 — Economia e métricas:** custo em **$ e tokens** por agent (inspector + Detalhes) e **total** no
  Dashboard (`cost:update`); **HUD agregado** no Dashboard (`metrics:update`): tarefas/hora, taxa de sucesso,
  testes passando, linhas alteradas; mapeie as barras aos meters reais (energia/foco/carga).
- **Fase 4 — Tempo, sprint e dependências:** **Player de tempo** sobre a timeline (play/pause/avançar/
  **rebobinar** + scrubber) — ao arrastar, pede o estado naquele instante (replay) e **redesenha a Sala
  Principal no passado**; **Quadro Kanban** ("Tarefas"): A fazer / Em progresso / Bloqueado / Revisão /
  Concluído; **Grafo de dependências (DAG)** das tasks (`dependsOn`); **Orquestrador (PM):** linha visual de
  delegação saindo do agent-maestro.
- **Fase 5 — Poder e velocidade:** **Command Palette (Cmd+K)** — iniciar/pausar/mover agent, convidar p/
  reunião, atribuir tarefa, "pausar todos", "ir para tela X"; cada ação chama o comando IPC. Consistência com
  os verbos do inspector.
- **Fase 6 — Terminal real embutido:** no **inspector** e em **Detalhes → Logs**, embuta `xterm.js`
  renderizando `terminal:data` e enviando teclas via `terminal:input`. **Multi-projeto como "prédio":**
  seletor de **andar = repositório** (de `repoPath`).
- **Fase 7 — Polish sensorial (opcional):** som ambiente (teclado/chime/ding) com **mute**; confete quando
  todos os testes passam; sala avermelhada quando o build quebra; spawn animado ("entra pela porta"); modos
  cozy ↔ mission-control; exportar timelapse.

### ✅ Critérios de aceitação (frontend)
- [ ] Em 3 segundos eu sei: quem travou, **quem precisa de mim**, e o que está em execução.
- [ ] A bandeja de aprovações funciona ponta a ponta e é visível em **qualquer** tela.
- [ ] Distingo os 12 agents de relance no escritório e no minimapa **sem ler o nome**.
- [ ] Vejo custo em $ por agent e o total; o HUD agregado bate com `metrics:update`.
- [ ] Consigo rebobinar a timeline e ver a Sala Principal num momento passado.
- [ ] **Nenhuma** informação depende só de cor; `prefers-reduced-motion` é respeitado.
- [ ] O `xterm.js` mostra o terminal real do agent e aceita input.
- [ ] Toda a UI lê do store alimentado por IPC — **zero** estado inventado no front.
- [ ] As 5 telas, a navegação e a estética pixel originais foram preservadas.

---

# 🔗 BLOCO C — HOOKS (a ponte Claude Code → seu app)

**Papel:** engenheiro de integração (Node, processos, FS). Conecta cada sessão `claude` ao `HookServer`
local **sem modificar o Claude Code** — puramente via o mecanismo oficial de hooks. Tudo **idempotente,
atômico e seguro**, e **nunca pode travar ou atrasar o Claude**. Vive em `server/src/providers/hook/claude/`.

**Princípio:** **o script de hook é burro.** Só encaminha o evento bruto. Toda a inteligência (classificar
risco, decidir status, montar bolha) vive no `EventIngestor` do backend.

### Como o Claude Code chama um hook (mecanismo real)
Para cada evento configurado, o Claude Code **executa um comando** e **pipa um JSON no `stdin`**. O comando
pode escrever JSON no `stdout` para influenciar o Claude — mas no **modo observacional** ignoramos isso e só
saímos com `exit 0`.

Forma geral do payload no `stdin` (campos variam por evento — **confirme na doc**):
```jsonc
{
  "session_id": "abc123",            // CHAVE para casar o evento ao agent
  "transcript_path": "/.../*.jsonl",
  "cwd": "/caminho/do/repo",         // o "andar" (multi-projeto)
  "hook_event_name": "PreToolUse",
  "tool_name": "Bash",               // PreToolUse / PostToolUse
  "tool_input": { "command": "rm -rf ..." },
  "tool_response": { /* ... */ },    // PostToolUse
  "message": "..."                   // Notification / PermissionRequest
}
```

### Contrato de fiação (combina com o `HookServer`)
1. **Handshake via arquivo** — o backend escreve `~/.<app>/server.json`: `{ "port": 51847, "token": "rnd-256-bit-hex" }`.
   `port` aleatória (evita conflito); `token` rotacionado a cada boot.
2. **Endpoint** — o script faz `POST http://127.0.0.1:<port>/hook/claude`.
3. **Auth** — header `Authorization: Bearer <token>`. O servidor **rejeita** sem token válido.
4. **Corpo** — o JSON do `stdin`, repassado **cru**. O servidor enriquece/normaliza.
5. **Resiliência** — timeout ~2s; em QUALQUER falha (sem server.json, conexão recusada, timeout), o script
   **sai com `exit 0`** silenciosamente. Hook que falha **nunca** pode quebrar o Claude.

### Componentes a construir
- **`hookInstaller`** (mexe no `~/.claude/settings.json`):
  - `install()` — uma entrada por evento, apontando para `node "<caminho-do-script>"`. **Idempotente**
    (remove entradas antigas por **marcador** antes de reescrever), **atômico** (`.tmp` + `rename`),
    **não-destrutivo** (preserva chaves e hooks de terceiros — toque só nas SUAS entradas).
  - `uninstall()` — remove apenas as entradas com seu marcador; se uma lista ficar vazia, limpe-a; nunca
    apague hooks alheios.
  - `areInstalled()` — verdadeiro só se TODOS os eventos tiverem sua entrada.
  - `marker` — string única no `command` (ex.: o nome do script).
  - Trate `settings.json` ausente/malformado: leia como `{}` e logue, não exploda.
- **`hookScript`** (o `claude-hook.js`): lê todo o `stdin` → `JSON.parse` (se falhar, `exit 0`); lê
  `server.json` (se faltar, `exit 0`); `POST` com bearer token, timeout 2s, sem `keep-alive`;
  `finally → process.exit(0)`. **Zero dependências externas** (use `http`/`fs`/`os`/`path` nativos) — roda
  a cada evento, startup importa. Deve ser **empacotado** (esbuild → CJS) para um caminho estável fora do
  projeto, ex.: `~/.<app>/hooks/claude-hook.js`.
- **`serverHandshake`** (lado backend): ao subir, gera `token`, escolhe `port` livre, escreve `server.json`
  **atomicamente** (tmp+rename), permissão restrita (0600 onde aplicável). Ao descer, apague/marque stale.
- **Endpoint receptor** (backend): `POST /hook/claude` valida o bearer token → `EventIngestor.ingestEvent`
  casando por `session_id` → responde **200 imediatamente** (fire-and-forget).

### Eventos a instalar (lista validada em produção)
```
SessionStart, SessionEnd,
UserPromptSubmit,
PreToolUse, PostToolUse, PostToolUseFailure,
Notification, PermissionRequest,
Stop,
SubagentStart, SubagentStop,
TaskCreated, TaskCompleted, TeammateIdle
```
`matcher` vazio (catch-all) por evento, `timeout: 5` no settings. Mapeamento de intenção (lógica no backend):
`PermissionRequest`/`Notification` → mão levantada + bandeja; `PostToolUseFailure` → erro; `Stop` →
done/celebração; `SubagentStart/Stop` → filhote.

### Decisões marcadas (proponha e siga, deixe pra revisar)
- **Escopo do settings `[REVISAR]`:** global em `~/.claude/settings.json` (mais simples; "adota" qualquer
  terminal `claude` aberto manualmente) **vs.** `--settings <arquivo dedicado>` no spawn de cada agent
  (contido; só os SEUS agents emitem). **Default sugerido:** global, com `uninstall()` limpo. Exponha um toggle.
- **`node` no PATH (gotcha real):** o comando do hook é `node "..."`. Se o usuário não tiver `node` global,
  o hook falha silencioso. Opções: (a) exigir Node na doc; (b) apontar para o Node embutido do Electron via
  `process.execPath` + `ELECTRON_RUN_AS_NODE=1`; (c) shippar um binário. **Default sugerido:** (b), fallback (a).
- **Observacional vs bloqueante `[FUTURO]`:** hoje fire-and-forget. Para aprovação remota real, o script de
  `PreToolUse` precisaria **ler a resposta HTTP** e emitir no `stdout` o JSON de decisão (allow/deny), e o
  `timeout` do settings cobriria a espera humana. Fora de escopo — só não se pinte num canto que impeça isso.

### Fases (hooks)
1. **Install/uninstall idempotente** sobre um `settings.json` de fixture (com hooks de terceiros presentes,
   pra provar que você não os toca). Testes de idempotência (rodar 2x = mesmo resultado).
2. **Script + handshake:** script empacotado lê stdin + server.json e dá `POST`. Teste pipando um JSON falso
   e assertando o POST (servidinho fake na porta do server.json).
3. **E2E com `claude` real:** instala hooks → spawna um agent → dispara uma permissão → o evento chega no
   `HookServer` e vira `approval:new`. **Critério de aceitação principal.**
4. **Hardening cross-platform:** caminhos no Windows, permissões do server.json, Node embutido, limpeza de
   server.json stale, desinstalação limpa ao fechar o app.

### ✅ Critérios de aceitação (hooks)
- [ ] `install()` idempotente e atômico, e **não altera** hooks de terceiros.
- [ ] `uninstall()` remove só o que é seu e deixa o arquivo válido.
- [ ] O script sai com `exit 0` em todos os modos de falha — **nunca** trava o Claude.
- [ ] O servidor **rejeita** POSTs sem o bearer token correto.
- [ ] Um evento real chega ao `HookServer`, casado por `session_id`, em < 1s.
- [ ] Nenhum segredo vaza em log; `server.json` com permissão restrita.
- [ ] Funciona em Windows, Linux e macOS.

---

## 🔎 ANTES DE FIXAR DETALHES (verificar na doc oficial)
Nomes de flags, eventos de hook e campos do `stream-json` **evoluem entre versões**. Confirme em:
- Claude Code (overview / hooks / headless): https://docs.anthropic.com/en/docs/claude-code/claude_code_docs_map.md
- Pacote npm: https://www.npmjs.com/package/@anthropic-ai/claude-code
- Referência de *shape* (estudar, **não copiar** — respeitar licença): https://github.com/pixel-agents-hq/pixel-agents → `server/src/providers/hook/claude/`

**Ordem sugerida:** Backend Fase 0 → Frontend Fase 0 → Hooks Fase 1 → Backend/Frontend Fase 1.
Mostre rodando antes de avançar.
