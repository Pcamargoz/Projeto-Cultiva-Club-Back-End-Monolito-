# Docker Sistema Financeiro Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Criar uma configuracao Docker local para rodar frontend, backend, Postgres e pgAdmin do sistema financeiro.

**Architecture:** O Docker Compose orquestra quatro servicos: Postgres oficial, pgAdmin, backend Spring Boot construido em multi-stage build, e frontend React/Vite construido em Node e servido por nginx. As imagens proprias usam o repositorio Docker Hub `pcamargoz/teste-de-sistema-financeiro` com tags separadas para `backend` e `frontend`.

**Tech Stack:** Docker Compose, PostgreSQL 16 Alpine, pgAdmin 4, Java 21, Maven, Spring Boot, Node 20 Alpine, Vite, nginx Alpine.

## Global Constraints

- Nao alterar a logica existente do frontend ou backend.
- Usar arquivos novos de infraestrutura sempre que possivel.
- Rodar localmente em `http://localhost:5173` para o frontend e `http://localhost:8080` para o backend.
- Rodar pgAdmin localmente em `http://localhost:5050`.
- Manter o banco em volume Docker persistente.

---

### Task 1: Backend Docker Image

**Files:**
- Create: `FinanceiroByPcamargoz/FinanceiroByPcamargoz/Dockerfile`
- Create: `FinanceiroByPcamargoz/FinanceiroByPcamargoz/.dockerignore`

**Interfaces:**
- Consumes: projeto Maven Spring Boot existente.
- Produces: imagem `pcamargoz/teste-de-sistema-financeiro:backend`.

- [x] **Step 1: Create a multi-stage Dockerfile**

Use Maven with Java 21 for build and Eclipse Temurin Java 21 JRE for runtime.

- [x] **Step 2: Create backend .dockerignore**

Exclude build outputs, IDE folders, git metadata, logs, and env files.

- [ ] **Step 3: Build backend image**

Run: `docker compose build backend`

Expected: Docker builds the backend image successfully.

### Task 2: Frontend Docker Image

**Files:**
- Create: `FrontEnd-Financeiro-ByPcamargoz/Front End Financeiro By Pcamargoz/Sistema financeiro proprio/design_handoff_sistema_financeiro/app/Dockerfile`
- Create: `FrontEnd-Financeiro-ByPcamargoz/Front End Financeiro By Pcamargoz/Sistema financeiro proprio/design_handoff_sistema_financeiro/app/nginx.conf`
- Create: `FrontEnd-Financeiro-ByPcamargoz/Front End Financeiro By Pcamargoz/Sistema financeiro proprio/design_handoff_sistema_financeiro/app/.dockerignore`

**Interfaces:**
- Consumes: projeto Vite/React existente.
- Produces: imagem `pcamargoz/teste-de-sistema-financeiro:frontend`.

- [x] **Step 1: Create frontend Dockerfile**

Use Node 20 for `npm ci` and `npm run build`, then serve `dist` with nginx.

- [x] **Step 2: Create nginx SPA config**

Use `try_files $uri $uri/ /index.html` so React Router pages reload correctly.

- [x] **Step 3: Create frontend .dockerignore**

Exclude `node_modules`, `dist`, logs, local env files, and TypeScript build info.

- [ ] **Step 4: Build frontend image**

Run: `docker compose build frontend`

Expected: Docker builds the frontend image successfully.

### Task 3: Compose, pgAdmin And Documentation

**Files:**
- Create: `docker-compose.yml`
- Create: `DOCKER.md`

**Interfaces:**
- Consumes: backend and frontend Dockerfiles.
- Produces: one local command to run the whole stack and a pgAdmin panel for inspecting the database.

- [x] **Step 1: Create docker-compose.yml**

Define `postgres`, `backend`, and `frontend` services with local ports, persistent volume, and environment defaults.

- [x] **Step 2: Use non-default local test secrets**

Set local Compose defaults for `JWT_SECRET` and `PIERRE_ENC_SECRET` that differ from the application development defaults, so the `prod` profile fail-fast validator allows local Docker boot.

- [x] **Step 3: Add pgAdmin service**

Add `dpage/pgadmin4:8` on port `5050`, with login defaults `admin@pcamargoz.com` and `admin123`, backed by a persistent Docker volume.

- [x] **Step 4: Create Docker instructions**

Document `docker compose up --build`, `docker compose down`, `docker compose down -v`, pgAdmin login, database connection values, and Docker Hub push commands.

- [ ] **Step 5: Validate compose config**

Run: `docker compose config`

Expected: Docker Compose prints the resolved configuration without errors.
