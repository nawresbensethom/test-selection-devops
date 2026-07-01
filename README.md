# Test Selection DevOps

This repository contains a local-only Odoo deployment prepared for the RIF SAS DevOps selection test.

## Goal

The objective is to deploy Odoo with PostgreSQL in Docker, prove persistence, add an Nginx reverse proxy, run backups, and document the recovery process.

## Prerequisites

- Docker Engine v24+
- Docker Compose v2+
- Git v2+
- 4 GB RAM minimum
- 5 GB free disk space minimum

## Project Structure

- `apps/docker-compose.yml` for the full stack
- `apps/.env.example` for the expected environment variables
- `apps/backup.sh` for backup automation
- `apps/nginx/odoo.conf` for the reverse proxy
- `docs/restauration.md` for the restore runbook
- `docs/journal-ia.md` for the AI usage log

## Start the Stack

1. Copy `apps/.env.example` to `apps/.env`.
2. Update the passwords if needed.
3. Start the stack with `docker compose --env-file apps/.env -f apps/docker-compose.yml up -d`.
4. Open `http://localhost:8069` to access Odoo directly.
5. Open `http://localhost` or `http://erp.local` to test the proxy.

## Backup and Restore

- Run `bash apps/backup.sh` to create a timestamped archive.
- The archive is written under `apps/backup/` in this Windows-friendly version.
- Follow `docs/restauration.md` to restore the database and filestore after a crash.

## Notes

- `apps/.env` is ignored by Git on purpose.
- The deployment uses named volumes for PostgreSQL and the Odoo filestore.
- Odoo is configured with a master password so the database manager works during setup.
