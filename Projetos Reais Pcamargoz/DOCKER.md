# Docker - Sistema Financeiro

Este setup sobe o sistema localmente com tres containers:

- `frontend`: React/Vite servido por nginx em `http://localhost:5173`
- `backend`: Spring Boot em `http://localhost:8080`
- `postgres`: banco local em `localhost:5432`
- `pgadmin`: painel para visualizar o Postgres em `http://localhost:5050`

## Rodar localmente

Na pasta raiz `Projetos Reais Pcamargoz`, execute:

```powershell
docker compose up --build
```

Depois acesse:

```text
http://localhost:5173
```

Para parar os containers:

```powershell
docker compose down
```

Para apagar tambem os dados do banco local:

```powershell
docker compose down -v
```

## Variaveis uteis

O `docker-compose.yml` ja tem defaults para teste local. Se quiser sobrescrever, crie um arquivo `.env` na raiz:

```dotenv
POSTGRES_DB=financeiro
POSTGRES_USER=postgres
POSTGRES_PASSWORD=postgres
POSTGRES_PORT=5432

BACKEND_PORT=8080
FRONTEND_PORT=5173
VITE_API_BASE_URL=http://localhost:8080
PGADMIN_PORT=5050
PGADMIN_DEFAULT_EMAIL=admin@pcamargoz.com
PGADMIN_DEFAULT_PASSWORD=admin123

JWT_SECRET=financeiro-docker-local-jwt-secret-change-me-2026
PIERRE_ENC_SECRET=ZmluYW5jZWlyby1kb2NrZXItbG9jYWwta2V5LTAwMDE=
CORS_ALLOWED_ORIGINS=http://localhost:5173,http://127.0.0.1:5173
```

Esses segredos sao apenas para teste local. Para publicar de verdade, gere valores novos.

## Visualizar banco no pgAdmin

Suba os containers:

```powershell
docker compose up -d
```

Acesse:

```text
http://localhost:5050
```

Login padrao:

```text
Email: admin@pcamargoz.com
Senha: admin123
```

Para registrar o servidor Postgres no pgAdmin, use:

```text
Name: Financeiro Local
Host name/address: postgres
Port: 5432
Maintenance database: financeiro
Username: postgres
Password: postgres
```

Dentro do Docker, o host do banco e `postgres`. Fora do Docker, pelo seu Windows/Postman/IDE, o banco fica em `localhost:5432`.

## Como os servicos se conectam

Frontend no navegador:

```text
VITE_API_BASE_URL=http://localhost:8080
```

Backend para o banco dentro do Docker:

```text
DB_URL=jdbc:postgresql://postgres:5432/financeiro
DB_USERNAME=postgres
DB_PASSWORD=postgres
```

Backend aceitando chamadas do frontend local:

```text
CORS_ALLOWED_ORIGINS=http://localhost:5173,http://127.0.0.1:5173
```

## Publicar no Docker Hub

O repositorio `pcamargoz/teste-de-sistema-financeiro` pode receber varias tags. Este compose usa duas:

```powershell
docker compose build
docker push pcamargoz/teste-de-sistema-financeiro:backend
docker push pcamargoz/teste-de-sistema-financeiro:frontend
```

Se quiser usar outro nome de tag:

```powershell
docker tag pcamargoz/teste-de-sistema-financeiro:backend pcamargoz/teste-de-sistema-financeiro:backend-v1
docker tag pcamargoz/teste-de-sistema-financeiro:frontend pcamargoz/teste-de-sistema-financeiro:frontend-v1
docker push pcamargoz/teste-de-sistema-financeiro:backend-v1
docker push pcamargoz/teste-de-sistema-financeiro:frontend-v1
```

## Observacao sobre hospedagem

Para hospedagem fora da sua maquina, ajuste `VITE_API_BASE_URL` para a URL publica do backend antes de construir o frontend. Exemplo:

```powershell
$env:VITE_API_BASE_URL="https://api.seu-dominio.com"
docker compose build frontend
```
