# Carpeta de Backup - Sistema de Reportes Ambientales

**Fecha de creación**: 06/03/2026

## Contenido

Esta carpeta contiene archivos de respaldo y archivos que ya no se usan en el proyecto pero se mantienen por seguridad.

### 📁 templates/
Backups de versiones anteriores del archivo principal de desvíos:
- `desvios_content.html.backup` - Backup original antes de refactorización
- `desvios_content.html.backup2` - Segundo backup
- `desvios_content.html.backup_20260306_031705` - Backup antes de extracción de CSS

### 📁 scripts_sql/
Scripts SQL temporales que ya fueron aplicados o integrados:
- `fix_reporte_4.sql` - Fix para reporte 4
- `fix_rutas_temporales.sql` - Corrección de rutas temporales
- `fix_sp_validacion_urgente.sql` - Fix urgente para stored procedure de validación

### 📁 static_js_no_usados/
Archivos JavaScript que se crearon durante la refactorización pero no se usan:
- `desvios-main.js` - Funciones principales (no usado)
- `desvios-modales.js` - Gestión de modales (no usado)
- `desvios-utils.js` - Utilidades (no usado)
- `desvios-validacion.js` - Validaciones (no usado)

**Nota**: Estos archivos JS se intentaron usar como módulos externos pero causaron problemas de carga. El código JavaScript permanece inline en el HTML.

### 📁 database/
- `stored_procedures.sql` - Backup de stored procedures (duplicado de database/stored_procedures/)

### 📄 Archivos Python
- `limpiar_imagenes.py` - Script temporal para limpieza de imágenes
- `mover_archivos_temp.py` - Script temporal para mover archivos

## ⚠️ Importante

- **NO ELIMINAR** esta carpeta sin verificar que no se necesiten estos archivos
- Los backups de templates son críticos para restaurar versiones anteriores si es necesario
- Los scripts SQL ya fueron aplicados a la base de datos

## Estado Actual del Proyecto

El proyecto está funcionando correctamente con:
- ✅ CSS extraído a archivo externo (`static/css/desvios.css`)
- ✅ JavaScript inline en el HTML (funciona correctamente)
- ✅ Fechas formateadas correctamente en modales
- ✅ Sistema de imágenes funcionando
- ✅ Control de acceso por roles implementado
