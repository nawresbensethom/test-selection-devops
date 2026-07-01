# Journal IA

## Prompt 1

- Prompt used: "Create a Docker Compose stack for Odoo 17 + PostgreSQL 15 with a private database network, persistent volumes, and an Nginx reverse proxy."
- What the AI generated: a working multi-service compose setup with named volumes and a proxy config.
- What I modified: I adapted the file layout to match the selection test and kept the configuration simple enough to explain orally.
- Why: the evaluation rewards a deployment that is understandable, reproducible, and easy to defend.

## Prompt 2

- Prompt used: "Write a Bash backup script that runs pg_dump through docker exec, archives the Odoo filestore, names the file with a timestamp, and logs to /var/log/backup.log."
- What the AI generated: a timestamped backup script that captures both the database and filestore.
- What I modified: I made the output paths configurable so the script could also run on the Windows machine used for testing.
- Why: the script needed to work in my local environment without changing the backup logic itself.

## Prompt 3

- Prompt used: "Draft a restore runbook that recreates the stack after docker compose down -v and restores both the SQL dump and filestore."
- What the AI generated: a clear restore sequence from backup archive to working Odoo.
- What I modified: I reordered the recovery into smaller steps and used commands that match the actual local workflow.
- Why: a recovery document is only useful if another person can follow it without guessing the next step.

## What I Learned

Today I reinforced that a reliable Odoo recovery needs both the PostgreSQL dump and the filestore, not just one of them.
