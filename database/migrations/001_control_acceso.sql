-- ============================================================
-- IMPLEMENTACIÓN: CONTROL DE ACCESO POR ROLES
-- Feature: control-acceso-roles
-- Fecha: 2026-03-05
-- ============================================================

USE sistema_reportes;

-- ============================================================
-- TASK 1.1: CREAR TABLA tbl_imagenes_pendientes
-- ============================================================

-- Eliminar tabla si existe (para re-crear)
DROP TABLE IF EXISTS tbl_imagenes_pendientes;

-- Crear tabla para imágenes pendientes de validación
CREATE TABLE tbl_imagenes_pendientes (
    idImagenPendiente INT AUTO_INCREMENT PRIMARY KEY,
    idRegistro INT NOT NULL,
    RutaArchivo VARCHAR(255) NOT NULL,
    FechaSubida DATETIME DEFAULT CURRENT_TIMESTAMP,
    idUsuarioSubio INT NOT NULL,
    Estado ENUM('PENDIENTE', 'APROBADA', 'RECHAZADA') DEFAULT 'PENDIENTE',
    FechaValidacion DATETIME NULL,
    idUsuarioValido INT NULL,
    MotivoRechazo TEXT NULL,
    
    -- Foreign Keys
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro) ON DELETE CASCADE,
    FOREIGN KEY (idUsuarioSubio) REFERENCES tbl_usuario(idUsuario),
    FOREIGN KEY (idUsuarioValido) REFERENCES tbl_usuario(idUsuario),
    
    -- Índices para optimización
    INDEX idx_estado (Estado),
    INDEX idx_registro (idRegistro),
    INDEX idx_fecha_subida (FechaSubida)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Verificar creación
SELECT 'Tabla tbl_imagenes_pendientes creada exitosamente' AS Mensaje;
DESCRIBE tbl_imagenes_pendientes;
SHOW INDEX FROM tbl_imagenes_pendientes;


-- ============================================================
-- TASK 1.2: CREAR STORED PROCEDURES
-- ============================================================

-- Eliminar SPs existentes si los hay
DROP PROCEDURE IF EXISTS sp_subir_imagen_levantamiento;
DROP PROCEDURE IF EXISTS sp_aprobar_imagen_levantamiento;
DROP PROCEDURE IF EXISTS sp_rechazar_imagen_levantamiento;
DROP PROCEDURE IF EXISTS sp_obtener_reportes_con_permisos;
DROP PROCEDURE IF EXISTS sp_obtener_imagenes_pendientes_validacion;
DROP PROCEDURE IF EXISTS sp_obtener_detalle_reporte_con_permisos;

DELIMITER //

-- ============================================================
-- SP 1: sp_subir_imagen_levantamiento
-- Supervisor sube imagen → Estado cambia a PROCESO
-- ============================================================
CREATE PROCEDURE sp_subir_imagen_levantamiento(
    IN p_id_registro INT,
    IN p_ruta_archivo VARCHAR(255),
    IN p_id_usuario_subio INT,
    OUT p_success BOOLEAN,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_estado_actual VARCHAR(50);
    DECLARE v_id_estado_proceso INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Error al subir imagen de levantamiento';
    END;
    
    START TRANSACTION;
    
    -- 1. Validar que el reporte existe y obtener su estado actual
    SELECT e.Estado INTO v_estado_actual
    FROM Tbl_Registro r
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    WHERE r.idRegistro = p_id_registro;
    
    -- 2. Validar que el estado sea PENDIENTE
    IF v_estado_actual IS NULL THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Reporte no encontrado';
    ELSEIF v_estado_actual != 'PENDIENTE' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('El reporte debe estar en estado PENDIENTE. Estado actual: ', v_estado_actual);
    ELSE
        -- 3. Obtener ID del estado PROCESO
        SELECT idEstado INTO v_id_estado_proceso
        FROM Tbl_Estado
        WHERE Estado = 'PROCESO'
        LIMIT 1;
        
        -- 4. Insertar registro en tbl_imagenes_pendientes
        INSERT INTO tbl_imagenes_pendientes (
            idRegistro,
            RutaArchivo,
            idUsuarioSubio,
            Estado
        ) VALUES (
            p_id_registro,
            p_ruta_archivo,
            p_id_usuario_subio,
            'PENDIENTE'
        );
        
        -- 5. Cambiar estado del reporte a PROCESO
        UPDATE Tbl_Registro
        SET idEstado = v_id_estado_proceso
        WHERE idRegistro = p_id_registro;
        
        COMMIT;
        SET p_success = TRUE;
        SET p_mensaje = 'Imagen subida exitosamente. Estado cambiado a PROCESO';
    END IF;
    
    -- 6. Retornar datos completos del reporte actualizado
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
        -- Datos de la imagen pendiente
        ip.idImagenPendiente,
        ip.RutaArchivo as ImagenPendienteRuta,
        ip.FechaSubida as ImagenPendienteFecha,
        us.Dni as UsuarioSubioDni
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
    LEFT JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
    WHERE r.idRegistro = p_id_registro;
END//


-- ============================================================
-- SP 2: sp_aprobar_imagen_levantamiento
-- Admin aprueba imagen → Estado cambia a CULMINADO
-- ============================================================
CREATE PROCEDURE sp_aprobar_imagen_levantamiento(
    IN p_id_imagen_pendiente INT,
    IN p_id_usuario_valido INT,
    OUT p_success BOOLEAN,
    OUT p_mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_id_registro INT;
    DECLARE v_ruta_archivo VARCHAR(255);
    DECLARE v_estado_imagen VARCHAR(50);
    DECLARE v_estado_reporte VARCHAR(50);
    DECLARE v_id_estado_culminado INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Error al aprobar imagen de levantamiento';
    END;
    
    START TRANSACTION;
    
    -- 1. Obtener datos de la imagen pendiente
    SELECT 
        ip.idRegistro,
        ip.RutaArchivo,
        ip.Estado,
        e.Estado as EstadoReporte
    INTO 
        v_id_registro,
        v_ruta_archivo,
        v_estado_imagen,
        v_estado_reporte
    FROM tbl_imagenes_pendientes ip
    INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    WHERE ip.idImagenPendiente = p_id_imagen_pendiente;
    
    -- 2. Validar que la imagen existe y está en estado PENDIENTE
    IF v_id_registro IS NULL THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Imagen pendiente no encontrada';
    ELSEIF v_estado_imagen != 'PENDIENTE' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('La imagen ya fue validada. Estado: ', v_estado_imagen);
    ELSEIF v_estado_reporte != 'PROCESO' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('El reporte debe estar en estado PROCESO. Estado actual: ', v_estado_reporte);
    ELSE
        -- 3. Obtener ID del estado CULMINADO
        SELECT idEstado INTO v_id_estado_culminado
        FROM Tbl_Estado
        WHERE Estado = 'CULMINADO'
        LIMIT 1;
        
        -- 4. Actualizar solo el estado a CULMINADO
        -- (EvidenciaLevantamiento ya fue actualizado por el código Python)
        UPDATE Tbl_Registro
        SET idEstado = v_id_estado_culminado
        WHERE idRegistro = v_id_registro;
        
        -- 5. Marcar imagen como APROBADA
        UPDATE tbl_imagenes_pendientes
        SET 
            Estado = 'APROBADA',
            FechaValidacion = NOW(),
            idUsuarioValido = p_id_usuario_valido
        WHERE idImagenPendiente = p_id_imagen_pendiente;
        
        COMMIT;
        SET p_success = TRUE;
        SET p_mensaje = 'Imagen aprobada exitosamente. Estado cambiado a CULMINADO';
    END IF;
    
    -- 6. Retornar datos completos del reporte actualizado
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
        -- Datos de validación
        ip.FechaValidacion,
        uv.Dni as UsuarioValidoDni
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    LEFT JOIN tbl_imagenes_pendientes ip ON ip.idImagenPendiente = p_id_imagen_pendiente
    LEFT JOIN tbl_usuario uv ON ip.idUsuarioValido = uv.idUsuario
    WHERE r.idRegistro = v_id_registro;
END//


-- ============================================================
-- SP 3: sp_rechazar_imagen_levantamiento
-- Admin rechaza imagen → Estado vuelve a PENDIENTE
-- ============================================================
CREATE PROCEDURE sp_rechazar_imagen_levantamiento(
    IN p_id_imagen_pendiente INT,
    IN p_id_usuario_valido INT,
    IN p_motivo_rechazo TEXT,
    OUT p_success BOOLEAN,
    OUT p_mensaje VARCHAR(255),
    OUT p_ruta_archivo VARCHAR(255)
)
BEGIN
    DECLARE v_id_registro INT;
    DECLARE v_estado_imagen VARCHAR(50);
    DECLARE v_estado_reporte VARCHAR(50);
    DECLARE v_id_estado_pendiente INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Error al rechazar imagen de levantamiento';
        SET p_ruta_archivo = NULL;
    END;
    
    START TRANSACTION;
    
    -- 1. Obtener datos de la imagen pendiente
    SELECT 
        ip.idRegistro,
        ip.RutaArchivo,
        ip.Estado,
        e.Estado as EstadoReporte
    INTO 
        v_id_registro,
        p_ruta_archivo,
        v_estado_imagen,
        v_estado_reporte
    FROM tbl_imagenes_pendientes ip
    INNER JOIN Tbl_Registro r ON ip.idRegistro = r.idRegistro
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    WHERE ip.idImagenPendiente = p_id_imagen_pendiente;
    
    -- 2. Validar que la imagen existe y está en estado PENDIENTE
    IF v_id_registro IS NULL THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = 'Imagen pendiente no encontrada';
        SET p_ruta_archivo = NULL;
    ELSEIF v_estado_imagen != 'PENDIENTE' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('La imagen ya fue validada. Estado: ', v_estado_imagen);
        SET p_ruta_archivo = NULL;
    ELSEIF v_estado_reporte != 'PROCESO' THEN
        ROLLBACK;
        SET p_success = FALSE;
        SET p_mensaje = CONCAT('El reporte debe estar en estado PROCESO. Estado actual: ', v_estado_reporte);
        SET p_ruta_archivo = NULL;
    ELSE
        -- 3. Obtener ID del estado PENDIENTE
        SELECT idEstado INTO v_id_estado_pendiente
        FROM Tbl_Estado
        WHERE Estado = 'PENDIENTE'
        LIMIT 1;
        
        -- 4. Cambiar estado del reporte a PENDIENTE
        UPDATE Tbl_Registro
        SET idEstado = v_id_estado_pendiente
        WHERE idRegistro = v_id_registro;
        
        -- 5. Marcar imagen como RECHAZADA
        UPDATE tbl_imagenes_pendientes
        SET 
            Estado = 'RECHAZADA',
            FechaValidacion = NOW(),
            idUsuarioValido = p_id_usuario_valido,
            MotivoRechazo = p_motivo_rechazo
        WHERE idImagenPendiente = p_id_imagen_pendiente;
        
        COMMIT;
        SET p_success = TRUE;
        SET p_mensaje = 'Imagen rechazada exitosamente. Estado cambiado a PENDIENTE';
    END IF;
    
    -- 6. Retornar datos completos del reporte actualizado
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
        -- Datos de rechazo
        ip.FechaValidacion,
        ip.MotivoRechazo,
        uv.Dni as UsuarioValidoDni
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    LEFT JOIN tbl_imagenes_pendientes ip ON ip.idImagenPendiente = p_id_imagen_pendiente
    LEFT JOIN tbl_usuario uv ON ip.idUsuarioValido = uv.idUsuario
    WHERE r.idRegistro = v_id_registro;
END//


-- ============================================================
-- SP 4: sp_obtener_imagenes_pendientes_validacion
-- Admin obtiene lista de imágenes pendientes
-- ============================================================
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
        -- Datos del usuario que subió
        us.idUsuario as idUsuarioSubio,
        us.Dni as UsuarioSubioDni,
        us.Nombre as UsuarioSubioNombre,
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


-- ============================================================
-- SP 5: sp_obtener_detalle_reporte_con_permisos
-- Obtiene detalle completo del reporte con permisos según rol
-- ============================================================
CREATE PROCEDURE sp_obtener_detalle_reporte_con_permisos(
    IN p_id_registro INT,
    IN p_id_usuario INT,
    IN p_rol VARCHAR(50)
)
BEGIN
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
        -- Permisos calculados según rol
        CASE 
            WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
            ELSE FALSE
        END as puede_editar,
        CASE 
            WHEN p_rol = 'ADMINISTRADOR' THEN TRUE
            ELSE FALSE
        END as puede_eliminar,
        CASE 
            WHEN p_rol = 'ADMINISTRADOR' AND e.Estado = 'PROCESO' THEN TRUE
            ELSE FALSE
        END as puede_validar,
        CASE 
            WHEN p_rol = 'SUPERVISOR' AND e.Estado = 'PENDIENTE' THEN TRUE
            ELSE FALSE
        END as puede_subir_levantamiento,
        -- Imagen pendiente si existe
        ip.idImagenPendiente,
        ip.RutaArchivo as ImagenPendienteRuta,
        ip.FechaSubida as ImagenPendienteFecha,
        ip.Estado as ImagenPendienteEstado,
        us.Dni as UsuarioSubioDni
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
    LEFT JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
    WHERE r.idRegistro = p_id_registro;
END//

DELIMITER ;

-- ============================================================
-- VERIFICACIÓN: Listar todos los SPs creados
-- ============================================================
SELECT 'Stored Procedures creados exitosamente:' AS Mensaje;

SELECT 
    ROUTINE_NAME as 'Procedimiento',
    CREATED as 'Fecha Creación'
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'sistema_reportes'
AND ROUTINE_TYPE = 'PROCEDURE'
AND ROUTINE_NAME LIKE 'sp_%imagen%'
ORDER BY ROUTINE_NAME;

-- ============================================================
-- PRUEBAS RÁPIDAS (Opcional - Descomentar para probar)
-- ============================================================

-- Probar SP de imágenes pendientes
-- CALL sp_obtener_imagenes_pendientes_validacion(1);

-- Probar SP de detalle con permisos
-- CALL sp_obtener_detalle_reporte_con_permisos(1, 1, 'ADMINISTRADOR');

SELECT '✅ FASE 1 COMPLETADA: Base de datos lista' AS Mensaje;
SELECT '📋 Tabla tbl_imagenes_pendientes creada' AS Detalle;
SELECT '⚙️ 5 Stored Procedures creados' AS Detalle;

