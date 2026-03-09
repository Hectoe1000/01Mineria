-- ============================================================
-- RESET RÁPIDO - Copiar y pegar todo
-- ============================================================

-- Deshabilitar modo seguro
SET SQL_SAFE_UPDATES = 0;
SET FOREIGN_KEY_CHECKS = 0;

DELETE FROM Tbl_Imagen_Registro;
DELETE FROM tbl_imagenes_pendientes;
DELETE FROM tbl_notificaciones_rechazo;
DELETE FROM Tbl_Registro;

ALTER TABLE Tbl_Registro AUTO_INCREMENT = 1;
ALTER TABLE Tbl_Imagen_Registro AUTO_INCREMENT = 1;
ALTER TABLE tbl_imagenes_pendientes AUTO_INCREMENT = 1;
ALTER TABLE tbl_notificaciones_rechazo AUTO_INCREMENT = 1;

-- Rehabilitar modo seguro
SET FOREIGN_KEY_CHECKS = 1;
SET SQL_SAFE_UPDATES = 1;

-- Verificar
SELECT 'RESET COMPLETO' AS Estado;
SELECT COUNT(*) AS 'Registros (debe ser 0)' FROM Tbl_Registro;
SELECT COUNT(*) AS 'Imágenes (debe ser 0)' FROM Tbl_Imagen_Registro;
