#!/usr/bin/env bash
# Mide cuantas peticiones fallan y cuanto tarda en volver una replica terminada a la fuerza.
# Ejecutar con Git Bash desde la raiz del repo: bash tests/falla/kill_replica.sh
set -u
URL="${1:-http://localhost:8081/healthz}"
docker compose up -d --scale backend=2 >/dev/null
sleep 5
CID=$(docker compose ps -q backend | head -1)
echo "Replica a terminar: $CID"

# Sonda en segundo plano: una peticion cada 0,2 s; registra fallos con hora
( while true; do
    code=$(curl -s -o /dev/null -m 2 -w "%{http_code}" "$URL")
    [ "$code" != "200" ] && echo "$(date +%H:%M:%S) FALLO http=$code"
    sleep 0.2
  done ) > tests/falla/sonda_fallos.log &
SONDA=$!

T0=$(date +%s)
docker kill "$CID" >/dev/null
echo "kill a las $(date +%H:%M:%S)"

# Espera hasta que el contenedor vuelva a estar healthy (si no se reinicia solo, usar: docker compose up -d)
# Docker no reinicia solo un contenedor terminado con "docker kill": se recupera con "compose up" (recuperacion manual)
sleep 5
if [ "$(docker inspect -f '{{.State.Running}}' "$CID" 2>/dev/null)" != "true" ]; then
  echo "La replica NO se reinicio sola; recuperacion manual: docker compose up -d"
  docker compose up -d --scale backend=2 >/dev/null
fi
# Espera hasta 3 minutos a que la replica este healthy
for i in $(seq 1 180); do
  [ "$(docker inspect -f '{{.State.Health.Status}}' "$CID" 2>/dev/null)" = "healthy" ] && break
  sleep 1
done
T1=$(date +%s)
sleep 3
kill $SONDA 2>/dev/null
echo "RTO de la instancia (kill -> healthy): $((T1-T0)) s"
echo "Peticiones fallidas percibidas por el usuario: $(wc -l < tests/falla/sonda_fallos.log)"
