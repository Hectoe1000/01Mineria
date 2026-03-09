# 🚀 Inicio Rápido: Sistema de Notificaciones

## ✅ La Tabla Ya Existe

Si la tabla `tbl_notificaciones` ya existe en tu base de datos, solo necesitas:

### Paso 1: Verificar que Todo Funciona (2 minutos)

Ejecuta este script en MySQL Workbench:
```
database/scripts/VERIFICAR_Y_PROBAR_NOTIFICACIONES.sql
```

Este script:
- ✅ Verifica que la tabla existe
- ✅ Muestra la estructura
- ✅ Lista notificaciones actuales
- ✅ Prueba las queries del endpoint

### Paso 2: Crear Notificaciones de Prueba (1 minuto)

Si NO hay notificaciones o quieres probar, ejecuta:
```
database/scripts/CREAR_NOTIFICACIONES_PRUEBA_SIMPLE.sql
```

### Paso 3: Probar en la Aplicación (2 minutos)

1. **Reinicia el servidor Flask** (si está corriendo)
2. **Login como ADMINISTRADOR** (DNI: 12345678)
3. **Verifica la campana** 🔔 en el header
4. **Deberías ver**:
   - Badge rojo con número de notificaciones
   - Al hacer clic, dropdown con lista

## 🐛 Si No Funciona

### Problema: No veo la campana
**Solución**: Verifica que `base.html` tiene el código de notificaciones (ya debería estar)

### Problema: Error 500 en `/api/notificaciones`
**Solución**: 
1. Abre DevTools → Network
2. Busca el request a `/api/notificaciones`
3. Ve el error específico
4. Ejecuta `VERIFICAR_Y_PROBAR_NOTIFICACIONES.sql` para diagnosticar

### Problema: Badge no aparece
**Solución**: 
1. Verifica que hay notificaciones no vistas:
   ```sql
   SELECT COUNT(*) FROM tbl_notificaciones WHERE Visto = 0;
   ```
2. Si es 0, ejecuta `CREAR_NOTIFICACIONES_PRUEBA_SIMPLE.sql`

### Problema: La tabla NO existe (Error 1146)
**Solución**: Ejecuta el script completo:
```
database/scripts/FIX_NOTIFICACIONES_COMPLETO.sql
```

## 📊 Verificar Notificaciones en la Base de Datos

```sql
-- Ver todas las notificaciones
SELECT * FROM tbl_notificaciones ORDER BY FechaCreacion DESC;

-- Ver notificaciones no vistas
SELECT * FROM tbl_notificaciones WHERE Visto = 0;

-- Contar por usuario
SELECT 
    u.Dni,
    COUNT(*) as Total,
    SUM(CASE WHEN n.Visto = 0 THEN 1 ELSE 0 END) as NoVistas
FROM tbl_notificaciones n
INNER JOIN tbl_usuario u ON n.idUsuarioDestino = u.idUsuario
GROUP BY u.Dni;
```

## 🎯 Flujo Normal de Uso

### Cuando un SUPERVISOR sube imágenes:
1. Las imágenes se guardan
2. Se crea notificación automática para ADMINISTRADORES
3. Los administradores ven badge rojo en la campana
4. Al hacer clic, ven: "Nueva imagen subida para el reporte XXX"

### Cuando un ADMINISTRADOR rechaza imágenes:
1. Las imágenes se eliminan
2. Se crea notificación automática para SUPERVISORES
3. Los supervisores ven badge rojo en la campana
4. Al hacer clic, ven: "Imagen rechazada para el reporte XXX: [motivo]"

## ⏱️ Tiempo Total

- Verificar: 2 minutos
- Crear notificaciones de prueba: 1 minuto
- Probar en aplicación: 2 minutos

**Total: ~5 minutos**

## 📚 Más Información

- **Guía completa**: `docs/INSTRUCCIONES_CORRECCION_NOTIFICACIONES.md`
- **Checklist**: `docs/CHECKLIST_NOTIFICACIONES.md`
- **Scripts disponibles**: `database/scripts/README_SCRIPTS.md`
