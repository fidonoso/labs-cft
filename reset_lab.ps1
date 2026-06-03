# reset_lab.ps1 — Reinicia el laboratorio de Ethical Hacking a estado inicial
# Uso: .\reset_lab.ps1
# Requiere: Docker Desktop corriendo

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "=========================================" -ForegroundColor Yellow
Write-Host "   RESET — Laboratorio Ethical Hacking   " -ForegroundColor Yellow
Write-Host "=========================================" -ForegroundColor Yellow
Write-Host ""
Write-Host "Este script realizara las siguientes acciones:" -ForegroundColor White
Write-Host "  [x] Detener y eliminar todos los contenedores" -ForegroundColor Gray
Write-Host "  [x] Eliminar volumenes anonimos (MySQL vuelve a estado inicial)" -ForegroundColor Gray
Write-Host "  [x] Eliminar webshells y archivos subidos a DVWA" -ForegroundColor Gray
Write-Host "  [x] Reconstruir imagenes si hubo cambios en Dockerfiles" -ForegroundColor Gray
Write-Host "  [x] Levantar el lab completamente limpio" -ForegroundColor Gray
Write-Host ""

$confirm = Read-Host "Confirmar reset? (s/N)"
if ($confirm -notmatch "^[sS]$") {
    Write-Host ""
    Write-Host "Reset cancelado." -ForegroundColor Red
    exit 0
}

Write-Host ""

# Paso 1: Bajar todo, incluyendo volumenes anonimos
Write-Host "[1/3] Deteniendo contenedores y eliminando volumenes..." -ForegroundColor Cyan
docker compose down -v
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Fallo al bajar los contenedores. Verificar que Docker Desktop este corriendo." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Paso 2: Reconstruir y levantar
Write-Host "[2/3] Reconstruyendo imagenes y levantando laboratorio..." -ForegroundColor Cyan
Write-Host "      (Este paso puede tardar 1-3 minutos la primera vez)" -ForegroundColor Gray
docker compose up -d --build
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Fallo al levantar el laboratorio." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Paso 3: Verificar estado
Write-Host "[3/3] Verificando estado de los contenedores..." -ForegroundColor Cyan
Start-Sleep -Seconds 3
docker compose ps

Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "   Lab reiniciado exitosamente!          " -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Accesos disponibles:" -ForegroundColor White
Write-Host "  DVWA (navegador) : http://localhost:8080" -ForegroundColor Cyan
Write-Host "                     usuario: admin  |  password: password" -ForegroundColor Gray
Write-Host "  Kali Linux       : docker exec -it kali-auditor /bin/bash" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANTE: MySQL puede tardar hasta 30 segundos en inicializar." -ForegroundColor Yellow
Write-Host "Si la DB no responde de inmediato, esperar y reintentar." -ForegroundColor Yellow
Write-Host ""
