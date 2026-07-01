# Restauration Runbook

This runbook describes the recovery of the Odoo stack after a full loss of containers and volumes.

## What Must Exist First

- A backup archive in `apps/backup/` with a name such as `backup_YYYYMMDD_HHMMSS.tar.gz`
- A local `apps/.env` file
- Docker Desktop running on the machine

## Recovery Steps

1. Stop the stack and remove the volumes:
   ```powershell
   docker compose --env-file apps\.env -f apps\docker-compose.yml down -v
   ```
2. Start only PostgreSQL:
   ```powershell
   docker compose --env-file apps\.env -f apps\docker-compose.yml up -d db
   ```
3. Extract the most recent backup archive into a temporary folder:
   ```powershell
   $archive = Get-ChildItem apps\backup\backup_*.tar.gz | Sort-Object LastWriteTime -Descending | Select-Object -First 1
   tar -xzf $archive.FullName -C C:\tmp\odoo-restore
   ```
4. Restore the PostgreSQL dump:
   ```powershell
   Get-Content C:\tmp\odoo-restore\odoo.sql | docker compose --env-file apps\.env -f apps\docker-compose.yml exec -T db psql -U odoo -d odoo_db
   ```
5. Start Odoo and Nginx:
   ```powershell
   docker compose --env-file apps\.env -f apps\docker-compose.yml up -d odoo nginx
   ```
6. Restore the filestore into the Odoo container:
   ```powershell
   docker cp C:\tmp\odoo-restore\filestore\. apps-odoo-1:/var/lib/odoo/filestore/
   ```
7. Verify the application:
   ```text
   http://localhost:8069
   http://erp.local
   ```

## Validation Checklist

- Odoo reaches the restored database.
- The Sales app is still installed.
- The filestore is present after restart.
- `http://erp.local` returns the Odoo login page.

## Notes

If the SQL restore reports duplicate rows because the database was not fully cleaned, repeat the process from `down -v` and restore into a fresh database volume.
