# Uso (PowerShell, desde la raiz del repo):
#   $env:K6_USER="usuario_de_prueba"; $env:K6_PASS="clave_de_prueba"
#   .\tests\carga\run_k6.ps1 -Vus 10 -Nombre A_1replica_10vu
param([int]$Vus = 10, [string]$Nombre = "corrida")
$out = "tests/carga/resultados/$Nombre.txt"
Get-Content tests/carga/carga.js -Raw | docker run --rm -i `
  -e K6_USER=$env:K6_USER -e K6_PASS=$env:K6_PASS -e VUS=$Vus `
  -e BASE_URL=http://host.docker.internal:8081 `
  grafana/k6 run - | Tee-Object -FilePath $out
Write-Host "Resultado guardado en $out"
