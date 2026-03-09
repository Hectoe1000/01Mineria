@echo off
echo ========================================
echo IMPORTAR BASE DE DATOS A RAILWAY
echo ========================================
echo.

REM Credenciales de MySQL Railway
set DB_HOST=centerbeam.proxy.rlwy.net
set DB_PORT=12842
set DB_USER=root
set DB_PASSWORD=xjIkFDMLeGlztTsaAlDIjEQpVKiObtPj
set DB_NAME=railway

echo Conectando a MySQL de Railway...
echo Host: %DB_HOST%
echo Port: %DB_PORT%
echo Database: %DB_NAME%
echo.

echo ========================================
echo PASO 1: Importando Schema Principal
echo ========================================
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < database/schema/database.sql
if %errorlevel% neq 0 (
    echo ERROR: No se pudo importar el schema
    pause
    exit /b 1
)
echo OK - Schema importado
echo.

echo ========================================
echo PASO 2: Importando Migraciones
echo ========================================

echo Migracion 001: Control de Acceso...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < database/migrations/001_control_acceso.sql
if %errorlevel% neq 0 (
    echo ADVERTENCIA: Error en migracion 001
) else (
    echo OK - Migracion 001 completada
)
echo.

echo Migracion 002: Fix SP Validacion...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < database/migrations/002_fix_sp_validacion.sql
if %errorlevel% neq 0 (
    echo ADVERTENCIA: Error en migracion 002
) else (
    echo OK - Migracion 002 completada
)
echo.

echo Migracion 003: Sistema Notificaciones Rechazo...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < database/migrations/003_sistema_notificaciones_rechazo.sql
if %errorlevel% neq 0 (
    echo ADVERTENCIA: Error en migracion 003
) else (
    echo OK - Migracion 003 completada
)
echo.

echo Migracion 004: Sistema Notificaciones General...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < database/migrations/004_sistema_notificaciones_general.sql
if %errorlevel% neq 0 (
    echo ADVERTENCIA: Error en migracion 004
) else (
    echo OK - Migracion 004 completada
)
echo.

echo ========================================
echo PASO 3: Importando Stored Procedures
echo ========================================
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% < database/stored_procedures/sp_estadisticas.sql
if %errorlevel% neq 0 (
    echo ADVERTENCIA: Error en stored procedures
) else (
    echo OK - Stored procedures importados
)
echo.

echo ========================================
echo PASO 4: Verificando Importacion
echo ========================================
echo Verificando tablas...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASSWORD% %DB_NAME% -e "SHOW TABLES;"
echo.

echo ========================================
echo IMPORTACION COMPLETADA
echo ========================================
echo.
echo La base de datos ha sido importada a Railway.
echo.
echo Proximos pasos:
echo 1. Desplegar aplicacion: railway up
echo 2. Generar dominio: railway domain --generate
echo.
pause
