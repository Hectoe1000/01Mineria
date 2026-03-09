# ============================================================
# Script PowerShell para limpiar imágenes en static/uploads
# ============================================================

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "LIMPIEZA DE IMÁGENES EN STATIC/UPLOADS" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Obtener ruta del proyecto
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$projectPath = Split-Path -Parent $scriptPath
$uploadsPath = Join-Path $projectPath "static\uploads"

Write-Host "Carpeta: $uploadsPath" -ForegroundColor Yellow
Write-Host ""

# Verificar que la carpeta existe
if (-not (Test-Path $uploadsPath)) {
    Write-Host "❌ Error: La carpeta $uploadsPath no existe" -ForegroundColor Red
    pause
    exit
}

# Obtener archivos de imagen
$extensiones = @("*.jpg", "*.jpeg", "*.png", "*.gif", "*.webp")
$archivos = @()

foreach ($ext in $extensiones) {
    $archivos += Get-ChildItem -Path $uploadsPath -Filter $ext -File
}

# Filtrar archivos del sistema que NO se deben eliminar
$archivosProtegidos = @(".gitkeep", "image-removebg-preview.png", "planet.png")
$archivosAEliminar = $archivos | Where-Object { $archivosProtegidos -notcontains $_.Name }

Write-Host "Total de archivos encontrados: $($archivos.Count)" -ForegroundColor Yellow
Write-Host "Archivos a eliminar: $($archivosAEliminar.Count)" -ForegroundColor Yellow
Write-Host ""

if ($archivosAEliminar.Count -eq 0) {
    Write-Host "✓ No hay archivos para eliminar" -ForegroundColor Green
    pause
    exit
}

# Mostrar algunos archivos de ejemplo
Write-Host "Ejemplos de archivos a eliminar:" -ForegroundColor Yellow
$archivosAEliminar | Select-Object -First 5 | ForEach-Object {
    Write-Host "  - $($_.Name)" -ForegroundColor Gray
}
if ($archivosAEliminar.Count -gt 5) {
    Write-Host "  ... y $($archivosAEliminar.Count - 5) más" -ForegroundColor Gray
}
Write-Host ""

# Confirmar
$confirmar = Read-Host "¿Estás seguro de eliminar estos archivos? (S/N)"

if ($confirmar -notmatch '^[SsYy]') {
    Write-Host ""
    Write-Host "❌ Operación cancelada" -ForegroundColor Red
    pause
    exit
}

Write-Host ""
Write-Host "Eliminando archivos..." -ForegroundColor Yellow
Write-Host ""

# Eliminar archivos
$eliminados = 0
$errores = 0

foreach ($archivo in $archivosAEliminar) {
    try {
        Remove-Item $archivo.FullName -Force
        Write-Host "✓ Eliminado: $($archivo.Name)" -ForegroundColor Green
        $eliminados++
    }
    catch {
        Write-Host "❌ Error al eliminar $($archivo.Name): $_" -ForegroundColor Red
        $errores++
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "LIMPIEZA COMPLETADA" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "✅ Archivos eliminados: $eliminados" -ForegroundColor Green
if ($errores -gt 0) {
    Write-Host "❌ Errores: $errores" -ForegroundColor Red
}
Write-Host ""

# Verificar .gitkeep
$gitkeep = Join-Path $uploadsPath ".gitkeep"
if (Test-Path $gitkeep) {
    Write-Host "✓ Archivo .gitkeep preservado" -ForegroundColor Green
} else {
    Write-Host "⚠️ Advertencia: .gitkeep no encontrado, creando..." -ForegroundColor Yellow
    New-Item -Path $gitkeep -ItemType File -Force | Out-Null
    Write-Host "✓ Archivo .gitkeep creado" -ForegroundColor Green
}

Write-Host ""

# Mostrar archivos restantes
$archivosRestantes = Get-ChildItem -Path $uploadsPath -File
Write-Host "📊 Archivos restantes en uploads: $($archivosRestantes.Count)" -ForegroundColor Cyan
foreach ($archivo in $archivosRestantes) {
    Write-Host "   - $($archivo.Name)" -ForegroundColor Gray
}

Write-Host ""
pause
