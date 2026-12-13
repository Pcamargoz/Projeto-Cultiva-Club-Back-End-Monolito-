# NeoEnergy — Frontend Design Spec

**Data:** 2026-05-25
**Autor:** Pedro (com Claude)
**Status:** Aprovado para implementação

## Contexto

NeoEnergy é uma plataforma SaaS de gestão inteligente residencial cobrindo energia solar, irrigação, qualidade do solo e automações. Backend está em desenvolvimento paralelo (microsserviços Spring). Este spec descreve o frontend completo das 9 telas do mockup fornecido, projetado para ser construído por 3 subagentes em sequência.

## Objetivos

- Entregar todas as 9 telas do mockup com fidelidade visual ao design dark premium (acentos verde-lima neon)
- Estruturar o código para que a substituição dos mocks pelo backend real seja uma alteração isolada na camada de services
- Permitir execução por 3 agentes sem conflitos de merge
- Suportar dark + light theme funcionais

## Não-objetivos (fora de escopo)

- Internacionalização (tudo pt-BR hardcoded)
- Dados em tempo real (polling/websocket) — gráficos consomem mock estático
- PWA, offline, otimização avançada de bundle
- Storybook (substituído por rota oculta `/_kitchensink`)
- E2E tests (apenas smoke tests por página)
- Auditoria WCAG completa (acessibilidade básica apenas)
- Integrações OAuth reais (Google/Apple/Facebook são botões visuais)
- Tela "Automações" completa (apenas placeholder "em breve")
- Fluxo "Esqueceu sua senha" (link existe, leva a placeholder)
- Cobertura ampla de testes / TDD

## Stack

| Camada | Tecnologia |
|---|---|
| Build | Vite + React 18 + TypeScript (strict) |
| Estilos | Tailwind CSS v3 + CSS variables para tokens |
| Roteamento | React Router v6 (BrowserRouter) |
| Estado global | Zustand (auth, theme, ui) |
| Gráficos | Recharts |
| Ícones | lucide-react |
| Animações | Framer Motion (microinterações em cards) |
| Variantes de classe | class-variance-authority (cva) |
| Toasts | sonner |
| Tests | Vitest + React Testing Library (smoke por página) |
| Lint/Format | ESLint + Prettier |

## Arquitetura

### Estrutura de pastas

```
src/
  app/                      router, providers
  pages/                    uma por tela (1-9) + Automacoes placeholder + _Kitchensink
  components/
    layout/                 AppShell, Sidebar, Topbar
    ui/                     primitives (Button, Card, Input, Toggle, Tabs...)
    charts/                 wrappers Recharts tematizados
    domain/                 KPICard, DeviceRow, EventTimelineItem, PlanCard
  hooks/                    useAuth, useTheme, useAsync, useMediaQuery
  services/                 authService, solarService, soilService, irrigationService,
                            dashboardService, deviceService, historyService,
                            userService, http (wrapper genérico)
  mock/                     JSON com dados fake
  styles/                   tokens.css, globals.css
  types/                    User, Device, SolarReading, SoilReading, ...
  lib/                      utils (formatNumber, formatDate, cn)
```

### Camada de dados (mocks → backend)

- Cada service exporta funções tipadas: `fetchSolarMetrics(): Promise<SolarMetrics>`
- Implementação atual: `return Promise.resolve(mockJson)` com `setTimeout(300ms)` para simular latência
- Implementação futura: `return http.get('/solar/metrics')` usando `VITE_API_BASE_URL`
- Componentes consomem services via hook `useAsync<T>(fn)` que retorna `{ data, loading, error, retry }`
- Cada service tem JSDoc documentando o contrato esperado do endpoint para o time de backend

### Estado global (Zustand)

- `authStore` — `{ user, token, login(email, pwd), logout() }` — persiste token em localStorage
- `themeStore` — `{ theme: 'dark' | 'light', toggle() }` — persiste em localStorage
- `uiStore` — `{ sidebarOpen, setSidebarOpen }` — controla drawer mobile

**Dados de domínio (solar, solo, etc.) NÃO entram em store global.** Cada página mantém estado local via `useAsync` para facilitar troca pelo backend.

### Roteamento

**Rotas públicas (sem AppShell):**
- `/` → Landing (tela 01)
- `/login` → Login (tela 02, aba Entrar)
- `/cadastro` → Cadastro (tela 02, aba Criar conta)

**Rotas autenticadas (dentro de `<AppShell>`, protegidas por `<RequireAuth>`):**
- `/app` → redirect `/app/dashboard`
- `/app/dashboard` → tela 03
- `/app/solar` → tela 04
- `/app/irrigacao` → tela 05
- `/app/solo` → tela 06
- `/app/dispositivos` → tela 07
- `/app/historico` → tela 08
- `/app/automacoes` → placeholder "em breve"
- `/app/configuracoes` → tela 09
- `/_kitchensink` → rota oculta com showcase de todos os primitives (dev only)

**`<RequireAuth>`:** lê `authStore.token`. Ausente → `<Navigate to="/login" replace />`. Presente → `<Outlet />`.

**Auth fake:** qualquer email/senha válida no formulário é aceita, gera token mock `mock-jwt-<timestamp>` e grava em localStorage. Quando backend chegar, basta trocar a implementação de `authService.login()`.

## Design System

### Cores (dark base — tema principal)

```
--bg-primary:    #0A0F0A   fundo geral
--bg-surface:    #111811   cards
--bg-elevated:   #1A2420   hover, inputs
--border:        #1F2D27
--border-strong: #2A3D33

--accent:        #B8F23C   verde-lima neon (CTAs, valores destacados)
--accent-hover:  #A3DD2A
--accent-soft:   rgba(184,242,60,0.12)   badges, fills de gráfico

--text-primary:  #E8F0E5
--text-muted:    #8FA396
--text-subtle:   #5C6E63

--success: #4ADE80
--warning: #FACC15
--danger:  #F87171
--info:    #60A5FA
```

### Cores (light — mesma estrutura via `[data-theme="light"]`)

```
--bg-primary:    #F5F7F4
--bg-surface:    #FFFFFF
--bg-elevated:   #EEF2EC
--border:        #DCE3D9
--border-strong: #BFCBB8

--accent:        #6FB910   mais escuro que o dark p/ contraste
--accent-hover:  #5DA00C
--accent-soft:   rgba(111,185,16,0.10)

--text-primary:  #0F1A12
--text-muted:    #4F5D52
--text-subtle:   #7B8B7F
```

### Tipografia

- **Família:** Inter (Google Fonts)
- **Escala (px):** 12 / 13 / 14 / 16 / 20 / 28 / 36 / 48
- **Display (números grandes ex. "7.48 kWh"):** Inter peso 600, tracking apertado (-0.02em)

### Espaçamento e formas

- **Spacing:** escala Tailwind padrão (base 4px)
- **Radii:** `rounded-xl` (12px) cards, `rounded-lg` (8px) inputs/botões, `rounded-full` badges/avatares
- **Sombras:** sutis (`shadow-[0_1px_0_rgba(255,255,255,0.03)_inset]`) — apenas dão profundidade no dark

### Componentes UI base (`components/ui/`)

Todos com variantes via `cva`:
- `Button` — variants: primary, secondary, ghost, link
- `Card` + `CardHeader`, `CardTitle`, `CardContent`
- `Input`, `PasswordInput`
- `Toggle` / `Switch`
- `Badge` — status online/offline/alerta
- `Avatar`
- `Tabs` — usado em Histórico e Configurações
- `Select`
- `DateRangePicker` — filtros dos gráficos
- `Modal` — usado em "Adicionar dispositivo"
- `Skeleton` — estados de loading

### Componentes de domínio (`components/domain/`)

- `KPICard` — ícone + label + valor display + sublinha + sparkline opcional. 3 variants: simples, with-chart, with-gauge
- `DeviceRow` — linha da listagem de dispositivos (status, modelo, bateria, ações)
- `EventTimelineItem` — item da timeline do Histórico
- `PlanCard` — cartões de planos Normal/Pro (reutilizado em Cadastro e Configurações)

### Componentes de gráfico (`components/charts/`)

Wrappers Recharts já tematizados com tokens:
- `LineChartCard` — Geração de Energia, Histórico de Umidade
- `BarChartCard` — Histórico Diário, Histórico de Irrigação
- `DonutChartCard` — Distribuição autoconsumo/exportada
- `GaugeCard` — Umidade 68%, pH, etc.

Todos aceitam prop `period` ('dia' | 'semana' | 'mes' | 'ano') e re-renderizam com dataset correspondente.

## Layout

### AppShell (telas 03–09)

```
┌─────────────────────────────────────────────────────────┐
│ Sidebar (240px)  │  Topbar (header com data/local)      │
│                  ├──────────────────────────────────────┤
│  NeoEnergy logo  │                                      │
│  ─────────────── │   Page content (scroll independente) │
│  Visão Geral     │                                      │
│  Energia Solar   │                                      │
│  ...             │                                      │
│  Configurações   │                                      │
│  ─────────────── │                                      │
│  [avatar] Olá!   │                                      │
└──────────────────┴──────────────────────────────────────┘
```

### Sidebar

- 240px fixa em desktop (≥1024px)
- Item ativo: fundo `--accent-soft`, borda esquerda accent
- Item inativo: texto muted, ícone outline
- Mobile (<1024px): vira drawer off-canvas acionado por hamburger no Topbar

### Topbar

- Direita: clima atual + cidade + data (ex. "20°C / São Paulo, SP / 20 de Maio, 2024 - 10:30")
- Esquerda em mobile: hamburger + título da página

### Responsividade — escopo

- **Foco principal:** desktop ≥1280px
- **Tablet/Mobile:** funcional (sidebar vira drawer, grid de KPIs vira 1 coluna, gráficos full-width). Sem polish pixel-perfect.

## Tratamento de erros

- Services lançam `ApiError { code: string, message: string }`
- Hook `useAsync<T>(fn)` uniformiza `{ data, loading, error, retry }`
- 3 estados visuais por seção de dados:
  - **Loading:** Skeleton no formato do conteúdo (não spinner genérico)
  - **Empty:** Ilustração leve + mensagem ("Nenhum dispositivo cadastrado")
  - **Error:** Card discreto com "Não foi possível carregar" + botão "Tentar novamente"
- Toast global (sonner) para feedback de ações (salvar, deletar, conectar)

## Acessibilidade (mínimo viável)

- Todos os botões/inputs com label ou aria-label
- Foco visível com `outline` accent
- Contraste verificado (`text-subtle` em fundo de card pode precisar ajuste)
- Toggle de tema com `aria-pressed`

## Testes

- 1 teste de smoke por página com Vitest + RTL ("renderiza sem crash com mock padrão") — ~9 testes
- Type-check (`tsc --noEmit`) e ESLint como gate em cada agente

## Divisão dos 3 Subagentes (sequencial)

Cada agente trabalha em git worktree isolada e tem seu merge na main antes do próximo começar.

### Agent 1 — Fundação: Design System + Landing + Auth

**Entrega:**
- Scaffold Vite + TS + Tailwind + Router + Zustand + ESLint + Prettier
- `tailwind.config.ts` com todos os tokens
- `src/styles/tokens.css` (CSS vars dark/light)
- `src/components/ui/*` — primitives completos
- `src/hooks/useTheme.ts` + `themeStore`
- `src/hooks/useAuth.ts` + `authStore` (login fake)
- `src/pages/Landing.tsx` (tela 01)
- `src/pages/Login.tsx` + `src/pages/Cadastro.tsx` (tela 02)
- `src/app/router.tsx` — rotas públicas + placeholder em `/app/*`
- `src/services/authService.ts` (mock)
- `src/pages/_Kitchensink.tsx` — showcase de todos os primitives
- README explicando setup

**NÃO toca:** AppShell, páginas internas, gráficos.

**Critério de pronto:**
- `npm run dev` mostra landing → click "Criar conta" → cadastro → submit → redireciona `/app/dashboard` (placeholder "Em construção")
- Toggle de tema funciona em telas 01–02
- `npm test` (smoke das 3 telas) e `npm run lint` passam

### Agent 2 — Núcleo de dados ambientais

**Entrega:**
- `src/components/layout/AppShell.tsx`, `Sidebar.tsx`, `Topbar.tsx`
- `src/components/domain/KPICard.tsx` (variants: simples, with-chart, with-gauge)
- `src/components/charts/*` — LineChartCard, BarChartCard, DonutChartCard, GaugeCard
- `src/pages/Dashboard.tsx` (tela 03)
- `src/pages/EnergiaSolar.tsx` (tela 04)
- `src/pages/Irrigacao.tsx` (tela 05)
- `src/pages/Solo.tsx` (tela 06)
- Mocks: `mock/solar.json`, `mock/soil.json`, `mock/irrigation.json`, `mock/dashboard.json`
- Services: `solarService`, `soilService`, `irrigationService`, `dashboardService`
- Hook `useAsync`

**Critério de pronto:**
- 4 telas internas renderizam idênticas à imagem
- Gráficos animam ao carregar
- Filtros (Dia/Semana/Mês/Ano) trocam dataset
- KPIs respondem a hover
- Smoke tests + lint + type-check passam

### Agent 3 — Operacional + camada HTTP

**Entrega:**
- `src/components/domain/DeviceRow.tsx`
- `src/components/domain/EventTimelineItem.tsx`
- `src/components/domain/PlanCard.tsx`
- `src/pages/Dispositivos.tsx` (tela 07) — com modal "Adicionar dispositivo"
- `src/pages/Historico.tsx` (tela 08) — tabs Resumo/Eventos/Alertas + date range + paginação
- `src/pages/Configuracoes.tsx` (tela 09) — tabs Perfil/Residências/Notificações/Sistema/Plano
- `src/pages/Automacoes.tsx` — placeholder
- Mocks: `mock/devices.json`, `mock/history.json`, `mock/settings.json`
- Services: `deviceService`, `historyService`, `userService`
- `src/services/http.ts` — wrapper genérico com `VITE_API_BASE_URL`
- `.env.example`
- `docs/HANDOFF.md` listando endpoints esperados pelo backend

**Critério de pronto:**
- Todas as 9 telas navegáveis pela sidebar
- Toggle de tema funciona em todas
- Login → logout → login funciona
- Modal de adicionar dispositivo abre/fecha
- "Salvar alterações" em Configurações mostra toast de sucesso
- Smoke tests + lint + type-check passam

## Riscos e mitigações

| Risco | Mitigação |
|---|---|
| Agent 2/3 precisa de primitive que Agent 1 esqueceu | Rota `/_kitchensink` mostra tudo o que existe — Agent 2/3 consulta antes de duplicar |
| Tokens de design mudam após Agent 1 entregar | Tokens centralizados em `tokens.css` + Tailwind config — alteração propaga sem refactor |
| Contrato de mock ≠ contrato real do backend | Cada service tem JSDoc descrevendo o contrato. Backend valida antes de integrar |
| Light theme fica feio em algum gráfico | Agent 2 testa Light em todos os charts ao finalizar |

## Configuração do projeto

- `tsconfig.json` strict
- ESLint + Prettier (config compartilhada)
- `vite.config.ts` com alias `@/*` → `src/*`
- `.editorconfig`
- `.env.example` com `VITE_API_BASE_URL`
- `docs/` com este spec e `HANDOFF.md` (gerado pelo Agent 3)
