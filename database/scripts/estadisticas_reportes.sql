-- ============================================================
-- SCRIPT: Estadísticas de Reportes
-- Fecha: 2026-03-05
-- Propósito: Obtener datos estadísticos del sistema
-- ============================================================

USE sistema_reportes;

-- ============================================================
-- 1. ESTADÍSTICAS POR TIPO DE DESCRIPCIÓN (Pendientes vs Resueltos)
-- ============================================================

SELECT 
    dt.DescripcionTipo as 'Tipo de Incidente',
    COUNT(*) as 'Total',
    SUM(CASE WHEN e.Estado = 'PENDIENTE' THEN 1 ELSE 0 END) as 'Pendientes',
    SUM(CASE WHEN e.Estado = 'PROCESO' THEN 1 ELSE 0 END) as 'En Proceso',
    SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) as 'Culminados',
    ROUND(SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as '% Resueltos'
FROM Tbl_Registro r
INNER JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY dt.DescripcionTipo
ORDER BY COUNT(*) DESC;

-- ============================================================
-- 2. ESTADÍSTICAS POR NIVEL DE RIESGO
-- ============================================================

SELECT 
    ri.Riesgo as 'Nivel de Riesgo',
    COUNT(*) as 'Total',
    SUM(CASE WHEN e.Estado = 'PENDIENTE' THEN 1 ELSE 0 END) as 'Pendientes',
    SUM(CASE WHEN e.Estado = 'PROCESO' THEN 1 ELSE 0 END) as 'En Proceso',
    SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) as 'Culminados',
    ROUND(AVG(DATEDIFF(COALESCE(r.FechaEjecucion, CURDATE()), r.FechaInicio)), 1) as 'Días Promedio'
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

-- ============================================================
-- 3. ESTADÍSTICAS POR ÁREA RESPONSABLE
-- ============================================================

SELECT 
    aresp.AreaResponsable as 'Área Responsable',
    COUNT(*) as 'Total Asignados',
    SUM(CASE WHEN e.Estado = 'PENDIENTE' THEN 1 ELSE 0 END) as 'Pendientes',
    SUM(CASE WHEN e.Estado = 'PROCESO' THEN 1 ELSE 0 END) as 'En Proceso',
    SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) as 'Culminados',
    ROUND(SUM(CASE WHEN e.Estado = 'CULMINADO' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) as '% Efectividad'
FROM Tbl_Registro r
INNER JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY aresp.AreaResponsable
ORDER BY COUNT(*) DESC;

-- ============================================================
-- 4. ESTADÍSTICAS POR ESTADO GENERAL
-- ============================================================

SELECT 
    e.Estado,
    COUNT(*) as 'Cantidad',
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Tbl_Registro), 2) as 'Porcentaje'
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado
ORDER BY COUNT(*) DESC;

-- ============================================================
-- 5. TOP 10 TIPOS DE INCIDENTES MÁS FRECUENTES (Sin resolver)
-- ============================================================

SELECT 
    dt.DescripcionTipo as 'Tipo de Incidente',
    COUNT(*) as 'Cantidad Sin Resolver',
    ri.Riesgo as 'Riesgo Predominante'
FROM Tbl_Registro r
INNER JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
INNER JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
WHERE e.Estado IN ('PENDIENTE', 'PROCESO')
GROUP BY dt.DescripcionTipo, ri.Riesgo
ORDER BY COUNT(*) DESC
LIMIT 10;

-- ============================================================
-- 6. ESTADÍSTICAS DE TIEMPO DE RESOLUCIÓN
-- ============================================================

SELECT 
    e.Estado,
    COUNT(*) as 'Cantidad',
    ROUND(AVG(DATEDIFF(COALESCE(r.FechaEjecucion, CURDATE()), r.FechaInicio)), 1) as 'Días Promedio',
    MIN(DATEDIFF(COALESCE(r.FechaEjecucion, CURDATE()), r.FechaInicio)) as 'Mínimo Días',
    MAX(DATEDIFF(COALESCE(r.FechaEjecucion, CURDATE()), r.FechaInicio)) as 'Máximo Días'
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
GROUP BY e.Estado;

-- ============================================================
-- 7. REPORTES CON MAYOR ANTIGÜEDAD (Sin resolver)
-- ============================================================

SELECT 
    r.Codigo,
    dt.DescripcionTipo as 'Tipo',
    ri.Riesgo,
    e.Estado,
    r.FechaInicio,
    DATEDIFF(CURDATE(), r.FechaInicio) as 'Días Transcurridos',
    aresp.AreaResponsable
FROM Tbl_Registro r
INNER JOIN Tbl_DescripcionTipo dt ON r.idDescripcionTipo = dt.idDescripcionTipo
INNER JOIN Tbl_Riesgo ri ON r.idRiesgo = ri.idRiesgo
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
INNER JOIN Tbl_AreaResponsable aresp ON r.idAreaResponsable = aresp.idAreaResponsable
WHERE e.Estado IN ('PENDIENTE', 'PROCESO')
ORDER BY r.FechaInicio ASC
LIMIT 10;

-- ============================================================
-- 8. ESTADÍSTICAS DE VALIDACIÓN DE IMÁGENES
-- ============================================================

SELECT 
    'Total Registros' as 'Métrica',
    COUNT(*) as 'Valor'
FROM Tbl_Registro
UNION ALL
SELECT 
    'Con Evidencia',
    COUNT(*)
FROM Tbl_Registro
WHERE Evidencia IS NOT NULL
UNION ALL
SELECT 
    'Con Levantamiento Aprobado',
    COUNT(*)
FROM Tbl_Registro
WHERE EvidenciaLevantamiento IS NOT NULL
UNION ALL
SELECT 
    'Pendientes de Validación',
    COUNT(*)
FROM tbl_imagenes_pendientes
WHERE Estado = 'PENDIENTE'
UNION ALL
SELECT 
    'Imágenes Aprobadas',
    COUNT(*)
FROM tbl_imagenes_pendientes
WHERE Estado = 'APROBADA'
UNION ALL
SELECT 
    'Imágenes Rechazadas',
    COUNT(*)
FROM tbl_imagenes_pendientes
WHERE Estado = 'RECHAZADA';

SELECT '✅ Estadísticas generadas' AS Resultado;
