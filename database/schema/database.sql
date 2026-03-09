/* ============================================
   CREAR BASE DE DATOS
   ============================================ */
CREATE DATABASE IF NOT EXISTS sistema_reportes;
USE sistema_reportes;

/* ============================================
   TABLA DE USUARIOS (LOGIN)
   ============================================ */
CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(50) NOT NULL UNIQUE,
    contraseña VARCHAR(255) NOT NULL
);

/* ============================================
   INSERTAR USUARIO DE PRUEBA
   Contraseña: 123456 (MD5: e10adc3949ba59abbe56e057f20f883e)
   ============================================ */
-- Primero eliminar si existe
DELETE FROM usuarios WHERE usuario = 'admin';

-- Insertar con contraseña MD5
INSERT INTO usuarios (usuario, contraseña)
VALUES ('admin', MD5('123456'));

/* ============================================
   TABLA PRINCIPAL DE REPORTES
   ============================================ */
CREATE TABLE IF NOT EXISTS reportes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATE,
    area_reportante VARCHAR(100),
    correlativo VARCHAR(50),
    fecha_ejecucion DATE,
    ubicacion VARCHAR(255),
    descripcion TEXT,
    riesgo INT,
    descripcion_peligro VARCHAR(255),
    accion TEXT,
    area_responsable VARCHAR(100),
    cyya_responsable VARCHAR(100),
    personal_responsable VARCHAR(100),
    estado VARCHAR(50),
    evidencia TEXT,
    levantamiento TEXT,
    INDEX idx_fecha (fecha),
    INDEX idx_estado (estado),
    INDEX idx_correlativo (correlativo)
);

/* ============================================
   INSERTAR DATOS DE EJEMPLO
   ============================================ */
INSERT INTO reportes (fecha, area_reportante, correlativo, fecha_ejecucion, ubicacion, descripcion, riesgo, descripcion_peligro, accion, area_responsable, cyya_responsable, personal_responsable, estado)
VALUES
('2022-06-01', 'G Y G', '001-00729-01', '2022-07-01','ZONA II C. FRANCE CHER CAM 4302','SE EVIDENCIA MATERIALES DE HIDROCARBUROS JUNTO EN LOS TACHOS DE RR.SS FUERA DE ESTANDAR.',20,'FALTA ORDEN Y LIMPIEZA','SE LEVANTA LA OBSERVACIÓN','GEOLOGIA','G Y G','G Y G','CULMINADO'),
('2022-06-01', 'G Y G', '001-00729-02', '2022-07-01','ZONA II C. FRANCE CHER CCAM 4302','SE EVIDENCIA LA FALTA DE EVACUACIÓN DE LOS SACOS DE LAMA',20,'FALTA ORDEN Y LIMPIEZA','SE EVACUAN LOS SACOS DE LAMA','GEOLOGIA','G Y G','G Y G','PROCESO'),
('2022-06-01', 'G Y G', '001-00729-03', '2022-06-04','ZONA V ESPERANZA CX 8421','SE EVIDENCIA VIAS EN MAL ESTADO CON PRESENCIA DE AGUA',10,'LODO','SE REALIZA LA EVACUACIÓN DE POZA DE AGUA Y SE LIMPIAN SACOS DE LAMA','GEOLOGIA','G Y G','G Y G','PENDIENTE');

/* ============================================
   CONSULTAS DE PRUEBA
   ============================================ */
SELECT * FROM usuarios;
SELECT * FROM reportes;
