# Instrucciones de Prueba - Sistema Refactorizado

## ✅ Cambios Aplicados

El archivo `templates/desvios_content.html` ha sido actualizado para usar los módulos:

### Archivos Cargados:
1. **CSS**: `static/css/desvios.css?v=1.0`
2. **JS Utils**: `static/js/desvios-utils.js?v=1.0`
3. **JS Main**: `static/js/desvios-main.js?v=1.0`
4. **JS Modales**: `static/js/desvios-modales.js?v=1.0`
5. **JS Validación**: `static/js/desvios-validacion.js?v=1.0`

### Parámetro `?v=1.0`
Se agregó para forzar la recarga y evitar problemas de caché.

## 🧪 Pasos de Prueba

### 1. Reiniciar el Servidor
```bash
# Detener el servidor actual (Ctrl+C)
# Iniciar nuevamente
python app.py
```

### 2. Limpiar Caché del Navegador
- **Opción A**: Abrir en ventana de incógnito (`Ctrl + Shift + N`)
- **Opción B**: Hard refresh (`Ctrl + Shift + R`)
- **Opción C**: Limpiar caché completo (`Ctrl + Shift + Delete`)

### 3. Abrir la Consola del Navegador
1. Presiona `F12`
2. Ve a la pestaña "Console"
3. Deberías ver:
   ```
   ✅ Sistema modular cargado
   📦 Módulos: utils, main, modales, validacion
   👤 Rol actual: ADMINISTRADOR (o SUPERVISOR)
   desvios-utils.js cargado
   desvios-main.js cargado
   desvios-modales.js cargado
   desvios-validacion.js cargado
   ```

### 4. Verificar Carga de Archivos
1. En la consola, ve a la pestaña "Network"
2. Recarga la página
3. Busca los archivos:
   - `desvios.css` - Estado: 200 OK
   - `desvios-utils.js` - Estado: 200 OK
   - `desvios-main.js` - Estado: 200 OK
   - `desvios-modales.js` - Estado: 200 OK
   - `desvios-validacion.js` - Estado: 200 OK

### 5. Probar Funcionalidades

#### A) Tabla de Reportes
- [ ] La tabla se carga correctamente
- [ ] Los botones de acción aparecen
- [ ] La paginación funciona
- [ ] Los filtros funcionan

#### B) Formateo de Fechas
- [ ] Las fechas se muestran como `dd/mm/yyyy`
- [ ] NO se ven fechas en formato GMT

#### C) Modal Ver Detalles
- [ ] Click en 👁️ abre el modal
- [ ] Se muestran todos los datos
- [ ] Las fechas están formateadas
- [ ] Las imágenes se cargan
- [ ] El lightbox funciona

#### D) Notificaciones
- [ ] Las notificaciones toast aparecen
- [ ] Se ven correctamente (colores, iconos)
- [ ] Desaparecen automáticamente

#### E) Sistema de Validación (Supervisor)
- [ ] Botón 📤 "Subir" aparece en PENDIENTE
- [ ] Modal de subir se abre
- [ ] Preview de imagen funciona
- [ ] Se puede subir imagen

#### F) Sistema de Validación (Admin)
- [ ] Botón ✓ "Validar" aparece si hay imagen pendiente
- [ ] Modal de validar se abre
- [ ] Se muestra la imagen pendiente
- [ ] Aprobar funciona
- [ ] Rechazar funciona

## 🐛 Solución de Problemas

### Problema: "Función no definida"
**Causa**: Archivos JS no se cargaron
**Solución**:
1. Verifica en Network que los archivos se cargaron (200 OK)
2. Limpia caché del navegador
3. Verifica que los archivos existan en `static/js/`

### Problema: "Estilos no se aplican"
**Causa**: CSS no se cargó
**Solución**:
1. Verifica que `static/css/desvios.css` existe
2. Limpia caché
3. Verifica en Network que se cargó (200 OK)

### Problema: "Fechas en formato GMT"
**Causa**: Función `formatearFecha` no está disponible
**Solución**:
1. Verifica que `desvios-utils.js` se cargó
2. Abre consola y escribe: `typeof formatearFecha`
3. Debería decir: `"function"`

### Problema: "Botones no funcionan"
**Causa**: Event listeners no se registraron
**Solución**:
1. Verifica que todos los JS se cargaron
2. Revisa consola por errores
3. Verifica que `window.userRole` está definido

## 📊 Checklist de Validación

### Carga Inicial
- [ ] Servidor reiniciado
- [ ] Caché limpiado
- [ ] Consola sin errores
- [ ] Todos los archivos cargados (200 OK)
- [ ] Mensajes de log aparecen

### Funcionalidad Básica
- [ ] Tabla se carga
- [ ] Fechas formateadas correctamente
- [ ] Botones visibles
- [ ] Filtros funcionan
- [ ] Paginación funciona

### Modales
- [ ] Ver detalles funciona
- [ ] Crear funciona (Admin)
- [ ] Editar funciona (Admin)
- [ ] Eliminar funciona (Admin)
- [ ] Lightbox funciona

### Sistema de Validación
- [ ] Subir levantamiento (Supervisor)
- [ ] Validar levantamiento (Admin)
- [ ] Aprobar imagen (Admin)
- [ ] Rechazar imagen (Admin)

### Notificaciones
- [ ] Toast aparecen
- [ ] Colores correctos
- [ ] Desaparecen automáticamente

### Responsive
- [ ] Funciona en desktop
- [ ] Funciona en tablet
- [ ] Funciona en móvil

## ✅ Resultado Esperado

Si todo funciona correctamente:
- ✅ Sistema más rápido (archivos cacheados)
- ✅ Fechas en formato español
- ✅ Código más organizado
- ✅ Sin errores en consola
- ✅ Todas las funcionalidades operativas

## 🔄 Rollback (Si algo falla)

Si encuentras problemas críticos:

```bash
# Restaurar archivo original
cp templates/desvios_content.html.backup templates/desvios_content.html

# Reiniciar servidor
python app.py
```

## 📞 Soporte

Si necesitas ayuda:
1. Revisa la consola del navegador (F12)
2. Copia los errores que aparezcan
3. Verifica que todos los archivos existan
4. Consulta `docs/REFACTORIZACION_COMPLETADA.md`

---

**Fecha**: 2026-03-05
**Versión**: 1.0
**Estado**: ✅ Listo para probar
