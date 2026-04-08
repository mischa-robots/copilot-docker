# GitHub Copilot CLI Docker

A self-contained Docker Compose setup for
[GitHub Copilot CLI](https://docs.github.com/en/copilot/how-tos/copilot-cli/set-up-copilot-cli/install-copilot-cli),
based on **Ubuntu 24.04** with Node.js LTS, Python 3, and Rust.

---

## Files

```
.
├── Dockerfile           # Ubuntu 24.04 + Node.js LTS + Python 3 + Rust + Copilot CLI
├── docker-compose.yml   # Compose service definition + PostgreSQL
├── workspace/           # Your project files (mounted into the container)
├── copilot-config/      # Persistent Copilot CLI auth config (create before first run)
└── README.md
```

---

## Quick Start

### 1. Create the required host directories

```bash
mkdir -p workspace copilot-config
```

The `copilot-config` directory persists your GitHub Copilot CLI login across
container restarts and rebuilds. Creating it manually ensures it has the correct
ownership (if Docker creates it, it will be owned by root).

### 2. Build and start

```bash
docker compose up --build -d
```

### 3. Open a shell inside the container

```bash
docker compose exec -it copilot-dev bash
```

### 4. Log in to GitHub Copilot CLI (first time only)

```bash
github-copilot-cli auth login
```

This will display a device code. Open the URL shown in your browser, enter the
code, and authorize the app. The token is stored in `./copilot-config` on the
host and survives rebuilds.

### 5. Start using Copilot CLI

```bash
# Explain a shell command
ghcs "find all files larger than 100MB"

# Suggest a git command
ghcg "undo my last commit but keep the changes"

# Ask a general question
ghce "what does the grep -r flag do"
```

---

## Installed Tooling

| Tool | Version | Notes |
|---|---|---|
| Ubuntu | 24.04 LTS | Base image |
| Node.js | LTS (latest) | Via NodeSource |
| npm | Bundled with Node | Package manager |
| pnpm | Latest | Via corepack |
| yarn | Stable | Via corepack |
| Python 3 | System | + pip + venv |
| Rust | Latest stable | Via rustup |
| GitHub Copilot CLI | Latest | Via npm |

---

## PostgreSQL

The Compose file includes a PostgreSQL service for local development:

| Setting | Value |
|---|---|
| Host | `localhost` (host network mode) |
| Port | `5432` |
| Database | `quest_db` |
| User | `quest_user` |
| Password | `quest_passw0rd` |

Data is persisted in the `pgdata` Docker volume and survives container restarts.

> **Note:** Change the default credentials before using this in any shared or
> production environment.

---

## Auth Persistence

The Compose file mounts `./copilot-config` into the container at
`/home/ubuntu/.config`. This means:

- You only need to run `github-copilot-cli auth login` **once**
- Auth survives `docker compose down` and `docker compose up --build`
- Auth is **not** baked into the image

---

## Useful Commands

```bash
# Start (detached)
docker compose up -d

# Open interactive shell
docker compose exec -it copilot-dev bash

# Stop containers
docker compose stop

# Stop and remove containers
docker compose down

# Rebuild after Dockerfile changes
docker compose up --build -d

# Remove everything including volumes (⚠️ deletes PostgreSQL data)
docker compose down -v
```

---

## Updating GitHub Copilot CLI

Rebuild the container — npm will pull the latest version of the CLI during the
build:

```bash
docker compose up --build -d
```

---

## MIT License

Copyright (c) 2026 Michael Schaefer <https://github.com/mischa-robots/copilot-docker>
