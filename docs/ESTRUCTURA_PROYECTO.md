# Estructura del Proyecto - Sistema de Reportes

## Estructura Actual (Desordenada)
```
.
├── app.py                              # ❌ Raíz
├── config.py                           # ❌ Raíz
├── database.sql                        # ❌ Raíz
├── fix_*.sql (múltiples)              # ❌ Raíz
├── *.py scripts (múltiples)           # ❌ Raíz
├── *.md docs (múltiples)              # ❌ Raíz
└── ...
```

## Estructura Propuesta (Organizada)
```
proyecto/
├── app.py                              # ✅ Aplicación principal
├── config.py                           # ✅ Configuración
├── requirements.txt                    # ✅ Dependencias
├── .gitignore                         # ✅ Git
│
├── docs/                              # 📚 NUEVA - Documentación
│   ├── README.md
│   ├── INICIO_RAPIDO.md
│   ├── GUIA_PRUEBAS.md
│   ├── GUIA_PRUEBAS_SIMPLE.md
│   ├── CREDENCIALES_SISTEMA.md
│   ├── FUNCIONALIDADES_POR_ROL.md
│   ├── CHANGELOG.md
│   └── REFACTORIZACION_PLAN.md
│
├── database/                          # 🗄️ Base de datos
│   ├── schema/                        # NUEVA - Esquemas
│   │   └── database.sql              # Schema principal
│   ├── stored_procedures/            # NUEVA - SPs organizados
│   │   ├── sp_registros.sql         # SPs de registros
│   │   ├── sp_imagenes.sql          # SPs de imágenes
│   │   ├── sp_estadisticas.sql      # SPs de estadísticas
│   │   └── sp_control_acceso.sql    # SPs de control de acceso
│   ├── migrations/                   # NUEVA - Migraciones
│   │   ├── 001_control_acceso.sql
│   │   └── 002_fix_sp_validacion.sql
│   └── scripts/                      # NUEVA - Scripts de utilidad
│       ├── reset_datos.sql
│       ├── diagnosticar_fk.sql
│       └── estadisticas_reportes.sql
│
├── scripts/                          # 🔧 NUEVA - Scripts Python
│   ├── limpiar_imagenes.py
│   ├── mover_archivos_temp.py
│   └── install.bat
│
├── models/                           # 📦 Modelos (ya existe)
│   ├── __init__.py
│   ├── database.py
│   ├── usuario.py
│   ├── registro.py
│   ├── imagen_pendiente.py
│   ├── imagen_registro.py
│   ├── catalogos.py
│   └── reporte.py
│
├── utils/                            # 🛠️ Utilidades (ya existe)
│   ├── __init__.py
│   ├── excel_exporter.py
│   └── file_handler.py
│
├── templates/                        # 🎨 Templates (ya existe)
│   ├── base.html
│   ├── login.html
│   ├── dashboard_content.html
│   └── desvios_content.html
│
├── static/                           # 📁 Archivos estáticos
│   ├── css/                          # NUEVA - Estilos
│   │   └── desvios.css
│   ├── js/                           # NUEVA - JavaScript
│   │   ├── desvios-utils.js         # ✅ Ya creado
│   │   ├── desvios-main.js          # Pendiente
│   │   ├── desvios-modales.js       # Pendiente
│   │   └── desvios-validacion.js    # Pendiente
│   ├── images/                       # NUEVA - Imágenes del sistema
│   │   ├── planet.png
│   │   └── image-removebg-preview.png
│   └── uploads/                      # Uploads de usuarios
│       ├── .gitkeep
│       └── temp/
│
└── .kiro/                            # ⚙️ Configuración Kiro
    └── specs/
```

## Acciones de Reorganización

### 1. Crear carpetas nuevas
- `docs/`
- `database/schema/`
- `database/stored_procedures/`
- `database/migrations/`
- `database/scripts/`
- `scripts/`
- `static/css/`
- `static/images/`

### 2. Mover archivos de documentación
```
*.md → docs/
```

### 3. Mover archivos SQL
```
database.sql → database/schema/
stored_procedures.sql → database/stored_procedures/sp_registros.sql
IMPLEMENTAR_CONTROL_ACCESO_ROLES.sql → database/migrations/001_control_acceso.sql
fix_*.sql → database/migrations/
*_estadisticas.sql → database/scripts/
reset_*.sql → database/scripts/
diagnosticar_*.sql → database/scripts/
```

### 4. Mover scripts Python
```
limpiar_imagenes.py → scripts/
mover_archivos_temp.py → scripts/
install.bat → scripts/
```

### 5. Mover imágenes estáticas
```
static/planet.png → static/images/
static/image-removebg-preview.png → static/images/
```

### 6. Limpiar archivos temporales
```
fix_reporte_4.sql → ELIMINAR (temporal)
fix_rutas_temporales.sql → ELIMINAR (temporal)
```

## Beneficios
✅ Código más organizado y profesional
✅ Fácil de navegar y mantener
✅ Separación clara de responsabilidades
✅ Mejor para trabajo en equipo
✅ Preparado para crecimiento futuro
