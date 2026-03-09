# 🚀 Inicio Rápido: Múltiples Imágenes

## ⏱️ Implementación en 15 Minutos

### 📋 Requisitos Previos
- ✅ MySQL corriendo
- ✅ Python con Flask instalado
- ✅ Sistema actual funcionando

---

## 🎯 Paso 1: Base de Datos (5 min)

### Opción A: Desde Terminal
```bash
mysql -u root -p sistema_reportes < IMPLEMENTAR_MULTIPLES_IMAGENES.sql
```

### Opción B: Desde MySQL Workbench
1. Abrir archivo `IMPLEMENTAR_MULTIPLES_IMAGENES.sql`
2. Presionar `Ctrl+Shift+Enter` (ejecutar todo)
3. Esperar mensaje de éxito

### ✅ Verificar
```sql
-- Debe mostrar la tabla
SHOW TABLES LIKE 'Tbl_ImagenesRegistro';

-- Debe mostrar imágenes migradas
SELECT TipoImagen, COUNT(*) FROM Tbl_ImagenesRegistro GROUP BY TipoImagen;
```

---

## 🎯 Paso 2: Probar Backend (2 min)

```bash
# Ejecutar tests
python test_multiples_imagenes.py
```

**Resultado esperado:**
```
✅ PASS - Imports
✅ PASS - Conexión DB
✅ PASS - Tabla
✅ PASS - Stored Procedures
✅ PASS - Imágenes Migradas
✅ PASS - Métodos del Modelo
✅ PASS - Rutas API

RESULTADO: 7/7 tests pasaron
🎉 ¡Todos los tests pasaron! El backend está listo.
```

Si algún test falla, lee el mensaje de error y sigue las instrucciones.

---

## 🎯 Paso 3: Frontend (8 min)

### 1. Abrir archivo
```
templates/desvios_content.html
```

### 2. Modificar Inputs (2 min)

**BUSCAR** (línea ~700):
```html
<input type="file" name="evidencia" accept="image/*"
```

**REEMPLAZAR** con:
```html
<input type="file" name="evidencias" accept="image/*" multiple
       onchange="previewImages(this, 'preview-evidencias')"
```

**AGREGAR** después del input:
```html
<div id="preview-evidencias" class="image-preview-grid mt-3"></div>
```

**HACER LO MISMO** con `levantamiento` → `levantamientos`

### 3. Agregar Lightbox (1 min)

**COPIAR** de `FRONTEND_MULTIPLES_IMAGENES.html` la sección:
```html
<!-- Lightbox para ver imágenes en grande -->
<div id="lightbox" class="lightbox hidden">
...
</div>
```

**PEGAR** al final del archivo (antes de `</body>`)

### 4. Agregar Estilos (2 min)

**COPIAR** de `FRONTEND_MULTIPLES_IMAGENES.html` la sección:
```css
/* Galería de preview de imágenes */
.image-preview-grid {
...
}
```

**PEGAR** dentro de la etiqueta `<style>` existente

### 5. Agregar JavaScript (2 min)

**COPIAR** de `FRONTEND_MULTIPLES_IMAGENES.html` la sección:
```javascript
// ============================================
// GESTIÓN DE MÚLTIPLES IMÁGENES
// ============================================
```

**PEGAR** dentro de la etiqueta `<script>` existente (antes del cierre `</script>`)

### 6. Modificar verReporte() (1 min)

**BUSCAR** en la función `verReporte()`:
```javascript
// Manejar imágenes
const evidenciaContainer = document.getElementById('imagen-evidencia-container');
...
```

**REEMPLAZAR** toda esa sección con:
```javascript
// Cargar galería de imágenes
cargarGaleriaImagenes(id);
```

---

## 🎯 Paso 4: Probar (5 min)

### 1. Reiniciar Servidor
```bash
# Detener servidor (Ctrl+C)
# Iniciar de nuevo
python app.py
```

### 2. Abrir Navegador
```
http://localhost:5000
```

### 3. Crear Reporte con Múltiples Imágenes

1. Click en "Nuevo Reporte Ambiental"
2. Llenar formulario
3. En "Imágenes de Evidencia", seleccionar 3-5 imágenes
   - Windows: `Ctrl+Click` para seleccionar múltiples
   - Mac: `Cmd+Click`
4. ✅ Verificar que aparece preview de todas
5. Guardar
6. ✅ Verificar que se guardaron todas

### 4. Ver Galería

1. Click en botón "Ver" (ojo azul)
2. Scroll hasta "Evidencias"
3. ✅ Verificar galería con todas las imágenes
4. Click en una imagen
5. ✅ Verificar lightbox
6. Usar flechas ← → para navegar
7. Presionar `ESC` para cerrar

---

## ✅ Checklist Final

- [ ] Script SQL ejecutado sin errores
- [ ] Tests pasaron (7/7)
- [ ] Inputs modificados a `multiple`
- [ ] Lightbox agregado
- [ ] Estilos CSS agregados
- [ ] JavaScript agregado
- [ ] `verReporte()` modificado
- [ ] Servidor reiniciado
- [ ] Probado crear reporte con múltiples imágenes
- [ ] Probado ver galería
- [ ] Probado lightbox

---

## 🆘 Problemas Comunes

### ❌ "No aparece preview"
```
Solución: Verificar que agregaste onchange="previewImages(...)"
```

### ❌ "No se suben las imágenes"
```
Solución: Verificar que el nombre es "evidencias" (plural)
```

### ❌ "Error en base de datos"
```
Solución: Ejecutar de nuevo el script SQL
```

### ❌ "Lightbox no funciona"
```
Solución: Verificar que agregaste el HTML del lightbox
```

---

## 📚 Documentación Completa

Si necesitas más detalles:

- **`RESUMEN_MULTIPLES_IMAGENES.md`** - Resumen ejecutivo
- **`GUIA_IMPLEMENTACION_MULTIPLES_IMAGENES.md`** - Guía detallada
- **`FRONTEND_MULTIPLES_IMAGENES.html`** - Código completo
- **`MULTIPLES_IMAGENES_PLAN.md`** - Plan original

---

## 🎉 ¡Listo!

Tu sistema ahora soporta múltiples imágenes por reporte.

**Características nuevas:**
- ✅ Subir múltiples imágenes a la vez
- ✅ Preview antes de guardar
- ✅ Galería de imágenes
- ✅ Lightbox para ver en grande
- ✅ Navegación con teclado
- ✅ 100% compatible con sistema anterior

**Tiempo total:** ~15 minutos

---

## 📞 Soporte

Si tienes problemas:
1. Ejecutar `python test_multiples_imagenes.py`
2. Leer los mensajes de error
3. Consultar la documentación completa
4. Verificar la consola del navegador (F12)

