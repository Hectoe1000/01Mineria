-- ============================================================
-- STORED PROCEDURES: Estadísticas
-- Fecha: 2026-03-05
-- ============================================================

USE sistema_reportes;

-- ============================================================
-- SP 1: Estadísticas por Tipo de Descripción
-- ============================================================

DROP PROCEDURE IF EXISTS sp_estadisticas_por_tipo;

DELIMITER //

CREATE PROCEDURE sp_estadisticas_por_tipo()
BEGIN
    SELECT 
        dt.DescripcionTipo as 'TipoIncidente',
        COUNT(*) as 'Total',
        SUM(CASE WHEN e.Estado = 'PENDIENTE' THEN 1 ELSE 0 END) as 'Pendientes',
        SUM(CASE WHEN e.Estado = 'PROCESO' THEN 1 ELSE 0 END) as 'EnProceso',
        SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) as 'Culminados',
        ROUND(SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as 'PorcentajeResueltos'
    FROM Tbl_Registro r
    INNER JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    GROUP BY dt.DescripcionTipo
    ORDER BY COUNT(*) DESC;
END//

DELIMITER ;

-- ============================================================
-- SP 2: Estadísticas por Nivel de Riesgo
-- ============================================================

DROP PROCEDURE IF EXISTS sp_estadisticas_por_riesgo;

DELIMITER //

CREATE PROCEDURE sp_estadisticas_por_riesgo()
BEGIN
    SELECT 
        ri.Riesgo as 'NivelRiesgo',
        COUNT(*) as 'Total',
        SUM(CASE WHEN e.Estado = 'PENDIENTE' THEN 1 ELSE 0 END) as 'Pendientes',
        SUM(CASE WHEN e.Estado = 'PROCESO' THEN 1 ELSE 0 END) as 'EnProceso',
        SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) as 'Culminados',
        ROUND(AVG(DATEDIFF(COALESCE(r.FechaEjecucion, CURDATE()), r.FechaInicio)), 1) as 'DiasPromedio'
    FROM Tbl_Registro r
    INNER JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    GROUP BY ri.Riesgo
    ORDER BY 
        CASE ri.Riesgo 
            WHEN 'ALTO' THEN 1 
            WHEN 'MEDIO' THEN 2 
            WHEN 'BAJO' THEN 3 
        END;
END//

DELIMITER ;

-- ============================================================
-- SP 3: Estadísticas por Área Responsable
-- ============================================================

DROP PROCEDURE IF EXISTS sp_estadisticas_por_area;

DELIMITER //

CREATE PROCEDURE sp_estadisticas_por_area()
BEGIN
    SELECT 
        aresp.AreaResponsable,
        COUNT(*) as 'TotalAsignados',
        SUM(CASE WHEN e.Estado = 'PENDIENTE' THEN 1 ELSE 0 END) as 'Pendientes',
        SUM(CASE WHEN e.Estado = 'PROCESO' THEN 1 ELSE 0 END) as 'EnProceso',
        SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) as 'Culminados',
        ROUND(SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as 'PorcentajeEfectividad'
    FROM Tbl_Registro r
    INNER JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    GROUP BY aresp.AreaResponsable
    ORDER BY COUNT(*) DESC;
END//

DELIMITER ;

-- ============================================================
-- SP 4: Estadísticas Generales (Dashboard)
-- ============================================================

DROP PROCEDURE IF EXISTS sp_estadisticas_dashboard;

DELIMITER //

CREATE PROCEDURE sp_estadisticas_dashboard()
BEGIN
    -- Resumen general
    SELECT 
        e.Estado,
        COUNT(*) as 'Cantidad',
        ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Tbl_Registro), 2) as 'Porcentaje'
    FROM Tbl_Registro r
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    GROUP BY e.Estado
    ORDER BY COUNT(*) DESC;
END//

DELIMITER ;

-- ============================================================
-- SP 5: Top Incidentes Sin Resolver
-- ============================================================

DROP PROCEDURE IF EXISTS sp_top_sin_resolver;

DELIMITER //

CREATE PROCEDURE sp_top_sin_resolver(
    IN p_limite INT
)
BEGIN
    SELECT 
        dt.DescripcionTipo as 'TipoIncidente',
        COUNT(*) as 'CantidadSinResolver',
        ri.Riesgo as 'RiesgoPredominante'
    FROM Tbl_Registro r
    INNER JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    INNER JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    WHERE e.Estado IN ('PENDIENTE', 'PROCESO')
    GROUP BY dt.DescripcionTipo, ri.Riesgo
    ORDER BY COUNT(*) DESC
    LIMIT p_limite;
END//

DELIMITER ;

-- ============================================================
-- SP 6: Reportes Más Antiguos Sin Resolver
-- ============================================================

DROP PROCEDURE IF EXISTS sp_reportes_antiguos;

DELIMITER //

CREATE PROCEDURE sp_reportes_antiguos(
    IN p_limite INT
)
BEGIN
    SELECT 
        r.idRegistro,
        r.Codigo,
        dt.DescripcionTipo as 'Tipo',
        ri.Riesgo,
        e.Estado,
        r.FechaInicio,
        DATEDIFF(CURDATE(), r.FechaInicio) as 'DiasTranscurridos',
        aresp.AreaResponsable,
        r.PersonalResponsable
    FROM Tbl_Registro r
    INNER JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
    INNER JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
    INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
    INNER JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
    WHERE e.Estado IN ('PENDIENTE', 'PROCESO')
    ORDER BY r.FechaInicio ASC
    LIMIT p_limite;
END//

DELIMITER ;

-- ============================================================
-- SP 7: Estadísticas de Validación de Imágenes
-- ============================================================

DROP PROCEDURE IF EXISTS sp_estadisticas_imagenes;

DELIMITER //

CREATE PROCEDURE sp_estadisticas_imagenes()
BEGIN
    SELECT 
        'TotalRegistros' as 'Metrica',
        COUNT(*) as 'Valor'
    FROM Tbl_Registro
    UNION ALL
    SELECT 
        'ConEvidencia',
        COUNT(*)
    FROM Tbl_Registro
    WHERE Evidencia IS NOT NULL
    UNION ALL
    SELECT 
        'ConLevantamientoAprobado',
        COUNT(*)
    FROM Tbl_Registro
    WHERE EvidenciaLevantamiento IS NOT NULL
    UNION ALL
    SELECT 
        'PendientesValidacion',
        COUNT(*)
    FROM tbl_imagenes_pendientes
    WHERE Estado = 'PENDIENTE'
    UNION ALL
    SELECT 
        'ImagenesAprobadas',
        COUNT(*)
    FROM tbl_imagenes_pendientes
    WHERE Estado = 'APROBADA'
    UNION ALL
    SELECT 
        'ImagenesRechazadas',
        COUNT(*)
    FROM tbl_imagenes_pendientes
    WHERE Estado = 'RECHAZADA';
END//

DELIMITER ;

-- ============================================================
-- Verificar SPs creados
-- ============================================================

SELECT 'Stored Procedures de Estadísticas creados:' AS Mensaje;

SELECT 
    ROUTINE_NAME as 'Procedimiento',
    CREATED as 'Fecha Creación'
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'sistema_reportes'
AND ROUTINE_TYPE = 'PROCEDURE'
AND ROUTINE_NAME LIKE 'sp_estadisticas%'
OR ROUTINE_NAME LIKE 'sp_top%'
OR ROUTINE_NAME LIKE 'sp_reportes%'
ORDER BY ROUTINE_NAME;

SELECT '✅ SPs de estadísticas listos para usar' AS Resultado;
