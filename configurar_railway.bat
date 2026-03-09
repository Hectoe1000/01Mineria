@echo off
echo ========================================
echo CONFIGURACION DE RAILWAY
echo ========================================
echo.

REM Credenciales de MySQL Railway
set DB_HOST=centerbeam.proxy.rlwy.net
set DB_PORT=12842
set DB_USER=root
set DB_PASSWORD=xjIkFDMLeGlztTsaAlDIjEQpVKiObtPj
set DB_NAME=railway

echo Configurando variables de entorno en Railway...
echo.

REM Configurar variables de entorno
railway variables set DB_HOST=%DB_HOST%
railway variables set DB_PORT=%DB_PORT%
railway variables set DB_USER=%DB_USER%
railway variables set DB_PASSWORD=%DB_PASSWORD%
railway variables set DB_NAME=%DB_NAME%

echo.
echo Generando SECRET_KEY...
for /f "delims=" %%i in ('openssl rand -hex 32') do set SECRET_KEY=%%i
railway variables set SECRET_KEY=%SECRET_KEY%

echo.
echo ========================================
echo VARIABLES CONFIGURADAS
echo ========================================
echo DB_HOST: %DB_HOST%
echo DB_PORT: %DB_PORT%
echo DB_USER: %DB_USER%
echo DB_NAME: %DB_NAME%
echo SECRET_KEY: %SECRET_KEY%
echo ========================================
echo.

echo Listo! Ahora puedes:
echo 1. Importar la base de datos: importar_bd_railway.bat
echo 2. Desplegar la aplicacion: railway up
echo.
pause
