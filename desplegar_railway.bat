@echo off
echo ========================================
echo DESPLEGAR EN RAILWAY
echo ========================================
echo.

echo Verificando Railway CLI...
railway --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Railway CLI no esta instalado
    echo.
    echo Instala Railway CLI con:
    echo iwr https://railway.app/install.ps1 ^| iex
    echo.
    pause
    exit /b 1
)
echo OK - Railway CLI instalado
echo.

echo ========================================
echo PASO 1: Verificar Login
echo ========================================
railway whoami >nul 2>&1
if %errorlevel% neq 0 (
    echo No estas logueado. Iniciando login...
    railway login
) else (
    echo OK - Ya estas logueado
)
echo.

echo ========================================
echo PASO 2: Desplegar Aplicacion
echo ========================================
echo Subiendo codigo a Railway...
echo Esto puede tomar unos minutos...
echo.
railway up
if %errorlevel% neq 0 (
    echo ERROR: No se pudo desplegar
    pause
    exit /b 1
)
echo.
echo OK - Aplicacion desplegada
echo.

echo ========================================
echo PASO 3: Generar Dominio
echo ========================================
railway domain --generate
echo.

echo ========================================
echo PASO 4: Ver Logs
echo ========================================
echo Abriendo logs en tiempo real...
echo Presiona Ctrl+C para salir
echo.
railway logs

pause
