-- ============================================================
-- VERIFICACIÓN ESPECÍFICA: Reporte 001-13
-- ============================================================

USE sistema_reportes;

-- 1. Ver el reporte 001-13
SELECT 
    r.idRegistro,
    r.Codigo,
    e.Estado as EstadoReporte
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
WHERE r.Codigo = '001-13';

-- 2. Ver si hay imágenes pendientes para ese reporte
SELECT 
    ip.idImagenPendiente,
    ip.idRegistro,
    ip.RutaArchivo,
    ip.Estado,
    ip.FechaSubida,
    ip.idUsuarioSubio
FROM tbl_imagenes_pendientes ip
WHERE ip.idRegistro = (SELECT idRegistro FROM Tbl_Registro WHERE Codigo = '001-13');

-- 3. Ver TODAS las imágenes (pendientes y en registro) del reporte 13
SELECT 'PENDIENTES' as Tipo, COUNT(*) as Cantidad
FROM tbl_imagenes_pendientes 
WHERE idRegistro = (SELECT idRegistro FROM Tbl_Registro WHERE Codigo = '001-13')
UNION ALL
SELECT 'REGISTRADAS' as Tipo, COUNT(*) as Cantidad
FROM Tbl_ImagenesRegistro 
WHERE idRegistro = (SELECT idRegistro FROM Tbl_Registro WHERE Codigo = '001-13');

-- 4. Probar el SP directamente
CALL sp_obtener_registros(NULL, 100, 0);

-- 5. Ver si el SP retorna el campo TieneImagenPendiente correctamente
-- (Busca en los resultados el reporte 001-13 y verifica el campo TieneImagenPendiente)
