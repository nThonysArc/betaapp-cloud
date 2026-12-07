#!/usr/bin/env bash
# Mide RTO de restauracion y filas perdidas (RPO observado). SOLO en el entorno local de pruebas.
# Ejecutar con Git Bash desde la raiz del repo: bash tests/falla/backup_restore.sh
set -eu
# Lee el nombre de la base y el usuario desde .env (asi funciona con cualquier POSTGRES_DB)
DB=$(grep -E '^POSTGRES_DB=' .env | cut -d= -f2- | tr -d '\r')
PGU=$(grep -E '^POSTGRES_USER=' .env | cut -d= -f2- | tr -d '\r')
mkdir -p backups
PSQL="docker compose exec -T postgres psql -U $PGU -d $DB -At"

echo "== 1. Backup manual (t0) =="
T_BACKUP=$(date +%s)
docker compose exec -T postgres pg_dump -U "$PGU" -Fc "$DB" > backups/manual_$T_BACKUP.dump
BASE=$($PSQL -c "SELECT count(*) FROM corte;")
echo "filas en corte al hacer el backup: $BASE"

echo "== 2. Registre 2 cortes desde la aplicacion (http://localhost:8081) y pulse Enter =="
read -r _
ANTES=$($PSQL -c "SELECT count(*) FROM corte;")
echo "filas antes del incidente: $ANTES"

echo "== 3. Incidente: borrar datos de la tabla corte (entorno de pruebas) =="
T_INC=$(date +%s)
$PSQL -c "TRUNCATE corte CASCADE;"

echo "== 4. Restauracion =="
docker compose stop backend
docker compose exec -T postgres pg_restore -U "$PGU" -d "$DB" --clean --if-exists < backups/manual_$T_BACKUP.dump
docker compose start backend
until [ "$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8081/healthz)" = "200" ]; do sleep 2; done
T_FIN=$(date +%s)

DESPUES=$($PSQL -c "SELECT count(*) FROM corte;")
echo "filas tras restaurar: $DESPUES"
echo "RTO de restauracion (incidente -> servicio sano): $((T_FIN-T_INC)) s"
echo "Filas perdidas (RPO observado): $((ANTES-DESPUES)) filas (cortes posteriores al backup)"
echo "Antiguedad del backup al momento del incidente: $((T_INC-T_BACKUP)) s"
