#!/usr/bin/env bash
# Uso (Git Bash): K6_USER=usuario K6_PASS=clave bash tests/carga/run_k6.sh 10 A_1replica_10vu
VUS="${1:-10}"; NOMBRE="${2:-corrida}"
docker run --rm -i -e K6_USER -e K6_PASS -e VUS="$VUS" -e BASE_URL=http://host.docker.internal:8081 grafana/k6 run - < tests/carga/carga.js | tee "tests/carga/resultados/$NOMBRE.txt"
