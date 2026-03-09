@echo off
REM ============================================================
REM Script para limpiar imágenes en static/uploads (Windows)
REM ============================================================

echo.
echo ========================================
echo LIMPIEZA DE IMAGENES EN STATIC/UPLOADS
echo ========================================
echo.
echo Este script eliminara TODAS las imagenes
echo en la carpeta static\uploads
echo.

set /p confirmar="Estas seguro? (S/N): "

if /i "%confirmar%"=="S" goto ELIMINAR
if /i "%confirmar%"=="SI" goto ELIMINAR
echo.
echo Operacion cancelada
pause
exit /b

:ELIMINAR
echo.
echo Eliminando imagenes...
echo.

cd /d "%~dp0.."

REM Contar archivos antes
for /f %%A in ('dir /b /a-d "static\uploads\*.jpg" "static\uploads\*.jpeg" "static\uploads\*.png" "static\uploads\*.gif" "static\uploads\*.webp" 2^>nul ^| find /c /v ""') do set TOTAL=%%A

echo Total de archivos a eliminar: %TOTAL%
echo.

REM Eliminar archivos de imagen
del /Q "static\uploads\evidencia_*.jpg" 2>nul
del /Q "static\uploads\evidencia_*.jpeg" 2>nul
del /Q "static\uploads\evidencia_*.png" 2>nul
del /Q "static\uploads\evidencia_*.gif" 2>nul
del /Q "static\uploads\evidencia_*.webp" 2>nul

del /Q "static\uploads\levantamiento_*.jpg" 2>nul
del /Q "static\uploads\levantamiento_*.jpeg" 2>nul
del /Q "static\uploads\levantamiento_*.png" 2>nul
del /Q "static\uploads\levantamiento_*.gif" 2>nul
del /Q "static\uploads\levantamiento_*.webp" 2>nul

REM Eliminar cualquier otra imagen que no sea del sistema
for %%F in (static\uploads\*.jpg static\uploads\*.jpeg static\uploads\*.png static\uploads\*.gif static\uploads\*.webp) do (
    if not "%%~nxF"=="image-removebg-preview.png" (
        if not "%%~nxF"=="planet.png" (
            del /Q "%%F" 2>nul
            echo Eliminado: %%~nxF
        )
    )
)

echo.
echo ========================================
echo LIMPIEZA COMPLETADA
echo ========================================
echo.

REM Contar archivos después
for /f %%A in ('dir /b /a-d "static\uploads\*.jpg" "static\uploads\*.jpeg" "static\uploads\*.png" "static\uploads\*.gif" "static\uploads\*.webp" 2^>nul ^| find /c /v ""') do set RESTANTES=%%A

echo Archivos restantes: %RESTANTES%
echo.

REM Mostrar archivos restantes
echo Archivos en static\uploads:
dir /b "static\uploads\*.*"

echo.
pause
