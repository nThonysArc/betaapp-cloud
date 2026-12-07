# BetaApp - Infraestructura, monitoreo y pruebas (Proyecto Final, Servicios Cloud 2026-2)

Repositorio de infraestructura de BetaApp (Complejo Agroindustrial Beta). Incorpora el backend
(Spring Boot) y el frontend (Angular) como submodulos y define el entorno reproducible con Docker Compose.

## Contenido
| Ruta | Proposito |
|---|---|
| `app/backend`, `app/frontend` | Codigo fuente (submodulos de Git) |
| `docker-compose.yml` | postgres, 2 replicas del backend, frontend, gateway nginx, Prometheus, Grafana, backup |
| `docker/gateway/default.conf` | Gateway: balanceo de /api, bloqueo de /actuator |
| `monitoring/` | prometheus.yml, alerts.yml, dashboard de Grafana |
| `tests/carga`, `tests/falla` | k6 y scripts de falla/recuperacion |
| `infra/` | Diseno de VPC (SIMULADO) |
| `docs/` | Informe y evidencias (docs/evidencias/E-xx) |
| `parches/` | Cambios a aplicar en los repos de backend y frontend |

## Requisitos
Docker Desktop (Compose v2) con 4 GB de RAM, Git y Git Bash o PowerShell.

## Ejecucion
```
git clone --recurse-submodules <URL de este repositorio>
cd betaapp-cloud
copy config\.env.example .env     # (Linux/Mac: cp) y completar valores propios
docker compose up -d --build
docker compose ps
```
* Aplicacion: http://localhost:8081
* Prometheus: http://localhost:9090 (Targets, Alerts)
* Grafana: http://localhost:3000 (usuario admin y la clave de GRAFANA_ADMIN_PASSWORD)

## Pruebas
Ver `INICIO-WINDOWS.md` y la carpeta `tests/`. Escalar replicas: `docker compose up -d --scale backend=3`.

## Seguridad
* `.env` no se versiona. Usar claves propias.
* Cambiar las contrasenas de los usuarios semilla del backend (migraciones V3 y V14).
* Las pruebas de carga y falla se ejecutan solo contra este entorno local.

## Estado por componente
IMPLEMENTADO: backend, frontend, base de datos y migraciones, contenedores, Railway.
PARCIAL: modo offline (sin reporte PNG, avance en vivo ni inicio de sesion sin red).
SIMULADO: VPC 10.40.0.0/16 (infra/DISENO-VPC-SIMULADO.md).
Actualizar los componentes de operacion segun la evidencia obtenida.
