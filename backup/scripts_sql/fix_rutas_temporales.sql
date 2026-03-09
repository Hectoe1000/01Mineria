-- ============================================================
-- SCRIPT: Corregir rutas temporales en EvidenciaLevantamiento
-- Fecha: 2026-03-05
-- Propósito: Actualizar registros que tienen rutas con /temp/
-- ============================================================

USE sistema_reportes;

-- Ver registros con rutas temporales ANTES de corregir
SELECT 
    idRegistro,
    Codigo,
    EvidenciaLevantamiento as 'Ruta Actual (con /temp/)',
    REPLACE(EvidenciaLevantamiento, '/temp/', '/') as 'Ruta Corregida (sin /temp/)'
FROM Tbl_Registro
WHERE EvidenciaLevantamiento LIKE '%/temp/%';

-- Actualizar todas las rutas temporales
UPDATE Tbl_Registro
SET EvidenciaLevantamiento = REPLACE(EvidenciaLevantamiento, '/temp/', '/')
WHERE EvidenciaLevantamiento LIKE '%/temp/%';

-- Verificar que se corrigieron
SELECT 
    idRegistro,
    Codigo,
    EvidenciaLevantamiento as 'Ruta Corregida'
FROM Tbl_Registro
WHERE EvidenciaLevantamiento IS NOT NULL
AND EvidenciaLevantamiento != '';

SELECT '✅ Rutas temporales corregidas exitosamente' AS Resultado;
