-- ============================================
-- LIMPIAR IMÁGENES FANTASMA
-- Elimina registros de imágenes que no existen físicamente
-- ============================================

USE sistema_reportes;

-- Ver imágenes que se van a eliminar
SELECT 
    idImagenPendiente,
    idRegistro,
    RutaArchivo,
    Estado,
    FechaSubida
FROM tbl_imagenes_pendientes
WHERE Estado = 'PENDIENTE';

-- Eliminar imágenes pendientes fantasma
DELETE FROM tbl_imagenes_pendientes 
WHERE Estado = 'PENDIENTE';

-- Verificar que se eliminaron
SELECT COUNT(*) as total_pendientes FROM tbl_imagenes_pendientes WHERE Estado = 'PENDIENTE';

SELECT 'Imágenes fantasma eliminadas. Ahora puedes subir nuevas imágenes.' as Resultado;
