-- ============================================================
-- MIGRACIÓN: Sistema de Notificaciones de Rechazo
-- ============================================================
-- Permite que el supervisor vea el motivo del rechazo
-- y reciba notificaciones cuando sus imágenes son rechazadas
-- ============================================================

USE sistema_reportes;

-- Crear tabla para registrar rechazos
CREATE TABLE IF NOT EXISTS tbl_historial_rechazos (
    idRechazo INT AUTO_INCREMENT PRIMARY KEY,
    idRegistro INT NOT NULL,
    MotivoRechazo TEXT NOT NULL,
    idUsuarioRechazo INT NOT NULL,
    FechaRechazo DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Visto TINYINT(1) DEFAULT 0,
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro) ON DELETE CASCADE,
    FOREIGN KEY (idUsuarioRechazo) REFERENCES tbl_usuario(idUsuario) ON DELETE CASCADE,
    INDEX idx_registro (idRegistro),
    INDEX idx_visto (Visto)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Verificar que se creó correctamente
SELECT 'Tabla tbl_historial_rechazos creada exitosamente' as Resultado;

-- Ver estructura
DESCRIBE tbl_historial_rechazos;
