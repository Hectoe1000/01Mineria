-- ============================================================
-- CREAR REPORTE DE PRUEBA para validar el flujo
-- ============================================================

USE sistema_reportes;

-- 1. Obtener IDs necesarios
SET @id_area_reportante = (SELECT idAreaReportante FROM Tbl_AreaReportante LIMIT 1);
SET @id_ubicacion = (SELECT idUbicacion FROM Tbl_Ubicacion LIMIT 1);
SET @id_riesgo = (SELECT idRiesgo FROM Tbl_Riesgo LIMIT 1);
SET @id_descripcion_tipo = (SELECT idDescripcionTipo FROM Tbl_DescripcionTipo LIMIT 1);
SET @id_area_responsable = (SELECT idAreaResponsable FROM Tbl_AreaResponsable LIMIT 1);
SET @id_estado_pendiente = (SELECT idEstado FROM Tbl_Estado WHERE Estado = 'PENDIENTE' LIMIT 1);

-- 2. Crear reporte de prueba
INSERT INTO Tbl_Registro (
    FechaInicio,
    idAreaReportante,
    FechaEjecucion,
    idUbicacion,
    Descripcion,
    idRiesgo,
    idDescripcionTipo,
    Accion,
    PersonalResponsable,
    idEstado,
    idAreaResponsable
) VALUES (
    CURDATE(),
    @id_area_reportante,
    DATE_ADD(CURDATE(), INTERVAL 7 DAY),
    @id_ubicacion,
    'REPORTE DE PRUEBA - Validación de flujo de imágenes',
    @id_riesgo,
    @id_descripcion_tipo,
    'Probar el flujo de validación de imágenes',
    'Usuario de Prueba',
    @id_estado_pendiente,
    @id_area_responsable
);

-- 3. Ver el reporte creado
SELECT 
    r.idRegistro,
    r.Codigo,
    e.Estado,
    r.Descripcion
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
ORDER BY r.idRegistro DESC
LIMIT 1;

SELECT '✅ Reporte de prueba creado. Usa este código para probar el flujo.' AS Resultado;
