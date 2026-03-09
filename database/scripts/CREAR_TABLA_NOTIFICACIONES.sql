-- ============================================
-- CREAR TABLA DE NOTIFICACIONES
-- Ejecutar este script en Railway si falta la tabla
-- ============================================

-- Usar la base de datos correcta (ajusta el nombre si es diferente)
USE railway;

-- Crear tabla de notificaciones general
CREATE TABLE IF NOT EXISTS tbl_notificaciones (
    idNotificacion INT AUTO_INCREMENT PRIMARY KEY,
    idUsuarioDestino INT NOT NULL,
    Tipo VARCHAR(50) NOT NULL COMMENT 'IMAGEN_SUBIDA, IMAGEN_RECHAZADA, IMAGEN_APROBADA',
    idRegistro INT NOT NULL,
    Mensaje TEXT NOT NULL,
    FechaCreacion DATETIME DEFAULT CURRENT_TIMESTAMP,
    Visto TINYINT DEFAULT 0,
    FechaVisto DATETIME NULL,
    
    FOREIGN KEY (idUsuarioDestino) REFERENCES tbl_usuario(idUsuario),
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro) ON DELETE CASCADE,
    
    INDEX idx_usuario_visto (idUsuarioDestino, Visto),
    INDEX idx_fecha (FechaCreacion),
    INDEX idx_tipo (Tipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Verificar creación
SELECT 'Tabla tbl_notificaciones creada exitosamente' AS Resultado;

-- Mostrar estructura
DESCRIBE tbl_notificaciones;

-- Verificar que no hay notificaciones
SELECT COUNT(*) as total_notificaciones FROM tbl_notificaciones;
