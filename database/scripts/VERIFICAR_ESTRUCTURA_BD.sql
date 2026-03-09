-- ============================================
-- VERIFICAR ESTRUCTURA DE BASE DE DATOS
-- ============================================

USE sistema_reportes;

-- Mostrar todas las tablas
SHOW TABLES;

-- Verificar si existe Tbl_Registro
SELECT 
    TABLE_NAME,
    TABLE_TYPE,
    ENGINE,
    TABLE_ROWS
FROM information_schema.TABLES 
WHERE TABLE_SCHEMA = 'sistema_reportes'
AND TABLE_NAME LIKE '%egistro%';

-- Verificar estructura de tbl_imagenes_pendientes
DESCRIBE tbl_imagenes_pendientes;

-- Ver imágenes pendientes registradas
SELECT 
    idImagenPendiente,
    idRegistro,
    RutaArchivo,
    Estado,
    FechaSubida
FROM tbl_imagenes_pendientes
ORDER BY FechaSubida DESC
LIMIT 10;

-- Verificar tabla de notificaciones
SELECT 
    TABLE_NAME,
    TABLE_TYPE
FROM information_schema.TABLES 
WHERE TABLE_SCHEMA = 'sistema_reportes'
AND TABLE_NAME = 'tbl_notificaciones';
