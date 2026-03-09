-- ============================================================
-- DIAGNÓSTICO: Verificar nombres de tablas y datos
-- ============================================================

USE sistema_reportes;

-- 1. Verificar qué tablas existen relacionadas con imágenes
SHOW TABLES LIKE '%imagen%';

-- 2. Ver estructura de la tabla de imágenes pendientes (si existe)
-- Descomentar la que corresponda según el resultado anterior:

-- Si la tabla es tbl_imagen_pendiente (singular):
-- DESCRIBE tbl_imagen_pendiente;
-- SELECT * FROM tbl_imagen_pendiente WHERE Estado = 'PENDIENTE';

-- Si la tabla es tbl_imagenes_pendientes (plural):
-- DESCRIBE tbl_imagenes_pendientes;
-- SELECT * FROM tbl_imagenes_pendientes WHERE Estado = 'PENDIENTE';

-- 3. Ver el reporte 001-13 que está en PROCESO
SELECT 
    r.idRegistro,
    r.Codigo,
    e.Estado,
    r.FechaInicio
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
WHERE r.Codigo = '001-13';

-- 4. Verificar si hay imágenes pendientes para el reporte 13
-- Descomentar la que corresponda:

-- Si la tabla es tbl_imagen_pendiente (singular):
-- SELECT * FROM tbl_imagen_pendiente WHERE idRegistro = 13;

-- Si la tabla es tbl_imagenes_pendientes (plural):
-- SELECT * FROM tbl_imagenes_pendientes WHERE idRegistro = 13;

-- 5. Ver todos los stored procedures relacionados con imágenes
SHOW PROCEDURE STATUS WHERE Db = 'sistema_reportes' AND Name LIKE '%imagen%';
