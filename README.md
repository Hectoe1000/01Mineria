# Sistema de Gestión de Reportes de Desvíos Ambientales

Sistema web para la gestión y seguimiento de reportes de desvíos ambientales en operaciones mineras, con flujo de validación de imágenes y control de acceso por roles.

## 🚀 Características Principales

- **Gestión de Reportes**: Creación, edición y seguimiento de reportes de desvíos ambientales
- **Sistema de Roles**: Control de acceso diferenciado (Trabajador, Supervisor, Administrador)
- **Validación de Imágenes**: Flujo completo de subida, validación y aprobación de evidencias fotográficas
- **Múltiples Imágenes**: Soporte para subir y validar múltiples imágenes por reporte
- **Notificaciones de Rechazo**: Sistema de notificaciones cuando las imágenes son rechazadas
- **Exportación a Excel**: Generación de reportes en formato Excel
- **Interfaz Responsive**: Diseño adaptable a diferentes dispositivos

## 📋 Requisitos del Sistema

### Software Requerido
- Python 3.8 o superior
- MySQL 8.0 o superior
- Navegador web moderno (Chrome, Firefox, Edge)

### Dependencias Python
Ver archivo `requirements.txt` para la lista completa de dependencias.

Principales:
- Flask 2.3.0
- mysql-connector-python 8.0.33
- Pillow 10.0.0
- openpyxl 3.1.2

## 🔧 Instalación

### 1. Clonar el Repositorio
```bash
git clone <url-del-repositorio>
cd ProyectoPilotodeMinera
```

### 2. Crear Entorno Virtual
```bash
python -m venv venv
venv\Scripts\activate  # Windows
source venv/bin/activate  # Linux/Mac
```

### 3. Instalar Dependencias
```bash
pip install -r requirements.txt
```

O usar el script de instalación:
```bash
install.bat  # Windows
```

### 4. Configurar Base de Datos

1. Crear la base de datos:
```sql
CREATE DATABASE sistema_reportes CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

2. Ejecutar el esquema:
```bash
mysql -u root -p sistema_reportes < database/schema/database.sql
```

3. Ejecutar migraciones:
```bash
mysql -u root -p sistema_reportes < database/migrations/001_control_acceso.sql
mysql -u root -p sistema_reportes < database/migrations/002_fix_sp_validacion.sql
mysql -u root -p sistema_reportes < database/migrations/003_sistema_notificaciones_rechazo.sql
```

### 5. Configurar Aplicación

1. Copiar archivo de configuración:
```bash
copy config.example.py config.py  # Windows
cp config.example.py config.py    # Linux/Mac
```

2. Editar `config.py` con tus credenciales:
```python
DB_CONFIG = {
    'host': 'localhost',
    'user': 'root',
    'password': 'tu_password',
    'database': 'sistema_reportes'
}

SECRET_KEY = 'tu_clave_secreta_aqui'
```

### 6. Ejecutar la Aplicación
```bash
python app.py
```

La aplicación estará disponible en: `http://localhost:5000`

## 👥 Usuarios por Defecto

Ver `docs/CREDENCIALES_SISTEMA.md` para las credenciales de acceso.

## 📚 Documentación

- **[Inicio Rápido](docs/INICIO_RAPIDO.md)**: Guía rápida para empezar
- **[Estructura del Proyecto](docs/ESTRUCTURA_PROYECTO.md)**: Organización de archivos y carpetas
- **[Funcionalidades por Rol](docs/FUNCIONALIDADES_POR_ROL.md)**: Permisos y capacidades de cada rol
- **[Sistema de Validación](docs/SISTEMA_VALIDACION_COMPLETO.md)**: Flujo completo de validación de imágenes
- **[Sistema de Notificaciones](docs/SISTEMA_NOTIFICACIONES_RECHAZO.md)**: Notificaciones de rechazo
- **[Guía de Pruebas](docs/GUIA_PRUEBAS.md)**: Casos de prueba y validación
- **[Requerimientos de Hosting](REQUERIMIENTOS_HOSTING.md)**: Especificaciones para producción

## 🗂️ Estructura del Proyecto

```
ProyectoPilotodeMinera/
├── app.py                          # Aplicación principal Flask
├── config.py                       # Configuración
├── requirements.txt                # Dependencias Python
├── database/                       # Scripts de base de datos
│   ├── migrations/                 # Migraciones
│   ├── schema/                     # Esquema completo
│   ├── scripts/                    # Scripts de utilidad
│   └── stored_procedures/          # Procedimientos almacenados
├── models/                         # Modelos de datos
├── templates/                      # Plantillas HTML
├── static/                         # Archivos estáticos
│   ├── css/                        # Estilos
│   ├── js/                         # JavaScript
│   └── uploads/                    # Imágenes subidas
├── utils/                          # Utilidades
├── docs/                           # Documentación
└── backup/                         # Archivos históricos
```

## 🔄 Flujo de Trabajo

### 1. Trabajador
- Crea reportes de desvíos ambientales
- Sube imágenes de evidencia
- Ve el estado de sus reportes

### 2. Supervisor
- Revisa reportes en estado PENDIENTE
- Sube imágenes de levantamiento (corrección)
- Recibe notificaciones si sus imágenes son rechazadas

### 3. Administrador
- Valida imágenes de levantamiento
- Aprueba o rechaza con motivo
- Cambia estados de reportes a CULMINADO

## 🛠️ Scripts de Utilidad

### Resetear Base de Datos
```bash
mysql -u root -p sistema_reportes < database/scripts/reset_simple.sql
```

### Estadísticas de Reportes
```bash
mysql -u root -p sistema_reportes < database/scripts/estadisticas_reportes.sql
```

### Corregir Stored Procedures
```bash
mysql -u root -p sistema_reportes < database/scripts/fix_sp_duplicados.sql
```

## 🐛 Solución de Problemas

### Error de Conexión a Base de Datos
- Verificar que MySQL esté corriendo
- Verificar credenciales en `config.py`
- Verificar que la base de datos existe

### Error al Subir Imágenes
- Verificar permisos de escritura en `static/uploads/`
- Verificar tamaño máximo de archivo (16MB por defecto)

### Botones Duplicados
- Ejecutar script: `database/scripts/fix_sp_duplicados.sql`

## 📝 Changelog

Ver `docs/CHANGELOG.md` para el historial de cambios.

## 🤝 Contribución

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto es privado y confidencial.

## 👨‍💻 Soporte

Para soporte técnico, consultar la documentación en la carpeta `docs/` o contactar al equipo de desarrollo.

---

**Versión**: 1.0.0  
**Última actualización**: 2026-03-06
