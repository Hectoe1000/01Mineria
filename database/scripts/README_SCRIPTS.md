# Scripts SQL - Guía de Uso

## 📋 Scripts Disponibles

### 🔔 Sistema de Notificaciones

#### VERIFICAR_Y_PROBAR_NOTIFICACIONES.sql
**Uso:** Verificar que el sistema de notificaciones funciona correctamente
**Qué hace:**
- Verifica que la tabla `tbl_notificaciones` existe
- Muestra estructura y configuración
- Lista notificaciones actuales
- Prueba queries del endpoint `/api/notificaciones`

**Cuándo usar:** Para diagnosticar problemas o verificar el estado del sistema

---

#### CREAR_NOTIFICACIONES_PRUEBA_SIMPLE.sql
**Uso:** Crear notificaciones de prueba rápidamente
**Qué hace:**
- Crea 3 notificaciones para ADMINISTRADOR (tipo: IMAGEN_SUBIDA)
- Crea 3 notificaciones para SUPERVISOR (tipo: IMAGEN_RECHAZADA)

**Cuándo usar:** Para probar la campana de notificaciones sin tener que subir/rechazar imágenes reales

---

#### LIMPIAR_NOTIFICACIONES.sql
**Uso:** Eliminar todas las notificaciones
**Qué hace:**
- Muestra notificaciones antes de eliminar
- Elimina todas las notificaciones de la tabla
- Confirma eliminación

**Cuándo usar:** Para empezar con notificaciones limpias o limpiar notificaciones de prueba

---

### 🔄 Reset de Base de Datos

#### RESET_RAPIDO.sql ⚡
**Uso:** Reset completo más rápido
**Qué hace:**
- Elimina TODO (registros, imágenes pendientes, notificaciones, rechazos)
- Resetea auto_increment a 1
- Mantiene usuarios y catálogos

**Cuándo usar:** Para limpiar datos de prueba rápidamente

---

#### RESET_COMPLETO_DESDE_CERO.sql 🔄
**Uso:** Reset completo con información detallada
**Qué hace:**
- Elimina TODO (registros, imágenes pendientes, notificaciones, rechazos)
- Resetea auto_increment a 1
- Incluye verificaciones antes y después
- Muestra estadísticas detalladas

**Cuándo usar:** Para reset completo con información de lo que se eliminó

---

### 📊 Estadísticas

#### estadisticas_reportes.sql
**Uso:** Ver estadísticas de reportes
**Qué hace:**
- Muestra conteo de reportes por estado
- Estadísticas de imágenes pendientes
- Estadísticas de notificaciones
- Información general del sistema

**Cuándo usar:** Para obtener un resumen del estado del sistema

---

## 📁 Archivo Histórico

Los scripts antiguos, de debug o redundantes se movieron a:
```
database/scripts/archivo_historico/
```

Estos scripts se mantienen por referencia histórica pero ya no son necesarios para el uso diario.

---

## 🚀 Inicio Rápido

### Para probar notificaciones:
1. `VERIFICAR_Y_PROBAR_NOTIFICACIONES.sql` - Verificar estado
2. `CREAR_NOTIFICACIONES_PRUEBA_SIMPLE.sql` - Crear notificaciones de prueba
3. Abrir aplicación y verificar campana 🔔

### Para limpiar datos de prueba:
1. `RESET_RAPIDO.sql` - Limpiar todo rápidamente
2. O `LIMPIAR_NOTIFICACIONES.sql` - Solo limpiar notificaciones

### Para ver estadísticas:
1. `estadisticas_reportes.sql` - Ver resumen del sistema

---

## 📚 Documentación

Ver documentación completa en:
- `docs/INICIO_RAPIDO_NOTIFICACIONES.md` - Guía rápida de notificaciones
- `docs/CAMPANA_NOTIFICACIONES_TIEMPO_REAL.md` - Documentación completa del sistema
- `docs/README.md` - Índice de toda la documentación
