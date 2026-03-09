-- ============================================================
-- PROCEDIMIENTOS ALMACENADOS - OPTIMIZADOS PARA BAJA CONECTIVIDAD
-- Sistema de Supervisión Ambiental
-- ============================================================

USE sistema_reportes;

-- Eliminar SP existentes si los hay (para re-crear)
DROP PROCEDURE IF EXISTS sp_cargar_catalogos_formulario;
DROP PROCEDURE IF EXISTS sp_obtener_registros;
DROP PROCEDURE IF EXISTS sp_obtener_registro_por_id;
DROP PROCEDURE IF EXISTS sp_crear_registro;
DROP PROCEDURE IF EXISTS sp_actualizar_registro;
DROP PROCEDURE IF EXISTS sp_eliminar_registro;
DROP PROCEDURE IF EXISTS sp_obtener_areas_reportantes;
DROP PROCEDURE IF EXISTS sp_obtener_ubicaciones;
DROP PROCEDURE IF EXISTS sp_obtener_riesgos;
DROP PROCEDURE IF EXISTS sp_obtener_descripcion_tipos;
DROP PROCEDURE IF EXISTS sp_obtener_estados;
DROP PROCEDURE IF EXISTS sp_obtener_areas_responsables;

DELIMITER //

-- ============================================================
-- SP PRINCIPAL: Cargar TODOS los catálogos en una sola llamada
-- Optimizado para conexiones lentas - Reduce 6 requests a 1
-- ============================================================
CREATE PROCEDURE sp_cargar_catalogos_formulario()
BEGIN
    -- Resultado 1: Áreas Reportantes
    SELECT idAreaReportante, AreaReportante 
    FROM Tbl_AreaReportante 
    ORDER BY AreaReportante;
    
    -- Resultado 2: Ubicaciones (formateadas)
    SELECT 
        idUbicacion, 
        Zona, 
        Sector, 
        Detalle,
        CONCAT_WS(' - ', 
            IF(Zona IS NOT NULL, CONCAT('Zona ', Zona), NULL),
            Sector,
            Detalle
        ) as UbicacionCompleta
    FROM Tbl_Ubicacion 
    ORDER BY Zona, Sector;
    
    -- Resultado 3: Riesgos (ordenados por prioridad)
    SELECT idRiesgo, Riesgo 
    FROM Tbl_Riesgo 
    ORDER BY FIELD(Riesgo, 'ALTO', 'MEDIO', 'BAJO');
    
    -- Resultado 4: Tipos de Descripción (Peligros)
    SELECT idDescripcionTipo, DescripcionTipo 
    FROM Tbl_DescripcionTipo 
    ORDER BY DescripcionTipo;
    
    -- Resultado 5: Estados (ordenados por flujo)
    SELECT idEstado, Estado 
    FROM Tbl_Estado 
    ORDER BY FIELD(Estado, 'PENDIENTE', 'PROCESO', 'CULMINADO');
    
    -- Resultado 6: Áreas Responsables
    SELECT idAreaResponsable, AreaResponsable 
    FROM Tbl_AreaResponsable 
    ORDER BY AreaResponsable;
END//

-- ============================================================
-- SP: Obtener registros con paginación y filtros
-- Retorna: 1) Total de registros, 2) Registros paginados
-- ============================================================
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
            -- Verificar si tiene imagen pendiente de validación
            IF(ip.idImagenPendiente IS NOT NULL, 1, 0) as TieneImagenPendiente
        FROM Tbl_Registro r
        LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
        LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
        LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
        LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
        LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
        LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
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
            -- Verificar si tiene imagen pendiente de validación
            IF(ip.idImagenPendiente IS NOT NULL, 1, 0) as TieneImagenPendiente
        FROM Tbl_Registro r
        LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
        LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
        LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
        LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
        LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
        LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
        LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
        WHERE e.Estado = p_estado_filtro
        ORDER BY r.idRegistro DESC
        LIMIT p_limit OFFSET p_offset;
    END IF;
END//

-- ============================================================
-- SP: Obtener un registro por ID (para ver/editar)
-- ============================================================
CREATE PROCEDURE sp_obtener_registro_por_id(
    IN p_id_registro INT
)
BEGIN
    SELECT 
        r.*,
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
        aresp.AreaResponsable
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    WHERE r.idRegistro = p_id_registro;
END//

-- ============================================================
-- SP: Crear nuevo registro (con generación automática de código)
-- ============================================================
CREATE PROCEDURE sp_crear_registro(
    IN p_fecha_inicio DATE,
    IN p_id_area_reportante INT,
    IN p_fecha_ejecucion DATE,
    IN p_id_ubicacion INT,
    IN p_descripcion TEXT,
    IN p_id_riesgo INT,
    IN p_id_descripcion_tipo INT,
    IN p_accion TEXT,
    IN p_personal_responsable VARCHAR(150),
    IN p_id_estado INT,
    IN p_id_area_responsable INT,
    IN p_evidencia VARCHAR(255),
    IN p_evidencia_levantamiento VARCHAR(255),
    OUT p_nuevo_id INT,
    OUT p_codigo VARCHAR(20)
)
BEGIN
    -- Insertar registro con código temporal
    INSERT INTO Tbl_Registro (
        Codigo, FechaInicio, idAreaReportante, FechaEjecucion,
        idUbicacion, Descripcion, idRiesgo, idDescripcionTipo,
        Accion, PersonalResponsable, idEstado, idAreaResponsable,
        Evidencia, EvidenciaLevantamiento
    ) VALUES (
        'TEMP', p_fecha_inicio, p_id_area_reportante, p_fecha_ejecucion,
        p_id_ubicacion, p_descripcion, p_id_riesgo, p_id_descripcion_tipo,
        p_accion, p_personal_responsable, p_id_estado, p_id_area_responsable,
        p_evidencia, p_evidencia_levantamiento
    );
    
    -- Obtener ID generado
    SET p_nuevo_id = LAST_INSERT_ID();
    
    -- Generar código en formato 001-XX (sin límite de dígitos)
    -- Usa LPAD solo si el ID es menor a 10 para mantener 2 dígitos mínimo
    -- Ejemplos: 001-01, 001-02, ..., 001-99, 001-100, 001-1000, etc.
    IF p_nuevo_id < 10 THEN
        SET p_codigo = CONCAT('001-0', p_nuevo_id);
    ELSE
        SET p_codigo = CONCAT('001-', p_nuevo_id);
    END IF;
    
    -- Actualizar código
    UPDATE Tbl_Registro 
    SET Codigo = p_codigo 
    WHERE idRegistro = p_nuevo_id;
    
    -- Retornar el registro creado
    SELECT 
        r.*,
        ar.AreaReportante,
        u.Zona,
        u.Sector,
        u.Detalle,
        ri.Riesgo,
        dt.DescripcionTipo,
        e.Estado,
        aresp.AreaResponsable
    FROM Tbl_Registro r
    LEFT JOIN Tbl_AreaReportante ar ON r.idAreaReportante = ar.idAreaReportante
    LEFT JOIN Tbl_Ubicacion u ON r.idUbicacion = u.idUbicacion
    LEFT JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    LEFT JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    LEFT JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    LEFT JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    WHERE r.idRegistro = p_nuevo_id;
END//

-- ============================================================
-- SP: Actualizar registro existente
-- ============================================================
-- SP: Actualizar registro existente
-- ACTUALIZADO: Solo actualiza imágenes si se proporciona nuevo valor
-- ============================================================
CREATE PROCEDURE sp_actualizar_registro(
    IN p_id_registro INT,
    IN p_fecha_inicio DATE,
    IN p_id_area_reportante INT,
    IN p_fecha_ejecucion DATE,
    IN p_id_ubicacion INT,
    IN p_descripcion TEXT,
    IN p_id_riesgo INT,
    IN p_id_descripcion_tipo INT,
    IN p_accion TEXT,
    IN p_personal_responsable VARCHAR(150),
    IN p_id_estado INT,
    IN p_id_area_responsable INT,
    IN p_evidencia VARCHAR(255),
    IN p_evidencia_levantamiento VARCHAR(255)
)
BEGIN
    -- Actualizar campos básicos
    UPDATE Tbl_Registro SET
        FechaInicio = p_fecha_inicio,
        idAreaReportante = p_id_area_reportante,
        FechaEjecucion = p_fecha_ejecucion,
        idUbicacion = p_id_ubicacion,
        Descripcion = p_descripcion,
        idRiesgo = p_id_riesgo,
        idDescripcionTipo = p_id_descripcion_tipo,
        Accion = p_accion,
        PersonalResponsable = p_personal_responsable,
        idEstado = p_id_estado,
        idAreaResponsable = p_id_area_responsable,
        -- Solo actualizar imágenes si se proporciona nuevo valor (no NULL ni vacío)
        Evidencia = CASE 
            WHEN p_evidencia IS NOT NULL AND p_evidencia != '' THEN p_evidencia
            ELSE Evidencia
        END,
        EvidenciaLevantamiento = CASE 
            WHEN p_evidencia_levantamiento IS NOT NULL AND p_evidencia_levantamiento != '' THEN p_evidencia_levantamiento
            ELSE EvidenciaLevantamiento
        END
    WHERE idRegistro = p_id_registro;
    
    -- Retornar el registro actualizado
    CALL sp_obtener_registro_por_id(p_id_registro);
END//

-- ============================================================
-- SP: Eliminar registro
-- ============================================================
CREATE PROCEDURE sp_eliminar_registro(
    IN p_id_registro INT
)
BEGIN
    DELETE FROM Tbl_Registro WHERE idRegistro = p_id_registro;
    
    -- Retornar confirmación
    SELECT 
        p_id_registro as idRegistro,
        'Registro eliminado exitosamente' as mensaje,
        1 as success;
END//

-- ============================================================
-- SP INDIVIDUALES: Para casos específicos (opcional)
-- ============================================================

-- Obtener solo áreas reportantes
CREATE PROCEDURE sp_obtener_areas_reportantes()
BEGIN
    SELECT idAreaReportante, AreaReportante 
    FROM Tbl_AreaReportante 
    ORDER BY AreaReportante;
END//

-- Obtener solo ubicaciones
CREATE PROCEDURE sp_obtener_ubicaciones()
BEGIN
    SELECT 
        idUbicacion, 
        Zona, 
        Sector, 
        Detalle,
        CONCAT_WS(' - ', 
            IF(Zona IS NOT NULL, CONCAT('Zona ', Zona), NULL),
            Sector,
            Detalle
        ) as UbicacionCompleta
    FROM Tbl_Ubicacion 
    ORDER BY Zona, Sector;
END//

-- Obtener solo riesgos
CREATE PROCEDURE sp_obtener_riesgos()
BEGIN
    SELECT idRiesgo, Riesgo 
    FROM Tbl_Riesgo 
    ORDER BY FIELD(Riesgo, 'ALTO', 'MEDIO', 'BAJO');
END//

-- Obtener solo tipos de descripción
CREATE PROCEDURE sp_obtener_descripcion_tipos()
BEGIN
    SELECT idDescripcionTipo, DescripcionTipo 
    FROM Tbl_DescripcionTipo 
    ORDER BY DescripcionTipo;
END//

-- Obtener solo estados
CREATE PROCEDURE sp_obtener_estados()
BEGIN
    SELECT idEstado, Estado 
    FROM Tbl_Estado 
    ORDER BY FIELD(Estado, 'PENDIENTE', 'PROCESO', 'CULMINADO');
END//

-- Obtener solo áreas responsables
CREATE PROCEDURE sp_obtener_areas_responsables()
BEGIN
    SELECT idAreaResponsable, AreaResponsable 
    FROM Tbl_AreaResponsable 
    ORDER BY AreaResponsable;
END//

DELIMITER ;

-- ============================================================
-- VERIFICACIÓN: Listar todos los SP creados
-- ============================================================
SELECT 
    ROUTINE_NAME as 'Procedimiento',
    CREATED as 'Fecha Creación',
    ROUTINE_COMMENT as 'Comentario'
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'sistema_reportes'
AND ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;

-- ============================================================
-- PRUEBAS RÁPIDAS (Opcional - Descomentar para probar)
-- ============================================================

-- Probar carga de catálogos
-- CALL sp_cargar_catalogos_formulario();

-- Probar obtener registros (primeros 10)
-- CALL sp_obtener_registros(NULL, 10, 0);

-- Probar obtener un registro específico
-- CALL sp_obtener_registro_por_id(1);

-- Probar obtener estados
-- CALL sp_obtener_estados();
