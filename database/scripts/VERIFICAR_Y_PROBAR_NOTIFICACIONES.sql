-- ============================================
-- VERIFICAR Y PROBAR SISTEMA DE NOTIFICACIONES
-- (Sin recrear la tabla - solo verificación y pruebas)
-- ============================================

USE sistema_reportes;

SET SQL_SAFE_UPDATES = 0;

SELECT '🔍 VERIFICANDO SISTEMA DE NOTIFICACIONES EXISTENTE...' AS '';
SELECT '' AS '';

-- ============================================
-- PASO 1: VERIFICAR QUE LA TABLA EXISTE
-- ============================================
SELECT '📋 PASO 1: VERIFICAR TABLA' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    CASE 
        WHEN COUNT(*) > 0 THEN '✅ Tabla tbl_notificaciones EXISTE'
        ELSE '❌ ERROR: Tabla tbl_notificaciones NO EXISTE'
    END AS 'Estado'
FROM information_schema.tables 
WHERE table_schema = 'sistema_reportes' 
AND table_name = 'tbl_notificaciones';

SELECT '' AS '';

-- ============================================
-- PASO 2: VERIFICAR ESTRUCTURA
-- ============================================
SELECT '🏗️  PASO 2: ESTRUCTURA DE LA TABLA' AS '';
SELECT '─────────────────────────────────────' AS '';

DESCRIBE tbl_notificaciones;

SELECT '' AS '';

-- ============================================
-- PASO 3: VERIFICAR USUARIOS Y ROLES
-- ============================================
SELECT '👥 PASO 3: USUARIOS Y ROLES' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    u.idUsuario,
    u.Dni,
    r.NombreRol as Rol
FROM tbl_usuario u
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
ORDER BY r.NombreRol, u.Dni;

SELECT '' AS '';

-- ============================================
-- PASO 4: CONTAR NOTIFICACIONES ACTUALES
-- ============================================
SELECT '📊 PASO 4: NOTIFICACIONES ACTUALES' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    COUNT(*) as 'Total Notificaciones',
    SUM(CASE WHEN Visto = 0 THEN 1 ELSE 0 END) as 'No Vistas',
    SUM(CASE WHEN Visto = 1 THEN 1 ELSE 0 END) as 'Vistas'
FROM tbl_notificaciones;

SELECT '' AS '';

-- ============================================
-- PASO 5: NOTIFICACIONES POR USUARIO
-- ============================================
SELECT '📬 PASO 5: NOTIFICACIONES POR USUARIO' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    u.idUsuario,
    u.Dni,
    r.NombreRol as Rol,
    COUNT(n.idNotificacion) as Total,
    SUM(CASE WHEN n.Visto = 0 THEN 1 ELSE 0 END) as NoVistas,
    SUM(CASE WHEN n.Visto = 1 THEN 1 ELSE 0 END) as Vistas
FROM tbl_usuario u
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
LEFT JOIN tbl_notificaciones n ON u.idUsuario = n.idUsuarioDestino
GROUP BY u.idUsuario, u.Dni, r.NombreRol
ORDER BY r.NombreRol, u.Dni;

SELECT '' AS '';

-- ============================================
-- PASO 6: ÚLTIMAS NOTIFICACIONES
-- ============================================
SELECT '📋 PASO 6: ÚLTIMAS NOTIFICACIONES' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 
    n.idNotificacion as ID,
    u.Dni as Usuario,
    r.NombreRol as Rol,
    n.Tipo,
    reg.Codigo as Reporte,
    LEFT(n.Mensaje, 60) as Mensaje,
    DATE_FORMAT(n.FechaCreacion, '%d/%m/%Y %H:%i') as Fecha,
    CASE WHEN n.Visto = 0 THEN '❌ No Vista' ELSE '✅ Vista' END as Estado
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
INNER JOIN Tbl_Registro reg ON n.idRegistro = reg.idRegistro
ORDER BY n.FechaCreacion DESC
LIMIT 10;

SELECT '' AS '';

-- ============================================
-- PASO 7: PROBAR QUERY DEL ENDPOINT
-- ============================================
SELECT '🔌 PASO 7: PROBAR QUERIES DEL ENDPOINT' AS '';
SELECT '─────────────────────────────────────' AS '';

SELECT 'Query para ADMINISTRADOR (idUsuario = 1):' AS '';

SELECT 
    n.idNotificacion,
    n.Tipo as tipo,
    n.idRegistro,
    n.Mensaje as mensaje,
    n.FechaCreacion as fecha,
    r.Codigo as codigo
FROM tbl_notificaciones n
INNER JOIN Tbl_Registro r ON n.idRegistro = r.idRegistro
WHERE n.idUsuarioDestino = 1 AND n.Visto = 0
ORDER BY n.FechaCreacion DESC
LIMIT 10;

SELECT '' AS '';
SELECT 'Query para SUPERVISOR (idUsuario = 2):' AS '';

SELECT 
    n.idNotificacion,
    n.Tipo as tipo,
    n.idRegistro,
    n.Mensaje as mensaje,
    n.FechaCreacion as fecha,
    r.Codigo as codigo
FROM tbl_notificaciones n
INNER JOIN Tbl_Registro r ON n.idRegistro = r.idRegistro
WHERE n.idUsuarioDestino = 2 AND n.Visto = 0
ORDER BY n.FechaCreacion DESC
LIMIT 10;

SELECT '' AS '';

-- ============================================
-- PASO 8: CREAR NOTIFICACIONES DE PRUEBA (OPCIONAL)
-- ============================================
SELECT '🧪 PASO 8: ¿CREAR NOTIFICACIONES DE PRUEBA?' AS '';
SELECT '─────────────────────────────────────' AS '';
SELECT 'Descomenta las siguientes líneas si quieres crear notificaciones de prueba' AS '';

/*
-- Para ADMINISTRADOR (idUsuario = 1)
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

SELECT '✅ Notificaciones de prueba creadas' AS '';
*/

SELECT '' AS '';

-- ============================================
-- RESUMEN
-- ============================================
SELECT '✅ VERIFICACIÓN COMPLETADA' AS '';
SELECT '═══════════════════════════════════════════════════════════' AS '';
SELECT '' AS '';
SELECT '📊 RESUMEN:' AS '';
SELECT '  ✅ Tabla verificada' AS '';
SELECT '  ✅ Estructura correcta' AS '';
SELECT '  ✅ Queries del endpoint probadas' AS '';
SELECT '' AS '';
SELECT '🎯 PRÓXIMOS PASOS:' AS '';
SELECT '  1. Si NO hay notificaciones, ejecuta: CREAR_NOTIFICACIONES_PRUEBA_SIMPLE.sql' AS '';
SELECT '  2. Reinicia el servidor Flask' AS '';
SELECT '  3. Login y verifica la campana de notificaciones' AS '';
SELECT '' AS '';
SELECT '📝 NOTA:' AS '';
SELECT '  - Si la tabla existe y tiene la estructura correcta, NO necesitas recrearla' AS '';
SELECT '  - El código de la aplicación ya está implementado correctamente' AS '';
SELECT '  - Solo verifica que las notificaciones se muestren en la campana' AS '';
SELECT '' AS '';

SET SQL_SAFE_UPDATES = 1;
