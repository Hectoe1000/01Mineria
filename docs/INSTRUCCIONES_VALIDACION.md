# 🔧 Instrucciones para Activar el Botón de Validación

## 📋 Problema Actual

El reporte **001-13** está en estado **PROCESO** pero no aparece el botón verde "Validar" para el administrador.

## 🎯 Causa

Hay dos problemas en los stored procedures:

1. **sp_obtener_imagenes_pendientes_validacion**: Intenta acceder a columna `us.Nombre` que no existe
2. **sp_obtener_registros**: Calcula el campo `TieneImagenPendiente` pero puede tener inconsistencias

## ✅ Solución Paso a Paso

### PASO 1: Ejecutar el Script de Corrección

1. Abre **MySQL Workbench**
2. Conéctate a la base de datos `sistema_reportes`
3. Abre el archivo **`FIX_COMPLETO_VALIDACION.sql`**
4. Ejecuta TODO el script (Ctrl+Shift+Enter)
5. Verifica que aparezcan los mensajes de éxito

### PASO 2: Verificar la Tabla

Ejecuta esta consulta para verificar el nombre de la tabla:

```sql
USE sistema_reportes;
SHOW TABLES LIKE '%imagen%';
```

Debes ver: `tbl_imagenes_pendientes` (plural)

Si ves `tbl_imagen_pendiente` (singular), ejecuta:

```sql
RENAME TABLE tbl_imagen_pendiente TO tbl_imagenes_pendientes;
```

### PASO 3: Verificar Datos del Reporte 001-13

```sql
-- Ver el reporte
SELECT r.idRegistro, r.Codigo, e.Estado
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
WHERE r.Codigo = '001-13';

-- Ver si tiene imágenes pendientes
SELECT * FROM tbl_imagenes_pendientes WHERE idRegistro = 13;
```

### PASO 4: Reiniciar el Servidor Flask

```bash
# Detén el servidor (Ctrl+C en la terminal)
# Vuelve a iniciar
python app.py
```

### PASO 5: Probar en el Navegador

1. **Como Administrador (usuario 1)**:
   - Entra a "Desvíos Ambientales"
   - Busca el reporte 001-13
   - Debes ver el botón verde "Validar"
   - Haz clic para ver las imágenes pendientes

## 🔍 Diagnóstico Adicional

Si después de ejecutar el script NO aparece el botón, ejecuta:

```sql
-- Ver el campo TieneImagenPendiente calculado
SELECT 
    r.idRegistro,
    r.Codigo,
    e.Estado,
    IF(ip.idImagenPendiente IS NOT NULL, 1, 0) as TieneImagenPendiente,
    COUNT(ip.idImagenPendiente) as CantidadImagenes
FROM Tbl_Registro r
INNER JOIN Tbl_Estado e ON r.idEstado = e.idEstado
LEFT JOIN tbl_imagenes_pendientes ip ON r.idRegistro = ip.idRegistro AND ip.Estado = 'PENDIENTE'
WHERE r.Codigo = '001-13'
GROUP BY r.idRegistro, r.Codigo, e.Estado;
```

Debe retornar:
- `TieneImagenPendiente = 1` (si hay imágenes pendientes)
- `CantidadImagenes > 0` (número de imágenes)

## 📊 Cómo Funciona el Botón de Validación

El botón "Validar" aparece cuando se cumplen TODAS estas condiciones:

1. ✅ El reporte está en estado **PROCESO**
2. ✅ Existe al menos una imagen en `tbl_imagenes_pendientes` con `Estado = 'PENDIENTE'`
3. ✅ El campo `TieneImagenPendiente = 1` (calculado por el SP)
4. ✅ El usuario tiene rol **ADMINISTRADOR**

## 🐛 Si Aún No Funciona

Ejecuta el script de diagnóstico:

```bash
# En MySQL Workbench
source DIAGNOSTICO_TABLAS.sql;
```

Y envíame los resultados para ayudarte mejor.

## 📝 Archivos Importantes

- `FIX_COMPLETO_VALIDACION.sql` - Script principal de corrección
- `DIAGNOSTICO_TABLAS.sql` - Script de diagnóstico
- `models/imagen_pendiente.py` - Modelo Python (ya corregido)
- `app.py` - Endpoint de subida de imágenes (línea 530-600)

---

**Fecha**: 06/03/2026  
**Prioridad**: ALTA  
**Estado**: Pendiente de ejecución
