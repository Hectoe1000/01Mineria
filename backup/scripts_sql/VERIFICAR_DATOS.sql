-- ============================================================
-- VERIFICACIÓN: ¿Por qué no aparece el botón de validación?
-- ============================================================

USE sistema_reportes;

-- 1. Ver el reporte 001-13
SELECT 
    r.idRegistro,
    r.Codigo,
    e.Estado as EstadoReporte,
    r.FechaInicio
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
WHERE r.Codigo = '001-13';

-- 2. Ver si hay imágenes pendientes para el reporte 13
SELECT 
    ip.idImagenPendiente,
    ip.idRegistro,
    ip.RutaArchivo,
    ip.Estado,
    ip.FechaSubida
FROM tbl_imagenes_pendientes ip
WHERE ip.idRegistro = 13;

-- 3. Ver TODAS las imágenes pendientes en el sistema
SELECT 
    ip.idImagenPendiente,
    ip.idRegistro,
    r.Codigo,
    ip.Estado,
    e.Estado as EstadoReporte
FROM tbl_imagenes_pendientes ip
INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado;

-- 4. Probar el SP que calcula TieneImagenPendiente
CALL sp_obtener_registros(NULL, 100, 0);

-- 5. Ver específicamente el campo TieneImagenPendiente del reporte 13
SELECT 
    r.idRegistro,
    r.Codigo,
    e.Estado,
    IF(ip.idImagenPendiente IS NOT NULL, 1, 0) as TieneImagenPendiente,
    COUNT(ip.idImagenPendiente) as CantidadImagenes
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
WHERE r.Codigo = '001-13'
GROUP BY r.idRegistro, r.Codigo, e.Estado;
