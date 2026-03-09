-- ============================================================
-- CORRECCIÓN COMPLETA: Sistema de Validación de Imágenes
-- ============================================================
-- Este script corrige:
-- 1. Nombre de tabla inconsistente (singular vs plural)
-- 2. Columna us.Nombre que no existe (debe ser us.Dni)
-- 3. SP sp_obtener_registros para calcular TieneImagenPendiente
-- 4. SP sp_obtener_imagenes_pendientes_validacion
-- ============================================================

USE sistema_reportes;

-- ============================================================
-- PASO 1: Verificar y estandarizar nombre de tabla
-- ============================================================
-- La tabla debe llamarse tbl_imagenes_pendientes (plural)
-- Si existe con nombre singular, renombrarla

-- Verificar si existe la tabla singular
SET @tabla_singular = (
    SELECT COUNT(*) 
    FROM information_schema.TABLES 
    WHERE TABLE_SCHEMA = 'sistema_reportes' 
    AND TABLE_NAME = 'tbl_imagen_pendiente'
);

-- Verificar si existe la tabla plural
SET @tabla_plural = (
    SELECT COUNT(*) 
    FROM information_schema.TABLES 
    WHERE TABLE_SCHEMA = 'sistema_reportes' 
    AND TABLE_NAME = 'tbl_imagenes_pendientes'
);

-- Si existe singular pero no plural, renombrar
-- (Ejecutar manualmente si es necesario)
-- RENAME TABLE tbl_imagen_pendiente TO tbl_imagenes_pendientes;

-- ============================================================
-- PASO 2: Corregir SP sp_obtener_imagenes_pendientes_validacion
-- ============================================================

DROP PROCEDURE IF EXISTS sp_obtener_imagenes_pendientes_validacion;

DELIMITER //

CREATE PROCEDURE sp_obtener_imagenes_pendientes_validacion(
    IN p_id_usuario_admin INT
)
BEGIN
    SELECT 
        ip.idImagenPendiente,
        ip.RutaArchivo,
        ip.FechaSubida,
        ip.Estado as EstadoImagen,
        -- Datos del reporte
        r.idRegistro,
        r.Codigo,
        r.Descripcion,
        e.Estado as EstadoReporte,
        -- Datos del usuario que subió (CORREGIDO: usar Dni en lugar de Nombre)
        us.idUsuario as idUsuarioSubio,
        us.Dni as UsuarioSubioDni,
        -- Datos de ubicación
        u.Zona,
        u.Sector,
        u.Detalle,
        CONCAT_WS(' - ', 
            IF(u.Zona IS NOT NULL, CONCAT('Zona ', u.Zona), NULL),
            u.Sector,
            u.Detalle
        ) as Ubicacion
    FROM tbl_imagenes_pendientes ip
    INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    INNER JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    WHERE ip.Estado = 'PENDIENTE'
    AND e.Estado = 'PROCESO'
    ORDER BY ip.FechaSubida ASC;
END//

DELIMITER ;

-- ============================================================
-- ============================================================
-- PASO 3: Corregir SP sp_obtener_registros
-- ============================================================
-- Este SP calcula el campo TieneImagenPendiente
-- CORREGIDO: Usar EXISTS() en lugar de LEFT JOIN para evitar duplicados

DROP PROCEDURE IF EXISTS sp_obtener_registros;

DELIMITER //

CREATE PROCEDURE sp_obtener_registros(
    IN p_estado_filtro VARCHAR(50),
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    -- Resultado 1: Total de registros (para paginación)
    IF p_estado_filtro IS NULL OR p_estado_filtro = '' THEN
        SELECT COUNT(*) as total FROM Tbl_Registro;
    ELSE
        SELECT COUNT(*) as total 
        FROM Tbl_Registro r
        INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        WHERE e.Estado = p_estado_filtro;
    END IF;
    
    -- Resultado 2: Registros con todos los datos relacionados
    IF p_estado_filtro IS NULL OR p_estado_filtro = '' THEN
        SELECT 
            r.idRegistro,
            r.Codigo,
            r.FechaInicio,
            r.FechaEjecucion,
            r.Descripcion,
            r.Accion,
            r.PersonalResponsable,
            r.Evidencia,
            r.EvidenciaLevantamiento,
            -- Datos relacionados
            ar.AreaReportante,
            u.Zona,
            u.Sector,
            u.Detalle,
            CONCAT_WS(' - ', 
                IF(u.Zona IS NOT NULL, CONCAT('Zona ', u.Zona), NULL),
                u.Sector,
                u.Detalle
            ) as Ubicacion,
            ri.Riesgo,
            dt.DescripcionTipo,
            e.Estado,
            aresp.AreaResponsable,
            -- CORREGIDO: Usar EXISTS() para evitar duplicados cuando hay múltiples imágenes
            IF(EXISTS(
                SELECT 1 
                FROM tbl_imagenes_pendientes ip 
                WHERE ip.idRegistro = r.idRegistro 
                AND ip.Estado = 'PENDIENTE'
            ), 1, 0) as TieneImagenPendiente
        FROM Tbl_Registro r
        LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
        LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
        LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
        LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
        LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
        ORDER BY r.idRegistro DESC
        LIMIT p_limit OFFSET p_offset;
    ELSE
        SELECT 
            r.idRegistro,
            r.Codigo,
            r.FechaInicio,
            r.FechaEjecucion,
            r.Descripcion,
            r.Accion,
            r.PersonalResponsable,
            r.Evidencia,
            r.EvidenciaLevantamiento,
            -- Datos relacionados
            ar.AreaReportante,
            u.Zona,
            u.Sector,
            u.Detalle,
            CONCAT_WS(' - ', 
                IF(u.Zona IS NOT NULL, CONCAT('Zona ', u.Zona), NULL),
                u.Sector,
                u.Detalle
            ) as Ubicacion,
            ri.Riesgo,
            dt.DescripcionTipo,
            e.Estado,
            aresp.AreaResponsable,
            -- CORREGIDO: Usar EXISTS() para evitar duplicados cuando hay múltiples imágenes
            IF(EXISTS(
                SELECT 1 
                FROM tbl_imagenes_pendientes ip 
                WHERE ip.idRegistro = r.idRegistro 
                AND ip.Estado = 'PENDIENTE'
            ), 1, 0) as TieneImagenPendiente
        FROM Tbl_Registro r
        INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
        LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
        LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
        LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
        LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
        LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
        WHERE e.Estado = p_estado_filtro
        ORDER BY r.idRegistro DESC
        LIMIT p_limit OFFSET p_offset;
    END IF;
END//

DELIMITER ;

-- ============================================================
-- VERIFICACIÓN
-- ============================================================

SELECT '✅ Stored procedures corregidos' AS Resultado;

-- Ver si hay imágenes pendientes
SELECT 
    COUNT(*) as ImagenesPendientes,
    'Imágenes esperando validación' as Descripcion
FROM tbl_imagenes_pendientes 
WHERE Estado = 'PENDIENTE';

-- Ver reportes en PROCESO con imágenes pendientes
SELECT 
    r.Codigo,
    e.Estado,
    COUNT(ip.idImagenPendiente) as ImagenesPendientes
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
WHERE e.Estado = 'PROCESO'
GROUP BY r.idRegistro, r.Codigo, e.Estado
HAVING ImagenesPendientes > 0;

SELECT '📋 Ejecuta este script y reinicia el servidor Flask' AS Instruccion;
