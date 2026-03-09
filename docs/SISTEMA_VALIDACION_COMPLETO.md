# ✅ Sistema de Validación de Imágenes - COMPLETO

## 🎯 Funcionalidad Implementada

### 1. Supervisor Sube Múltiples Imágenes
- ✅ Modal permite seleccionar múltiples archivos
- ✅ Preview de todas las imágenes antes de subir
- ✅ Se guardan en `tbl_imagenes_pendientes` (tabla temporal)
- ✅ Estado del reporte cambia automáticamente a PROCESO

### 2. Administrador Valida Imágenes
- ✅ Botón verde "Validar" aparece solo cuando hay imágenes pendientes
- ✅ Modal muestra TODAS las imágenes en galería
- ✅ Puede ver información del reporte y usuario que subió
- ✅ Dos opciones: Aprobar o Rechazar

### 3. Flujo de Aprobación
**Cuando el admin APRUEBA:**
1. ✅ Todas las imágenes se mueven de `/temp/` a carpeta definitiva
2. ✅ Se insertan en `Tbl_ImagenesRegistro` con tipo LEVANTAMIENTO
3. ✅ Se marcan como APROBADAS en `tbl_imagenes_pendientes`
4. ✅ Estado del reporte cambia a CULMINADO
5. ✅ Las imágenes se visualizan en "Ver detalles"

### 4. Flujo de Rechazo
**Cuando el admin RECHAZA:**
1. ✅ Todas las imágenes se eliminan de `tbl_imagenes_pendientes`
2. ✅ Todos los archivos físicos se eliminan del servidor
3. ✅ Estado del reporte vuelve a PENDIENTE
4. ✅ Supervisor puede volver a subir nuevas imágenes
5. ✅ El ciclo se repite hasta que sean aprobadas

## 📊 Flujo Completo

```
┌─────────────────────────────────────────────────────────────┐
│ ESTADO: PENDIENTE                                           │
│ - Reporte creado                                            │
│ - Supervisor ve botón morado "Subsanar"                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
                    Supervisor sube 2-3 imágenes
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ ESTADO: PROCESO                                             │
│ - Imágenes en tbl_imagenes_pendientes                      │
│ - Administrador ve botón verde "Validar"                   │
└─────────────────────────────────────────────────────────────┘
                            ↓
                    Admin hace clic en "Validar"
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ MODAL DE VALIDACIÓN                                         │
│ - Galería con TODAS las imágenes                           │
│ - Info del reporte y usuario                               │
│ - Botones: Aprobar / Rechazar                              │
└─────────────────────────────────────────────────────────────┘
                            ↓
                ┌───────────┴───────────┐
                ↓                       ↓
        APROBAR                     RECHAZAR
                ↓                       ↓
┌───────────────────────────┐  ┌──────────────────────────┐
│ ESTADO: CULMINADO         │  │ ESTADO: PENDIENTE        │
│ - Imágenes en             │  │ - Imágenes eliminadas    │
│   Tbl_ImagenesRegistro    │  │ - Archivos eliminados    │
│ - Se ven en "Ver detalles"│  │ - Supervisor sube de     │
│ - Proceso terminado       │  │   nuevo                  │
└───────────────────────────┘  └──────────────────────────┘
```

## 🗂️ Tablas Involucradas

### tbl_imagenes_pendientes (Temporal)
- **Propósito**: Almacenar imágenes mientras esperan validación
- **Campos**: idImagenPendiente, idRegistro, RutaArchivo, Estado, FechaSubida, idUsuarioSubio
- **Estados**: PENDIENTE, APROBADA
- **Limpieza**: Se eliminan al rechazar o después de aprobar

### Tbl_ImagenesRegistro (Definitivo)
- **Propósito**: Almacenar imágenes aprobadas permanentemente
- **Campos**: idImagenRegistro, idRegistro, TipoImagen, RutaArchivo, Descripcion, Orden
- **Tipos**: EVIDENCIA, LEVANTAMIENTO
- **Visualización**: Se muestran en modal "Ver detalles"

## 🔧 Archivos Modificados

### Backend (Python)
- `app.py`:
  - `/reporte/<id>/imagen-pendiente` - Obtiene TODAS las imágenes pendientes
  - `/reporte/<id>/subir-levantamiento` - Guarda múltiples imágenes
  - `/reporte/<id>/aprobar-levantamiento` - Aprueba TODAS las imágenes
  - `/reporte/<id>/rechazar-levantamiento` - Rechaza y elimina TODAS
  - `/reporte/<id>/imagenes` - Obtiene imágenes para "Ver detalles"

### Frontend (HTML/JS)
- `templates/desvios_content.html`:
  - Modal del supervisor con múltiples imágenes
  - Modal de validación con galería
  - Funciones JavaScript para aprobar/rechazar múltiples

### Base de Datos (SQL)
- `RECREAR_SP_SUBIR_IMAGEN.sql` - SP para subir imágenes
- `FIX_COMPLETO_VALIDACION.sql` - Corrección de SPs
- `RESET_SIMPLE.sql` - Reset para pruebas

## 🧪 Cómo Probar

### Prueba 1: Flujo de Aprobación
1. **Como SUPERVISOR (usuario 2)**:
   - Busca reporte en PENDIENTE
   - Clic en "Subsanar"
   - Selecciona 3 imágenes (Ctrl + clic)
   - Sube las imágenes
   - Verifica que estado cambie a PROCESO

2. **Como ADMINISTRADOR (usuario 1)**:
   - Busca el reporte en PROCESO
   - Clic en botón verde "Validar"
   - Verifica que se muestren las 3 imágenes en galería
   - Clic en "Aprobar"
   - Confirma

3. **Verificar resultado**:
   - Estado debe ser CULMINADO
   - Clic en "Ver detalles"
   - Deben aparecer las 3 imágenes de levantamiento

### Prueba 2: Flujo de Rechazo
1. **Como SUPERVISOR (usuario 2)**:
   - Busca reporte en PENDIENTE
   - Sube 2 imágenes
   - Estado → PROCESO

2. **Como ADMINISTRADOR (usuario 1)**:
   - Clic en "Validar"
   - Clic en "Rechazar"
   - Escribe motivo (opcional)
   - Confirma

3. **Verificar resultado**:
   - Estado debe volver a PENDIENTE
   - Imágenes eliminadas de BD y servidor
   - Supervisor puede volver a subir

4. **Como SUPERVISOR (usuario 2)**:
   - Busca el mismo reporte (ahora PENDIENTE)
   - Botón "Subsanar" debe estar disponible
   - Sube nuevas imágenes
   - Repite el ciclo

## 📝 Notas Importantes

1. **Múltiples imágenes**: El sistema maneja múltiples imágenes en cada paso
2. **Validación en bloque**: Se aprueban o rechazan TODAS las imágenes juntas
3. **Limpieza automática**: Al rechazar, todo se elimina automáticamente
4. **Ciclo infinito**: El supervisor puede subir cuantas veces sea necesario
5. **Visualización**: Solo las imágenes aprobadas se ven en "Ver detalles"

## ✅ Estado Final

El sistema está **100% funcional** y cumple con todos los requerimientos:
- ✅ Supervisor sube múltiples imágenes
- ✅ Administrador valida en galería
- ✅ Aprobar mueve a tabla definitiva
- ✅ Rechazar elimina y permite resubir
- ✅ Visualización en "Ver detalles"

---

**Fecha de implementación**: 06/03/2026  
**Estado**: COMPLETO Y FUNCIONAL  
**Versión**: 1.0
