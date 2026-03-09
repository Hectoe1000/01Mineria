-- ============================================
-- LIMPIAR NOTIFICACIONES
-- Elimina todas las notificaciones para empezar limpio
-- ============================================

USE sistema_reportes;

SET SQL_SAFE_UPDATES = 0;

-- Ver notificaciones antes de eliminar
SELECT '=== NOTIFICACIONES ANTES DE LIMPIAR ===' AS '';

SELECT 
    n.idNotificacion,
    u.Dni,
    n.Tipo,
    n.Mensaje,
    n.FechaCreacion,
    CASE WHEN n.Visto = 0 THEN 'No Vista' ELSE 'Vista' END as Estado
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
ORDER BY n.FechaCreacion DESC;

-- Contar antes
SELECT COUNT(*) as 'Total Notificaciones Antes' FROM tbl_notificaciones;

-- Eliminar todas las notificaciones
DELETE FROM tbl_notificaciones;

-- Verificar eliminación
SELECT COUNT(*) as 'Total Notificaciones Después' FROM tbl_notificaciones;

SELECT '✅ Notificaciones eliminadas exitosamente' AS Resultado;

SET SQL_SAFE_UPDATES = 1;
