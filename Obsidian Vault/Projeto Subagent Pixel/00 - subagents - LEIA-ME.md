---
projeto: subagents
tipo: indice
status: especificacao
tags: [subagents, claude-code, desktop, electron, pixel-art, obsidian]
---

# 🗂️ subagents — LEIA-ME (Índice & Regras)

> **Para o agente (Claude Code):** leia **só** estes 3 arquivos e trabalhe **exatamente** no que está
> descrito aqui. Não invente escopo novo, não troque a estética, não recomece do zero.
> Onde algo for ambíguo, **proponha uma escolha sensata, implemente e marque `[REVISAR]`** pra eu olhar.

---

## 🎯 O QUE É O PROJETO

Um **app desktop** (Electron) que transforma um **escritório pixel-art vivo** num painel para
**pilotar agents reais do Claude Code**. Cada "personagem" na tela é um **processo `claude` de verdade**
rodando num terminal (PTY), dentro de um repositório. O app **observa, controla e mostra** o que cada
agent está fazendo em tempo real.

Em uma frase: **um "escritório" 2D onde eu vejo, de relance, quem travou, quem precisa de mim e o que
está em execução — e consigo agir.**

---

## 📐 PRINCÍPIOS INEGOCIÁVEIS

1. **A UI nunca inventa estado.** Tudo que aparece na tela vem de um **evento real** do Claude Code
   (via hooks) ou do **modo simulação**. A animação deriva do estado, nunca o contrário.
2. **Fonte única de verdade = backend (StateStore).** O frontend só desenha o que o estado diz.
3. **Aprovação é observacional.** O hook **não bloqueia** o Claude. A bandeja só **avisa e roteia**;
   a decisão acontece no **terminal real** do agent (xterm).
4. **Preservar, não substituir.** A UI pixel-art (5 telas) e a estética já existem — só evoluir e refinar.
5. **Contrato de IPC é sagrado.** Backend e frontend compartilham o mesmo contrato, byte a byte.
6. **Modo simulação sempre vivo.** Mesmos canais de IPC dos eventos reais — dá pra demonstrar tudo sem
   nenhum `claude` rodando.

---

## 🧱 STACK (decidida — marcada pra revisão)

- **Electron** (reaproveita a UI React/web no renderer).
- **`node-pty`** para abrir terminais reais e spawnar o `claude`.
- **`xterm.js`** no renderer para exibir o terminal.
- **IPC tipado** (`ipcMain.handle` / `webContents.send`).
- **Servidor HTTP local** (`http` puro ou `express`) para receber os **hooks**.
- **Estado em memória + persistência leve** (JSON ou `better-sqlite3`) para a timeline.
- `[REVISAR]` Alternativa futura: **Tauri** (Rust). Não agora — manter o backend **isolado atrás de
  interfaces** pra trocar Electron→Tauri depois sem reescrever a orquestração.

### Estrutura de pastas (layering)

```
core/        → lógica agnóstica de agente + contrato de mensagens (SoT do protocolo)
server/      → HookServer, EventIngestor, StateStore, persistência, CostTracker
adapters/
  electron/  → janela, PTYs (node-pty), spawn do claude, ponte IPC
webview-ui/  → a UI pixel-art (o design) — só consome o estado, não conhece o claude
```

---

## 🗺️ AS 5 TELAS (visão de produto)

1. **Dashboard** — visão geral de todos os agents (cards de status + lista).
2. **Sala Principal** — ambiente 2D onde os agents circulam, trabalham e interagem.
3. **Sala de Reunião** — colaboração (Sprint Planning): chat, notas, decisões.
4. **Detalhes do Agent** — painel com info, tarefas, histórico e logs.
5. **Editor de Ambientes** — ferramenta para criar/personalizar os ambientes 2D.

---

## 📚 ÍNDICE DOS ARQUIVOS

- **[[01 - subagents - Especificacao Visual]]** → o "como é / o que aparece": personagens (sprites),
  ambientes 2D e o layout das 5 telas. Contém as **3 imagens** de referência (transcritas em texto).
- **[[02 - subagents - Especificacao Tecnica]]** → o "como funciona / como construir": **contrato de
  IPC canônico** + os 3 blocos de implementação (**Backend**, **Frontend**, **Hooks**) + critérios de
  aceitação.

---

## 🖼️ IMAGENS DO VAULT (arraste pra cá com estes nomes exatos)

Para os embeds `![[...]]` funcionarem no Obsidian, coloque as 3 imagens no vault com **estes nomes**:

| Imagem original | Nome no vault |
|---|---|
| Sistemática de Personagem Pixel Art | `subagents-sprites-personagem.png` |
| Documento Técnico — Plataforma subagents | `subagents-spec-plataforma.png` |
| Sistemática de Ambientes 2D Pixel Art | `subagents-ambientes-2d.png` |

---

## 🪜 COMO ATACAR (ordem de trabalho)

1. **Backend Fase 0** → app Electron mínimo carregando a UI + `StateStore` + `IpcBridge` + `sim:toggle`.
2. **Frontend Fase 0** → cabear a UI ao store alimentado por IPC (modo simulação já demonstra tudo).
3. **Hooks Fase 1** → install/uninstall idempotente do `settings.json` com fixtures.
4. **Backend Fase 1 + Frontend Fase 1** → agents reais + **bandeja observacional** (o maior valor).
5. Avançar fase a fase, **mostrando rodando antes de seguir**.

> Detalhes de cada fase estão em **[[02 - subagents - Especificacao Tecnica]]**.
