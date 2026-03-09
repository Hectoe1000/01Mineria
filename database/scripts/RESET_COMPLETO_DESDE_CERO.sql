-- ============================================================
-- SCRIPT: RESET COMPLETO - ELIMINAR TODOS LOS REGISTROS
-- Fecha: 2026-03-06
-- Propósito: Limpiar TODA la base de datos para empezar desde cero
-- ============================================================

-- ADVERTENCIA: Este script elimina TODOS los registros y sus imágenes
-- Solo ejecutar en ambiente de desarrollo/pruebas

SELECT '=== INICIANDO RESET COMPLETO ===' AS Info;

-- ============================================================
-- PASO 1: MOSTRAR ESTADO ACTUAL
-- ============================================================

SELECT '=== ESTADO ANTES DEL RESET ===' AS Info;

SELECT COUNT(*) AS 'Total Registros' FROM Tbl_Registro;
SELECT COUNT(*) AS 'Total Imágenes de Evidencia' FROM Tbl_Imagen_Registro WHERE TipoImagen = 'EVIDENCIA';
SELECT COUNT(*) AS 'Total Imágenes de Levantamiento' FROM Tbl_Imagen_Registro WHERE TipoImagen = 'LEVANTAMIENTO';
SELECT COUNT(*) AS 'Total Imágenes Pendientes' FROM tbl_imagenes_pendientes;
SELECT COUNT(*) AS 'Total Notificaciones Rechazo' FROM tbl_notificaciones_rechazo;

-- ============================================================
-- PASO 2: DESHABILITAR VERIFICACIÓN DE FOREIGN KEYS
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

SELECT 'Foreign Key Checks deshabilitados' AS Estado;

-- ============================================================
-- PASO 3: ELIMINAR TODAS LAS IMÁGENES
-- ============================================================

SELECT '=== ELIMINANDO TODAS LAS IMÁGENES ===' AS Info;

-- Eliminar todas las imágenes de registro (evidencias y levantamientos)
DELETE FROM Tbl_Imagen_Registro;
SELECT 'Tabla Tbl_Imagen_Registro limpiada' AS Resultado;

-- Eliminar todas las imágenes pendientes
DELETE FROM tbl_imagenes_pendientes;
SELECT 'Tabla tbl_imagenes_pendientes limpiada' AS Resultado;

-- Eliminar todas las notificaciones de rechazo
DELETE FROM tbl_notificaciones_rechazo;
SELECT 'Tabla tbl_notificaciones_rechazo limpiada' AS Resultado;

-- ============================================================
-- PASO 4: ELIMINAR TODOS LOS REGISTROS
-- ============================================================

SELECT '=== ELIMINANDO TODOS LOS REGISTROS ===' AS Info;

DELETE FROM Tbl_Registro;
SELECT 'Tabla Tbl_Registro limpiada' AS Resultado;

-- ============================================================
-- PASO 5: RESETEAR AUTO_INCREMENT
-- ============================================================

SELECT '=== RESETEANDO AUTO_INCREMENT ===' AS Info;

ALTER TABLE Tbl_Registro AUTO_INCREMENT = 1;
SELECT 'Auto_increment de Tbl_Registro reseteado a 1' AS Resultado;

ALTER TABLE Tbl_Imagen_Registro AUTO_INCREMENT = 1;
SELECT 'Auto_increment de Tbl_Imagen_Registro reseteado a 1' AS Resultado;

ALTER TABLE tbl_imagenes_pendientes AUTO_INCREMENT = 1;
SELECT 'Auto_increment de tbl_imagenes_pendientes reseteado a 1' AS Resultado;

ALTER TABLE tbl_notificaciones_rechazo AUTO_INCREMENT = 1;
SELECT 'Auto_increment de tbl_notificaciones_rechazo reseteado a 1' AS Resultado;

-- ============================================================
-- PASO 6: REHABILITAR VERIFICACIÓN DE FOREIGN KEYS
-- ============================================================

SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Foreign Key Checks rehabilitados' AS Estado;

-- ============================================================
-- PASO 7: VERIFICAR ESTADO FINAL
-- ============================================================

SELECT '=== ESTADO DESPUÉS DEL RESET ===' AS Info;

SELECT COUNT(*) AS 'Total Registros (debe ser 0)' FROM Tbl_Registro;
SELECT COUNT(*) AS 'Total Imágenes Registro (debe ser 0)' FROM Tbl_Imagen_Registro;
SELECT COUNT(*) AS 'Total Imágenes Pendientes (debe ser 0)' FROM tbl_imagenes_pendientes;
SELECT COUNT(*) AS 'Total Notificaciones (debe ser 0)' FROM tbl_notificaciones_rechazo;

-- ============================================================
-- RESUMEN FINAL
-- ============================================================

SELECT '=== RESET COMPLETO EXITOSO ===' AS Info;
SELECT 'Base de datos limpiada completamente' AS Estado;
SELECT 'Puedes empezar a crear registros desde cero' AS Nota;
SELECT 'El próximo registro tendrá idRegistro = 1' AS AutoIncrement;

-- ============================================================
-- NOTAS IMPORTANTES:
-- ============================================================
-- 1. TODOS los registros han sido eliminados
-- 2. TODAS las imágenes han sido eliminadas de la BD
-- 3. Los archivos físicos en static/uploads NO se eliminan automáticamente
-- 4. Para limpiar archivos físicos, ejecuta desde terminal:
--    - Windows: del /Q static\uploads\evidencia_*
--    - Linux/Mac: rm -f static/uploads/evidencia_*
-- 5. Los catálogos (usuarios, estados, etc.) NO se modifican
-- 6. El auto_increment se resetea a 1
-- ============================================================
