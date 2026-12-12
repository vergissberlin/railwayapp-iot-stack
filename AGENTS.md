# AGENTS.md

## Purpose
This file defines template-specific agent conventions for this Railway app.

## Scope
These rules apply to `railwayapp-iot-stack`. The workspace root `AGENTS.md` also applies.

## Conventions
- One directory per Railway service (`mosquitto`, `telegraf`, `influxdb`, `grafana`, `nodered`), each with its own `Dockerfile` and `railway.toml`; the Railway root directory is the service directory.
- Pin all image versions in the Dockerfile `ARG version=...` (Renovate updates them).
- Never hard-code secrets; use Railway variables and references (`${{Service.VAR}}`).
- Use Conventional Commits in English. Keep all documentation in English.
- When adding new variables, update `docker-compose.yml`, `.env.example` and the README table.

## Railway Checks
- Keep `railway.toml` consistent with runtime behavior (healthcheck paths, `requiredMountPath`).
- Run `docker compose up --build` and `tests/integration.sh` after changes.
- Mosquitto must always require authentication; the Railway TCP proxy maps to 1883.
