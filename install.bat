@echo off
echo ========================================
echo Sistema de Reportes - Instalacion
echo ========================================
echo.

echo [1/3] Instalando dependencias de Python...
pip install -r requirements.txt

echo.
echo [2/3] Configuracion de Base de Datos
echo Por favor, ejecuta manualmente el archivo database.sql en MySQL:
echo mysql -u root -p ^< database.sql
echo.

echo [3/3] Configuracion completada
echo.
echo ========================================
echo IMPORTANTE:
echo 1. Edita app.py y actualiza las credenciales de MySQL
echo 2. Ejecuta: python app.py
echo 3. Abre: http://localhost:5000
echo 4. Usuario: admin / Contraseña: 123456
echo ========================================
echo.
pause
