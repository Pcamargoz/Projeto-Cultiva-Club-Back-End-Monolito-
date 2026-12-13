---
projeto: subagents
tipo: especificacao-visual
status: especificacao
tags: [subagents, pixel-art, sprites, ambientes-2d, ui, telas]
---

# 🎨 subagents — Especificação Visual & Assets

> Este arquivo é o **"como é"**: aparência dos personagens, dos ambientes e das 5 telas.
> Cada imagem está **embutida** (`![[...]]`) e **transcrita em texto** logo abaixo, pra que qualquer
> agente entenda o conteúdo mesmo sem enxergar a imagem.
> Voltar ao índice: [[00 - subagents - LEIA-ME]] · Lado técnico: [[02 - subagents - Especificacao Tecnica]]

---

## 1) 🧍 Personagens — Sistemática de Personagem Pixel Art

![[subagents-sprites-personagem.png]]

**Estilo geral:** pixel art, tema tecnológico/hacker. Personagem com capô (hood), máscara verde
(estilo "Vingança"/Anonymous) e detalhes em verde neon sobre tons escuros.

### 1.1 Modelo base — estrutura modular (camadas)
Cada personagem é montado em **16 camadas** (de cima pra baixo, na edição):

`01 Máscara (Visor)` · `02 Capô (Hood)` · `03 Rosto (Opcional)` · `04 Pescoço/Detalhes` ·
`05 Torso (Corpo)` · `06 Braço Esq.` · `07 Braço Dir.` · `08 Mão Esq.` · `09 Mão Dir.` ·
`10 Cinto/Acessórios` · `11 Perna Esq.` · `12 Perna Dir.` · `13 Sapatos` · `14 Capa/Jaqueta` ·
`15 Efeitos/Brilho` · `16 Sombra Base`.

### 1.2 Pontos de pivô (rig de animação)
- **Movimento principal (verde):** Cabeça, Torso, Cintura.
- **Movimento secundário (amarelo):** Pescoço, Ombros (Esq/Dir), Cotovelos, Pulsos, Joelhos.
- **Estabilizadores (rosa):** Tornozelos (Esq/Dir).
- Regra: **pivô na base dos pés.**

### 1.3 Spritesheet de animações (célula recomendada: **48×64px**)
- **IDLE (parado):** 6 frames.
- **CORREDIÇA (agachado / mov. rápido):** 6 frames.
- **CORRIDA (RUN):** 6 frames.
- **PULO (JUMP):** 5 estados — Preparo, Salto, No ar, Queda, Aterrissagem.
- **INTERAÇÃO (usar tecnologia/laptop):** 7 frames.

### 1.4 Movimentação no jogo
- **Controles:** `A`/`D` mover esq/dir · `↑` pular · `↓` agachar/corredia · `E` interagir · `Shift` correr.
- **Transições de estado:** `IDLE ↔ RUN ↔ JUMP`, `WALK ↔ SLIDE`, `→ INTERACT` (permitidas e condicionais).
- **Direções suportadas:** Frente, Costas, Esquerda, Direita.

### 1.5 Como usar os sprites (exemplo Phaser 3)
```js
// Carregar spritesheet
this.load.spritesheet('player', 'assets/sprites/player.png', {
  frameWidth: 48,
  frameHeight: 64
});

// Criar animação
this.anims.create({
  key: 'idle',
  frames: this.anims.generateFrameNumbers('player', { start: 0, end: 5 }),
  frameRate: 8,
  repeat: -1
});

// Executar
player.anims.play('idle');
```
**Integração:** importar o spritesheet com todas as animações; usar **atlas** para múltiplos
personagens; sincronizar pivôs com o motor de física; configurar a câmera para seguir o pivô central;
testar todas as transições para evitar travamentos.

### 1.6 Personalização e variações (mesmo modelo, paletas diferentes)
- **Hacker Clássico** (verde) · **Stealth Mode** (cinza) · **Analista** (roxo) · **Suporte Técnico** (laranja).
- Vantagens do rig modular: troca de cores fácil, personalização de roupas, adição de acessórios,
  reutilização do rig, manutenção simples.

### 1.7 Convenções e boas práticas
- Pivô na base dos pés · animações suaves (6–8 frames) · evitar excesso de detalhes (legibilidade) ·
  testar em diferentes resoluções · organizar arquivos por personagem · nomear animações de forma padrão.

### 1.8 Especificações técnicas
- **Resolução:** 48×64px (ou múltiplos) · **FPS:** 12 a 24 · **Formato:** PNG 32 bits ·
  **Paleta:** máx. 32 a 64 cores · **Estilo:** Pixel Art tecnológico.
- **Paleta sugerida ("máscara vingança"):** tons de verde escuro→neon + cinzas + branco.

### 1.9 Pipeline de produção
`Conceito → Sprite Base → Animações → Implementação → Testes → Deploy`.

---

## 2) 🖥️ As 5 telas — Documento Técnico da Plataforma

![[subagents-spec-plataforma.png]]

**Estilo geral:** interface dark, identidade pixel-art (máscara verde). Sidebar à esquerda com status
de conexão **"Claude Code · Online"**.

### 2.1 Dashboard (Visão Geral do Sistema)
- **Cards de status:** `12 Ativos` · `3 Em reunião` · `6 Trabalhando` · `1 Com erro`.
- **Lista de subagents** (nome · função · status · tarefa atual):
  - `planner-01` — Planejador — Trabalhando — "Criando roadmap do projeto".
  - `coder-02` — Desenvolvedor — Trabalhando — "Implementando API de login".
  - `analyst-03` — Analista — Em reunião — "Analisando métricas".
  - `tester-04` — Testador — Ocioso — "Aguardando tarefa".
  - `docs-05` — Documentador — Trabalhando — "Escrevendo documentação".
  - `ux-06` — UX Designer — Ocioso — "Disponível".
  - `devops-07` — DevOps — Trabalhando — "Configurando CI/CD".
  - `reviewer-08` — Revisor — **Com erro** — "Falha ao compilar".
- Topbar: ícones de **Buscar**, **Notificações** (sino) e **Mensagens** (badge 3).
- Sidebar: Dashboard · Sala Principal · Reuniões · Agents · Ambientes · Tarefas · Logs · Configurações.

### 2.2 Sala de Reunião — Sprint Planning
- Ambiente colaborativo em tempo real. Participantes: planner-01 (líder), coder-02, analyst-03, docs-05.
- Abas: **Chat · Notas · Decisões**. Quadro com a **Pauta** (1. Roadmap do Sprint, 2. Prioridades, 3. Riscos).
- Chat com timestamps (ex.: `planner-01 10:12 "Vamos revisar as prioridades do sprint."`).
- Barra de controles: **Áudio · Vídeo · Tela · Chat · Participantes · Reações · Sair**.
- **Funcionalidades:** reuniões em tempo real (voz/vídeo/chat); compartilhamento de tela e documentos;
  pauta, notas e decisões registradas; identidade visual pixel art (máscara verde).
- **Tecnologias recomendadas:** Frontend React + TypeScript + TailwindCSS; tempo real WebRTC (voz/vídeo)
  + Socket.IO (chat); estado global Zustand ou Redux Toolkit; backend Node.js + NestJS; banco PostgreSQL;
  armazenamento de arquivos AWS S3.

> ⚠️ **Nota honesta (ver técnico):** sessões `claude` independentes **não conversam entre si** nativamente.
> "Reunião" é uma **abstração de produto** = um arquivo markdown compartilhado (pauta + notas) que os
> agents convidados leem/escrevem, com o Orquestrador (PM) relayando updates.

### 2.3 Sala Principal — Ambiente 2D Interativo
- Ambiente onde os agents **circulam, trabalham e interagem** num escritório pixel-art.
- Balões de fala (ex.: coder-02 "Refatorando login", analyst-03 "Analisando erro" com **"!" vermelho**,
  docs-05 "Escrevendo docs", devops-07 "Configurando CI/CD").
- **Minimapa** no canto. Aviso "Aguardando sua aprovação".
- **Painel lateral do agent selecionado** (ex.: coder-02 — Desenvolvedor — Trabalhando): Tarefa atual
  "Implementando API de autenticação", **Progresso 75%**, e **Ações:** Ver detalhes · Convidar p/ reunião ·
  Enviar mensagem · **Pausar agente** · Mais ações.
- **Como funciona:** agents se movimentam livremente; interagem com objetos (mesas, computadores, sofás,
  quadros); ícones acima da cabeça mostram status e fala atual; minimapa indica posição.
- **Tecnologias recomendadas:** motor 2D Phaser.js ou PixiJS; renderização Canvas/WebGL; movimentação por
  grid ou navegação por pontos; colisão Arcade Physics; comunicação WebSocket (Socket.IO).
- **Elementos editáveis:** móveis (mesas, cadeiras, estantes, sofás); decoração (plantas, relógios,
  quadros, luzes); cores e iluminação; sons de fundo (ambiente); músicas; layout do mapa.

### 2.4 Detalhes do Agent
- Cabeçalho: `coder-02` — Desenvolvedor Backend — Trabalhando. Especialidade: APIs, Node.js, Python.
  "Desde 12/05/2024". Botão **Editar Agent**.
- Abas: **Visão Geral · Tarefas · Histórico · Logs**.
- **Tarefa atual** + descrição + **Progresso 75%** + previsão de conclusão.
- **Atividades recentes** com timestamps (iniciou tarefa, commit realizado, testes executados, PR criado).
- **Logs (resumido)** com níveis `INFO` / `SUCCESS` e timestamps.

### 2.5 Navegação entre telas
`Dashboard → Sala Principal → Sala de Reunião → Detalhes do Agent`.

### 2.6 Requisitos gerais
- Responsivo (Desktop/Mobile); suporte a múltiplos usuários; permissões e roles; backup automático;
  logs e auditoria; integração com APIs externas.

### 2.7 Integração com personagens personalizados
- Injetar sprites de **frente e costas** para animações.
- Formatos aceitos: PNG (32×32 ou 64×64).
- Estrutura de arquivos:
```
/sprites
  /agent-idle-front.png
  /agent-idle-back.png
  /agent-walk-front-1.png
  /agent-walk-back-1.png
```

---

## 3) 🏢 Ambientes — Sistemática de Ambientes 2D Pixel Art (Escritório)

![[subagents-ambientes-2d.png]]

**Estilo geral:** escritório pixel-art dark, tileset modular, iluminação por horário (dia/tarde/noite).

### 3.1 Estrutura do ambiente — camadas (ordem de renderização, de baixo pra cima)
`1 Paredes/Fundo` (paredes, janelas, portas) → `2 Piso` (tiles de chão) → `3 Interativos`
(computadores, objetos) → `4 Móveis` (mesas, cadeiras, estantes) → `5 Decoração/Detalhes`
(plantas, quadros, papéis).

### 3.2 Tileset modular (**32×32px**)
- **Pisos**, **Paredes**, **Cantos e Bordas**, **Detalhes de Parede** (relógio, persiana, quadros, placas,
  canos), **Elementos Decorativos** (plantas, bebedouro, vasos).

### 3.3 Mobiliário e objetos interativos
- **Mobiliário:** mesas, cadeiras de escritório, poltronas, arquivos, estantes/livros.
- **Eletrônicos/interativos:** monitores, computadores, telas (vários estados ligados/desligados).
- **Objetos de mesa:** caneca, livros, lâmpada, maletas.
- **Documentos e itens:** pastas, papéis, folders.

### 3.4 Exemplos de ambientes
- **Sala Principal** · **Sala de Reunião** · **Ambiente Tech** (mais escuro/neon).

### 3.5 Grid, colisão e camadas
- **Grid 32px** para alinhamento perfeito. Tiles marcados em **vermelho = sólidos** (não atravessáveis).
- Ordem das camadas no editor: `5 Decoração` → `4 Móveis` → `3 Interativos` → `2 Piso` → `1 Paredes/Fundo`.

### 3.6 Edição no editor
- **Ferramentas:** Selecionar · Pincel (Tiles) · Borracha · Preencher · Mover · Camadas · Propriedades.
- **Propriedades do tile:** Tipo · Colisão (ativo) · Camada · Prioridade · Som de Passo · Notas.
- **Atalhos:** `Ctrl+C` copiar · `Ctrl+V` colar · `Delete` apagar · `Ctrl+Z` desfazer · `Ctrl+Y` refazer ·
  `Ctrl+S` salvar.

### 3.7 Iluminação e atmosfera
- **Fontes de luz** + exemplos por horário (**Dia / Tarde / Noite**).
- **Configurações de luz:** Intensidade (ex.: 1.0) · Cor (ex.: `#FFD580`) · Sombras · Luz Dinâmica.

### 3.8 Áudios do ambiente
- Ambiente Geral (`office_ambient.wav`) · Ar Condicionado (`ac_loop.wav`) · Teclado (`keyboard_typing.wav`) ·
  Passos (`footstep_wood.wav`) · Clique UI (`ui_click.wav`) · Notificação (`notification.wav`).
- Integrar com gerenciador de áudio (Howler.js / Phaser Sound); volume por categoria; mutar sons
  específicos; loops para sons contínuos.

### 3.9 Exportação e integração
`Criar no editor → Salvar mapa (.json / .tmx Tiled) → Exportar assets (tileset .png + objetos .json) →
Integrar no jogo → Testar`.
- **Tecnologias:** Tiled Map Editor, Aseprite, Phaser.js, Piskel, Audacity.
- **Specs:** resolução 1920×1080 (16:9); tile 32×32px; imagem PNG (32 bits); áudio WAV/OGG.

---

## 🎯 Resumo dos números que importam
- **Sprites de personagem:** célula **48×64px** (frente/costas/esq/dir), PNG 32 bits, 6–8 frames por anim.
- **Tiles de ambiente:** **32×32px**, PNG 32 bits, grid 32px com colisão.
- **Identidade visual:** pixel art dark + máscara verde; cada agent com cor/badge/acessório únicos
  (ver `agent.identity` no técnico) pra distinguir **12 de relance, sem ler o nome**.
- **Acessibilidade:** nenhuma info depende **só** de cor — sempre **cor + ícone + texto**;
  respeitar `prefers-reduced-motion`.
