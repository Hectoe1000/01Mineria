# Funcionalidades por Rol - Sistema de Control de Acceso

## SUPERVISOR

### Acceso al Sistema
- ✅ Login con DNI (8 dígitos) y contraseña
- ✅ Redirigido automáticamente a "Desvíos Ambientales"
- ✅ NO puede acceder al Dashboard

### Menú Lateral
- ✅ Solo ve opción "Desvíos Ambientales"
- ✅ NO ve opción "Dashboard"
- ✅ Botones "Modo Oscuro" y "Cerrar Sesión" disponibles

### Vista de Tabla de Reportes
- ✅ Ver todos los reportes (solo lectura)
- ✅ Filtrar por estado (PENDIENTE, PROCESO, CULMINADO)
- ✅ Paginación (10, 20, 50, 100 por página)
- ✅ Ver indicadores de imágenes (E = Evidencia, L = Levantamiento)

### Botones de Acción en Tabla

#### Para TODOS los reportes:
- ✅ **Ver** (botón azul con ojo)
  - Ver detalles completos del reporte
  - Ver galería de imágenes
  - Solo lectura, no puede editar

#### Para reportes en estado PENDIENTE:
- ✅ **Subir Levantamiento** (botón morado con flecha arriba)
  - Subir imagen de levantamiento
  - Drag & drop de imagen
  - Preview antes de subir
  - Al subir, el estado cambia automáticamente a PROCESO

#### NO disponibles para SUPERVISOR:
- ❌ Nuevo Reporte
- ❌ Exportar a Excel
- ❌ Editar reporte
- ❌ Eliminar reporte
- ❌ Validar imagen (solo Admin)

### Flujo de Trabajo del SUPERVISOR

1. **Login** → Ingresa con DNI y contraseña
2. **Vista Tabla** → Ve todos los reportes
3. **Filtrar** → Puede filtrar por estado PENDIENTE para ver reportes que necesitan levantamiento
4. **Ver Detalles** → Click en botón azul para ver información completa
5. **Subir Levantamiento** → En reportes PENDIENTES, click en botón morado
6. **Seleccionar Imagen** → Drag & drop o click para seleccionar
7. **Confirmar** → Click en "Subir Imagen"
8. **Resultado** → Estado cambia a PROCESO automáticamente

---

## ADMINISTRADOR

### Acceso al Sistema
- ✅ Login con DNI (8 dígitos) y contraseña
- ✅ Acceso completo al Dashboard
- ✅ Puede navegar entre Dashboard y Desvíos Ambientales

### Menú Lateral
- ✅ Opción "Dashboard" (vista de resumen)
- ✅ Opción "Desvíos Ambientales" (tabla completa)
- ✅ Indicador de pendientes de validación (badge rojo animado)
- ✅ Botones "Modo Oscuro" y "Cerrar Sesión"

### Dashboard
- ✅ Tarjeta con contador de reportes pendientes de validación
- ✅ Acceso rápido a validación
- ✅ Resumen de estadísticas

### Vista de Tabla de Reportes
- ✅ Ver todos los reportes
- ✅ Filtrar por estado
- ✅ Paginación
- ✅ Crear nuevos reportes
- ✅ Exportar a Excel

### Botones de Acción en Tabla

#### Para TODOS los reportes:
- ✅ **Ver** (botón azul con ojo)
- ✅ **Editar** (botón amarillo con lápiz)
- ✅ **Eliminar** (botón rojo con papelera)

#### Para reportes en estado PROCESO:
- ✅ **Validar** (botón verde con check)
  - Ver imagen subida por supervisor
  - Información de quién subió y cuándo
  - Aprobar → Estado cambia a CULMINADO
  - Rechazar → Estado vuelve a PENDIENTE

### Botones Superiores
- ✅ **Nuevo Reporte Ambiental** (tarjeta azul)
  - Formulario completo con todos los campos
  - Subir múltiples imágenes de evidencia
  - Subir múltiples imágenes de levantamiento
  
- ✅ **Exportar a Excel** (tarjeta verde)
  - Exporta todos los reportes filtrados
  - Incluye imágenes en el Excel
  - Formato .xlsx

### Flujo de Validación del ADMINISTRADOR

1. **Login** → Ingresa con DNI y contraseña
2. **Dashboard** → Ve contador de pendientes (si hay)
3. **Ir a Desvíos** → Click en menú o en tarjeta de pendientes
4. **Filtrar PROCESO** → Ver reportes que esperan validación
5. **Click Validar** → Botón verde en reportes PROCESO
6. **Ver Imagen** → Revisar imagen subida por supervisor
7. **Decidir:**
   - **Aprobar** → Estado cambia a CULMINADO, imagen se guarda permanentemente
   - **Rechazar** → Estado vuelve a PENDIENTE, imagen se elimina, puede agregar motivo

---

## Comparación de Funcionalidades

| Funcionalidad | SUPERVISOR | ADMINISTRADOR |
|--------------|------------|---------------|
| Ver reportes | ✅ | ✅ |
| Filtrar/Paginar | ✅ | ✅ |
| Ver detalles | ✅ | ✅ |
| Crear reporte | ❌ | ✅ |
| Editar reporte | ❌ | ✅ |
| Eliminar reporte | ❌ | ✅ |
| Exportar Excel | ❌ | ✅ |
| Subir levantamiento | ✅ (solo PENDIENTE) | ❌ |
| Validar imagen | ❌ | ✅ (solo PROCESO) |
| Acceso Dashboard | ❌ | ✅ |
| Ver pendientes | ❌ | ✅ |

---

## Flujo de Estados

```
┌─────────────┐
│  PENDIENTE  │ ← Reporte creado sin levantamiento
└──────┬──────┘
       │
       │ SUPERVISOR sube imagen
       ↓
┌─────────────┐
│   PROCESO   │ ← Esperando validación del Admin
└──────┬──────┘
       │
       ├─→ ADMIN APRUEBA
       │   ↓
       │   ┌─────────────┐
       │   │  CULMINADO  │ ← Imagen guardada permanentemente
       │   └─────────────┘
       │
       └─→ ADMIN RECHAZA
           ↓
           Vuelve a PENDIENTE (imagen eliminada)
```

---

## Notas Importantes

### Para SUPERVISOR:
- Solo puede subir UNA imagen por reporte
- La imagen se guarda en carpeta temporal hasta que Admin apruebe
- No puede editar ni eliminar la imagen una vez subida
- Si Admin rechaza, puede volver a subir otra imagen

### Para ADMINISTRADOR:
- Puede crear reportes con múltiples imágenes desde el inicio
- Puede editar reportes en cualquier estado
- Al aprobar, la imagen se mueve de carpeta temporal a permanente
- Al rechazar, puede agregar un motivo (opcional)

### Optimización para Baja Conectividad:
- Todas las operaciones usan Stored Procedures
- 1 operación = 1 request a la base de datos
- Reducción del 77% en número de requests
- Catálogos se cargan en una sola llamada
