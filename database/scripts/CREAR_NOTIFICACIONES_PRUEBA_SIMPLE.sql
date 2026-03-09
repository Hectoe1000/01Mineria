-- ============================================
-- CREAR NOTIFICACIONES DE PRUEBA SIMPLE
-- Script rápido para probar el sistema
-- ============================================

USE sistema_reportes;

SET SQL_SAFE_UPDATES = 0;

-- ============================================
-- CREAR NOTIFICACIONES DE PRUEBA
-- ============================================

-- Para ADMINISTRADOR (idUsuario = 1)
-- Tipo: IMAGEN_SUBIDA
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    1,
    'IMAGEN_SUBIDA',
    r.idRegistro,
    CONCAT('🔔 Nueva imagen subida para el reporte ', r.Codigo),
    NOW(),
    0
FROM Tbl_Registro r
LIMIT 3;

-- Para SUPERVISOR (idUsuario = 2)
-- Tipo: IMAGEN_RECHAZADA
INSERT INTO tbl_notificaciones 
(idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
SELECT 
    2,
    'IMAGEN_RECHAZADA',
    r.idRegistro,
    CONCAT('❌ Imagen rechazada para el reporte ', r.Codigo, ': Calidad insuficiente'),
    NOW(),
    0
FROM Tbl_Registro r
LIMIT 3;

SELECT '✅ Notificaciones de prueba creadas' AS Resultado;

-- Ver notificaciones creadas
SELECT 
    n.idNotificacion,
    u.Dni as Usuario,
    r.NombreRol as Rol,
    n.Tipo,
    reg.Codigo,
    n.Mensaje,
    n.FechaCreacion,
    CASE WHEN n.Visto = 0 THEN '❌ No Vista' ELSE '✅ Vista' END as Estado
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
INNER JOIN Tbl_Registro reg ON n.idRegistro = reg.idRegistro
ORDER BY n.FechaCreacion DESC
LIMIT 10;

SET SQL_SAFE_UPDATES = 1;
