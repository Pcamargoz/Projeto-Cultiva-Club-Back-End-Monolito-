# NeoEnergy — Frontend

Frontend da plataforma **NeoEnergy**, SaaS de gestão inteligente residencial cobrindo energia
solar, irrigação, qualidade do solo e automações.

> **Status:** todas as 9 telas do mockup entregues (fundação + dados ambientais + operacionais).
> Camada de dados ainda usa constantes inline em cada página — backend real é o próximo passo.

## Pré-requisitos

- **Node 18+** (testado em Node 24)
- **npm 10+**

## Setup

```bash
npm install
cp .env.example .env   # opcional — só precisa quando o backend real existir
```

## Comandos

| Comando | O que faz |
|---|---|
| `npm run dev` | Inicia o servidor de desenvolvimento Vite (http://localhost:5173) |
| `npm test` | Roda os smoke tests com Vitest |
| `npm run test:watch` | Modo watch dos testes |
| `npm run build` | Type-check + build de produção |
| `npm run lint` | Lint do código com ESLint |
| `npm run typecheck` | Type-check isolado (`tsc --noEmit`) |
| `npm run format` | Roda Prettier em `src/` |

## Variáveis de ambiente

Copie `.env.example` para `.env` e ajuste conforme o ambiente. Variáveis suportadas:

| Variável | Descrição | Default |
|---|---|---|
| `VITE_API_BASE_URL` | Base URL do backend que vai substituir as constantes inline em cada página. | `http://localhost:8080/api` |

Hoje os dados visuais são **constantes inline** dentro de cada página (`Dispositivos.tsx`,
`Historico.tsx`, `Configuracoes.tsx`, etc.). Quando o backend estiver disponível, basta
trocar a constante por `useEffect` + `fetch(\`${import.meta.env.VITE_API_BASE_URL}/...\`)` —
o restante do componente (layout, estados de loading visual, ações) continua igual.

## Fluxo manual de verificação

1. `npm run dev`
2. Acesse `/` — landing carrega
3. Clique em **Criar conta** → vai para `/cadastro`
4. Clique em **Começar grátis** (ou **Experimentar 7 dias**) → cria uma sessão mock e vai para
   `/app/dashboard` (placeholder "Em construção")
5. Clique em **Sair** → volta para `/login`
6. Acesse `/app/dashboard` sem logar → redireciona para `/login`
7. Use o **toggle de tema** (sol/lua) no header → tudo muda dark/light e persiste no reload
8. Acesse `/_kitchensink` para ver todos os primitives nos dois temas

## Estrutura

```
src/
  app/                router, App, RequireAuth
  pages/              uma por tela do mockup (1-9 no total)
                        - Landing.tsx, Login.tsx, Cadastro.tsx (Agent 1)
                        - _Kitchensink.tsx (rota oculta de referência)
                        - DashboardPlaceholder.tsx (será substituída pelo Agent 2)
  components/
    ui/               primitives (Button, Card, Input, Tabs, Switch, Badge, ...)
    Logo.tsx          marca NeoEnergy
    ThemeToggle.tsx   botão sol/lua
    layout/           [Agent 2] AppShell, Sidebar, Topbar
    charts/           [Agent 2] wrappers Recharts tematizados
    domain/           [Agent 2/3] KPICard, DeviceRow, EventTimelineItem, PlanCard
  hooks/              useAuth, useTheme
  stores/             authStore, themeStore, uiStore (Zustand)
  services/           authService (mock; troca por http real é isolada nesta camada)
  styles/             tokens.css (CSS vars dark + light), globals.css
  lib/                cn (clsx + tailwind-merge)
  test/               setup do Vitest + RTL
  __tests__/          smoke tests por página
```

## Design system

- Tokens em `src/styles/tokens.css`, expostos como CSS variables (`--bg-primary`,
  `--accent`, etc.) e consumidos pelo Tailwind via `tailwind.config.ts`.
- Tema é trocado mudando o atributo `data-theme` no `<html>` (gerenciado por `useTheme`).
- Fonte: **Inter** (Google Fonts).
- Acento: verde-lima neon `#B8F23C` (dark) / verde mais escuro `#6FB910` (light).

## Roadmap

| Agente | Entrega |
|---|---|
| **1 — Fundação** (este) | Scaffold + design system + Landing + Login/Cadastro + auth mock |
| **2 — Dados ambientais** | AppShell, Dashboard, Energia Solar, Irrigação, Solo + gráficos |
| **3 — Operacional + HTTP** | Dispositivos, Histórico, Configurações + camada HTTP real |

## Próximos passos (backend)

A camada visual está fechada. Falta o backend cobrir:

- **Auth real:** login, cadastro, refresh — hoje `authService.ts` mocka tudo via localStorage.
- **Dispositivos:** listar (`GET /devices`), pareamento (`POST /devices`), filtros por status.
- **Histórico:** stream de eventos por dispositivo/período (`GET /history?device=&period=`),
  alertas (`GET /alerts`).
- **Configurações:** perfil (`GET/PUT /me`), preferências (e-mail, push), troca de plano.
- **Dashboard / Solar / Irrigação / Solo:** todas as séries temporais (geração, consumo,
  umidade etc.) e KPIs do dia. Cada página tem uma constante `*_DATA` no topo que é a
  *shape* esperada da resposta.
- **Automações:** página é placeholder “Em breve” até o backend definir o motor de regras.

## Convenções

- Tudo em **pt-BR** (sem i18n).
- Conventional commits em pt-BR (`feat`, `fix`, `chore`, `docs`, `test`).
- TypeScript estrito; `npm run lint` e `npm run typecheck` precisam passar antes de mergear.
