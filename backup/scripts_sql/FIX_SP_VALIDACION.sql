-- ============================================================
-- CORRECCIÓN URGENTE: sp_obtener_imagenes_pendientes_validacion
-- ============================================================
-- Error: Unknown column 'us.Nombre' in 'field list'
-- Causa: La tabla tbl_usuario NO tiene columna Nombre, solo Dni
-- Solución: Usar us.Dni en lugar de us.Nombre
-- ============================================================

USE sistema_reportes;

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
    FROM tbl_imagen_pendiente ip
    INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    INNER JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    WHERE ip.Estado = 'PENDIENTE'
    AND e.Estado = 'PROCESO'
    ORDER BY ip.FechaSubida ASC;
END//

DELIMITER ;

-- Verificar que se creó correctamente
SELECT '✅ Stored procedure corregido exitosamente' AS Resultado;
SELECT '📋 Ahora ejecuta este script en MySQL Workbench o tu cliente MySQL' AS Instruccion;
