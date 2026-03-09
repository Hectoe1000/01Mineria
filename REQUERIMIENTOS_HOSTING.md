# Sistema de Gestión de Desvíos Ambientales
## Requerimientos de Hosting y Descripción del Proyecto

---

## 📋 DESCRIPCIÓN DEL PROYECTO

### Nombre
**Sistema de Gestión de Desvíos Ambientales - Proyecto Piloto Minera**

### Tipo de Aplicación
Aplicación web empresarial para gestión y seguimiento de reportes de desvíos ambientales en operaciones mineras.

### Tecnología Principal
- **Framework**: Flask 3.0.0 (Python)
- **Base de Datos**: MySQL 8.0+
- **Frontend**: HTML5, CSS3, JavaScript (Vanilla), TailwindCSS

### Funcionalidades Principales

1. **Sistema de Autenticación**
   - Login con DNI (8 dígitos) y contraseña
   - Contraseñas encriptadas con bcrypt
   - Sesiones persistentes

2. **Control de Acceso por Roles**
   - **ADMINISTRADOR**: Acceso completo (crear, editar, eliminar, validar)
   - **SUPERVISOR**: Ver reportes y subir imágenes de levantamiento
   - **VISUALIZADOR**: Solo lectura

3. **Gestión de Reportes**
   - Crear reportes de desvíos ambientales
   - Editar y eliminar reportes (solo admin)
   - Ver detalles completos
   - Filtrado por estado (PENDIENTE, PROCESO, CULMINADO)
   - Paginación de resultados

4. **Sistema de Imágenes**
   - Subida de múltiples imágenes por reporte
   - Imágenes de evidencia inicial
   - Imágenes de levantamiento (corrección)
   - Sistema de validación de imágenes pendientes
   - Galería con lightbox

5. **Exportación de Datos**
   - Exportar reportes a Excel (.xlsx)
   - Incluye todas las columnas y filtros aplicados

6. **Catálogos Dinámicos**
   - Áreas reportantes
   - Áreas responsables
   - Ubicaciones (Zona, Sector, Detalle)
   - Niveles de riesgo
   - Tipos de peligro
   - Estados de reporte

---

## 🖥️ REQUERIMIENTOS DE HOSTING

### 1. SERVIDOR WEB

#### Opción A: Hosting Compartido Python
- **Python**: 3.8 o superior (recomendado 3.12)
- **WSGI Server**: Gunicorn o uWSGI
- **Servidor Web**: Apache con mod_wsgi o Nginx con proxy reverso
- **Acceso SSH**: Recomendado para instalación de dependencias

#### Opción B: VPS / Cloud (Recomendado)
- **Sistema Operativo**: Ubuntu 20.04+ / Debian 11+ / CentOS 8+
- **RAM**: Mínimo 1GB (Recomendado 2GB)
- **CPU**: 1 vCore mínimo
- **Almacenamiento**: 10GB mínimo (20GB recomendado)

### 2. BASE DE DATOS

- **Motor**: MySQL 8.0+ o MariaDB 10.5+
- **Almacenamiento**: 500MB mínimo (1GB recomendado)
- **Conexiones**: Mínimo 10 conexiones simultáneas
- **Privilegios necesarios**:
  - SELECT, INSERT, UPDATE, DELETE
  - CREATE, ALTER (para migraciones)
  - EXECUTE (para stored procedures)

**Stored Procedures requeridos**: 5
- `sp_obtener_reportes_paginados`
- `sp_obtener_imagenes_pendientes_validacion`
- `sp_validar_imagen_levantamiento`
- `sp_rechazar_imagen_levantamiento`
- `sp_estadisticas_reportes`

### 3. ALMACENAMIENTO DE ARCHIVOS

- **Carpeta de uploads**: `static/uploads/`
- **Espacio inicial**: 100MB
- **Crecimiento estimado**: ~50MB/mes (depende del uso)
- **Tipos de archivo**: JPG, JPEG, PNG, WEBP
- **Tamaño máximo por archivo**: 16MB
- **Permisos**: Lectura/Escritura para el usuario de la aplicación

### 4. DEPENDENCIAS PYTHON

```
Flask==3.0.0
mysql-connector-python==8.3.0
bcrypt==4.1.2
openpyxl==3.1.2
Pillow==10.1.0
```

**Instalación**:
```bash
pip install -r requirements.txt
```

### 5. CONFIGURACIÓN DE RED

- **Puerto**: 5000 (desarrollo) / 80 o 443 (producción)
- **Protocolo**: HTTP/HTTPS (SSL recomendado)
- **Firewall**: Permitir tráfico en puerto configurado
- **IP**: Estática recomendada

### 6. VARIABLES DE ENTORNO / CONFIGURACIÓN

Archivo `config.py` requerido con:

```python
DB_CONFIG = {
    'host': 'tu_host_mysql',
    'user': 'tu_usuario',
    'password': 'tu_contraseña',
    'database': 'tu_base_datos',
    'port': 3306
}

SECRET_KEY = 'clave_secreta_aleatoria_segura'
```

---

## 📊 ESPECIFICACIONES TÉCNICAS

### Arquitectura
- **Patrón**: MVC (Model-View-Controller)
- **ORM**: Conexión directa con mysql-connector-python
- **Sesiones**: Flask sessions (server-side)
- **Autenticación**: Basada en sesiones con bcrypt

### Estructura de Archivos
```
ProyectoPilotodeMinera/
├── app.py                    # Aplicación principal
├── config.py                 # Configuración (NO incluir en repo)
├── requirements.txt          # Dependencias
├── models/                   # Modelos de datos
│   ├── usuario.py
│   ├── registro.py
│   ├── catalogos.py
│   ├── imagen_registro.py
│   └── imagen_pendiente.py
├── utils/                    # Utilidades
│   ├── file_handler.py       # Manejo de archivos
│   └── excel_exporter.py     # Exportación Excel
├── templates/                # Plantillas HTML
│   ├── base.html
│   ├── login.html
│   ├── dashboard_content.html
│   └── desvios_content.html
├── static/                   # Archivos estáticos
│   ├── css/
│   │   └── desvios.css
│   ├── images/
│   └── uploads/              # ⚠️ Requiere permisos escritura
└── database/                 # Scripts SQL
    ├── schema/
    ├── migrations/
    └── stored_procedures/
```

### Base de Datos - Tablas Principales

1. **tbl_usuario** - Usuarios del sistema
2. **tbl_registro** - Reportes de desvíos
3. **tbl_imagen_registro** - Imágenes asociadas a reportes
4. **tbl_imagen_pendiente** - Cola de validación de imágenes
5. **tbl_area** - Catálogo de áreas
6. **tbl_ubicacion** - Catálogo de ubicaciones
7. **tbl_riesgo** - Catálogo de niveles de riesgo
8. **tbl_tipo_peligro** - Catálogo de tipos de peligro
9. **tbl_estado** - Catálogo de estados

---

## 🚀 DESPLIEGUE

### Opción 1: Hosting Compartido (cPanel)

1. **Subir archivos** vía FTP/SFTP
2. **Crear base de datos** MySQL desde cPanel
3. **Importar schema** desde `database/schema/database.sql`
4. **Configurar** `config.py` con credenciales
5. **Instalar dependencias** (si tiene acceso SSH)
6. **Configurar** archivo `.htaccess` para Flask

### Opción 2: VPS/Cloud (Ubuntu)

```bash
# 1. Actualizar sistema
sudo apt update && sudo apt upgrade -y

# 2. Instalar Python y dependencias
sudo apt install python3 python3-pip python3-venv nginx mysql-server -y

# 3. Crear entorno virtual
python3 -m venv venv
source venv/bin/activate

# 4. Instalar dependencias
pip install -r requirements.txt

# 5. Configurar Gunicorn
pip install gunicorn

# 6. Crear servicio systemd
sudo nano /etc/systemd/system/desvios.service

# 7. Configurar Nginx como proxy reverso
sudo nano /etc/nginx/sites-available/desvios

# 8. Importar base de datos
mysql -u usuario -p base_datos < database/schema/database.sql

# 9. Iniciar servicio
sudo systemctl start desvios
sudo systemctl enable desvios
```

### Opción 3: Docker (Recomendado para desarrollo)

```dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY . .
EXPOSE 5000
CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "app:app"]
```

---

## 🔒 SEGURIDAD

### Requerimientos Mínimos

1. **SSL/TLS**: Certificado HTTPS obligatorio en producción
2. **Firewall**: Configurar reglas restrictivas
3. **Backups**: Diarios de base de datos y archivos
4. **Permisos**: 
   - Archivos: 644
   - Directorios: 755
   - `static/uploads/`: 755 con escritura para usuario web
5. **Variables sensibles**: Usar variables de entorno, no hardcodear

### Configuración Recomendada

```python
# En producción
app.config['SESSION_COOKIE_SECURE'] = True
app.config['SESSION_COOKIE_HTTPONLY'] = True
app.config['SESSION_COOKIE_SAMESITE'] = 'Lax'
app.config['PERMANENT_SESSION_LIFETIME'] = timedelta(hours=2)
```

---

## 📈 RENDIMIENTO

### Capacidad Estimada

- **Usuarios concurrentes**: 50-100
- **Reportes**: Hasta 10,000 sin degradación
- **Imágenes**: Hasta 50,000 archivos
- **Tiempo de respuesta**: < 500ms (promedio)

### Optimizaciones Implementadas

- ✅ Paginación de resultados (10-100 por página)
- ✅ Índices en base de datos
- ✅ Stored procedures para consultas complejas
- ✅ Compresión de imágenes con Pillow
- ✅ Cache de sesiones

---

## 🛠️ MANTENIMIENTO

### Tareas Periódicas

1. **Diario**: Backup de base de datos
2. **Semanal**: Limpieza de archivos temporales
3. **Mensual**: Revisión de logs y espacio en disco
4. **Trimestral**: Actualización de dependencias

### Monitoreo Recomendado

- Uso de CPU y RAM
- Espacio en disco (especialmente `static/uploads/`)
- Conexiones a base de datos
- Logs de errores de Flask
- Tiempo de respuesta de endpoints

---

## 📞 SOPORTE TÉCNICO

### Información del Sistema

- **Versión**: 1.0.0
- **Última actualización**: 06/03/2026
- **Python**: 3.12
- **Flask**: 3.0.0
- **MySQL**: 8.0+

### Logs Importantes

- **Flask**: `app.log` (si se configura logging)
- **Nginx**: `/var/log/nginx/error.log`
- **MySQL**: `/var/log/mysql/error.log`
- **Gunicorn**: `/var/log/gunicorn/error.log`

---

## ✅ CHECKLIST DE DESPLIEGUE

- [ ] Servidor con Python 3.8+ instalado
- [ ] MySQL 8.0+ configurado y accesible
- [ ] Base de datos creada e importada
- [ ] Archivo `config.py` configurado
- [ ] Dependencias instaladas (`pip install -r requirements.txt`)
- [ ] Carpeta `static/uploads/` con permisos de escritura
- [ ] Certificado SSL configurado (producción)
- [ ] Firewall configurado
- [ ] Backup automático configurado
- [ ] Servicio systemd o supervisor configurado
- [ ] Nginx/Apache configurado como proxy reverso
- [ ] Variables de entorno configuradas
- [ ] Pruebas de funcionalidad completadas

---

## 💰 COSTOS ESTIMADOS

### Hosting Compartido
- **Básico**: $5-10/mes (limitado)
- **Medio**: $15-25/mes (recomendado)

### VPS
- **Básico**: $10-15/mes (1GB RAM)
- **Recomendado**: $20-30/mes (2GB RAM)
- **Profesional**: $40-60/mes (4GB RAM)

### Cloud (AWS/Azure/GCP)
- **t2.micro/B1s**: $10-15/mes
- **t2.small/B2s**: $20-30/mes

**Nota**: Costos adicionales por base de datos, almacenamiento y transferencia de datos.

---

## 📝 NOTAS ADICIONALES

1. El sistema está optimizado para redes locales pero funciona en internet
2. Se recomienda VPN para acceso remoto en entornos corporativos
3. Compatible con navegadores modernos (Chrome, Firefox, Edge, Safari)
4. Responsive design para tablets y móviles
5. No requiere Node.js ni compilación de assets
6. Fácil de mantener y actualizar

---

**Documento generado**: 06/03/2026  
**Versión**: 1.0  
**Estado**: Producción Ready ✅
