# Inicio en Windows (leer primero)

Las guias usan comandos de bash. En el **Simbolo del sistema (CMD)** no funcionan (`#`, `mkdir -p`, `export`, `<`).
Usa una de estas dos opciones:

* **Git Bash** (viene con Git for Windows): clic derecho dentro de la carpeta > "Open Git Bash here". Sirve para los `.sh`.
* **PowerShell**: sirve para git, docker y el script `run_k6.ps1`.

## Paso 0 en Windows

1. En GitHub crea un repositorio VACIO llamado `betaapp-cloud` (sin README).
2. Descomprime este zip de modo que quede `E:\Utp\Ciclo 10\SERVICIOS CLOUD\SEMANA 17\PROYECTO\betaapp-cloud\`.
3. En PowerShell o Git Bash (reemplaza TU_USUARIO por tu usuario real; los simbolos < > no se escriben):

```
cd "E:\Utp\Ciclo 10\SERVICIOS CLOUD\SEMANA 17\PROYECTO\betaapp-cloud"
git init -b main
git remote add origin https://github.com/TU_USUARIO/betaapp-cloud.git
git submodule add https://github.com/nThonysArc/Project-BetaApp.git app/backend
git submodule add https://github.com/nThonysArc/BETAPP---FRONTEND-ANGULAR.git app/frontend
git add .
git commit -m "chore: estructura inicial del repositorio de infraestructura"
git push -u origin main
```

4. En la carpeta PROYECTO (nivel superior) quedo un `.gitignore` suelto de un intento anterior; puedes borrarlo.

## Variables y arranque (Paso 7)

```
copy config\.env.example .env
notepad .env
docker compose up -d --build
docker compose ps
```

## Scripts

* Carga (PowerShell): `$env:K6_USER="usuario_de_prueba"; $env:K6_PASS="clave_de_prueba"; .\tests\carga\run_k6.ps1 -Vus 10 -Nombre A_1replica_10vu`
* Carga (Git Bash): `K6_USER=usuario K6_PASS=clave bash tests/carga/run_k6.sh 10 A_1replica_10vu`
* Falla de una replica (Git Bash): `bash tests/falla/kill_replica.sh`
* Backup y restore (Git Bash): `bash tests/falla/backup_restore.sh`

Docker Desktop debe estar abierto y con al menos 4 GB de memoria asignada.
