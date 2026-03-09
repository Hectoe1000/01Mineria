-- ============================================================
-- SCRIPT: Corregir reporte 4 con ruta temporal
-- Fecha: 2026-03-05
-- ============================================================

USE sistema_reportes;

-- Ver el estado actual
SELECT 
    idRegistro,
    Codigo,
    Estado,
    EvidenciaLevantamiento as 'Ruta Actual'
FROM Tbl_Registro 
WHERE idRegistro = 4;

-- Corregir la ruta (quitar /temp/)
UPDATE Tbl_Registro 
SET EvidenciaLevantamiento = 'uploads/levantamiento_20260305_203741_images.jpeg'
WHERE idRegistro = 4;

-- Verificar que se corrigió
SELECT 
    idRegistro,
    Codigo,
    Estado,
    EvidenciaLevantamiento as 'Ruta Corregida'
FROM Tbl_Registro 
WHERE idRegistro = 4;

SELECT '✅ Reporte 4 corregido' AS Resultado;
