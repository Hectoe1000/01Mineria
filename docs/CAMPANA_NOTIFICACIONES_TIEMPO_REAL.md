# Campana de Notificaciones en Tiempo Real

## Fecha: 6 de marzo de 2026

## Resumen
Sistema de notificaciones en tiempo real con campana en el header que muestra alertas para supervisores (rechazos) y administradores (imágenes pendientes de validación).

---

## Características Principales

### 🔔 Campana de Notificaciones
- Ubicada en el header superior derecho
- Badge rojo animado con contador de notificaciones
- Dropdown con lista de notificaciones al hacer clic
- Actualización automática cada 30 segundos
- Sonido de notificación al recibir nuevas alertas

### 👤 Para Supervisores
**Tipo de Notificación:** Rechazos de imágenes

Muestra:
- ❌ Icono de rechazo
- Código del reporte
- Motivo del rechazo
- Fecha y hora del rechazo
- Click para ir directamente al reporte

### 👨‍💼 Para Administradores
**Tipo de Notificación:** Imágenes pendientes de validación

Muestra:
- 📸 Icono de imagen
- Código del reporte
- Ubicación del reporte
- Fecha de subida
- Click para ir directamente a validar

---

## Componentes Implementados

### 1. Frontend (templates/base.html)

#### Header con Campana
```html
<header class="bg-white dark:bg-gray-900 border-b sticky top-0 z-40">
    <!-- Título de sección -->
    <h1 id="header-title">Dashboard</h1>
    
    <!-- Campana de notificaciones -->
    <button id="btnNotificaciones" onclick="toggleNotificaciones()">
        <svg><!-- Icono de campana --></svg>
        <span id="badgeNotificaciones" class="badge">0</span>
    </button>
    
    <!-- Dropdown de notificaciones -->
    <div id="dropdownNotificaciones" class="hidden">
        <!-- Lista de notificaciones -->
    </div>
</header>
```

#### Sistema JavaScript
```javascript
// Polling cada 30 segundos
setInterval(() => {
    cargarNotificaciones();
}, 30000);

// Cargar notificaciones desde API
async function cargarNotificaciones() {
    const response = await fetch('/api/notificaciones');
    const data = await response.json();
    
    // Actualizar badge y lista
    actualizarBadge(data.total);
    renderizarNotificaciones(data.notificaciones);
    
    // Reproducir sonido si hay nuevas
    if (data.total > contadorAnterior) {
        reproducirSonidoNotificacion();
    }
}
```

### 2. Backend (app.py)

#### Endpoint: GET `/api/notificaciones`
```python
@app.route('/api/notificaciones')
@login_required
def obtener_notificaciones():
    """Obtiene notificaciones según el rol"""
    
    if session.get('rol') == 'SUPERVISOR':
        # Rechazos no vistos
        SELECT hr.*, r.Codigo
        FROM tbl_historial_rechazos hr
        WHERE r.idUsuarioRegistro = ? AND hr.Visto = 0
    
    elif session.get('rol') == 'ADMINISTRADOR':
        # Imágenes pendientes de validación
        SELECT DISTINCT r.*, ip.FechaSubida
        FROM tbl_imagenes_pendientes ip
        WHERE ip.Estado = 'PENDIENTE'
    
    return jsonify({
        'success': True,
        'notificaciones': [...],
        'total': count
    })
```

#### Endpoint: POST `/api/notificaciones/marcar-todas-vistas`
```python
@app.route('/api/notificaciones/marcar-todas-vistas', methods=['POST'])
@login_required
def marcar_todas_notificaciones_vistas():
    """Marca todas como vistas"""
    
    if session.get('rol') == 'SUPERVISOR':
        UPDATE tbl_historial_rechazos
        SET Visto = 1
        WHERE idUsuarioRegistro = ?
    
    return jsonify({'success': True})
```

---

## Flujo de Funcionamiento

### Escenario 1: Supervisor Recibe Rechazo

1. **Administrador rechaza imagen**
   - Se crea registro en `tbl_historial_rechazos` con `Visto = 0`

2. **Sistema detecta nueva notificación**
   - Polling cada 30 segundos consulta `/api/notificaciones`
   - Detecta que `total` aumentó de 0 a 1

3. **Campana se actualiza**
   - Badge rojo aparece con número "1"
   - Badge tiene animación `animate-pulse`
   - Se reproduce sonido de notificación (beep)

4. **Supervisor hace clic en campana**
   - Dropdown se abre mostrando la notificación
   - Muestra: ❌ Imagen Rechazada
   - Código: 001-01
   - Motivo: "Foto borrosa"
   - Fecha: "6 mar, 10:30"

5. **Supervisor hace clic en la notificación**
   - Cierra dropdown
   - Navega a sección "Desvíos Ambientales"
   - Abre automáticamente el modal "Subir Levantamiento"
   - Muestra alerta roja con el motivo del rechazo
   - Marca notificación como vista

6. **Badge desaparece**
   - Contador vuelve a 0
   - Badge se oculta

### Escenario 2: Administrador Recibe Imagen para Validar

1. **Supervisor sube imagen de levantamiento**
   - Se crea registro en `tbl_imagenes_pendientes` con `Estado = 'PENDIENTE'`

2. **Sistema detecta nueva notificación**
   - Polling consulta `/api/notificaciones`
   - Detecta nueva imagen pendiente

3. **Campana se actualiza**
   - Badge rojo aparece con número "1"
   - Se reproduce sonido de notificación

4. **Administrador hace clic en campana**
   - Dropdown muestra: 📸 Nueva Imagen para Validar
   - Código: 001-01
   - Ubicación: "Zona A - Sector 3"
   - Fecha: "6 mar, 10:35"

5. **Administrador hace clic en la notificación**
   - Navega a "Desvíos Ambientales"
   - Abre automáticamente el modal "Validar Levantamiento"
   - Muestra galería de imágenes pendientes

6. **Administrador valida o rechaza**
   - Si aprueba: imagen se elimina de pendientes
   - Si rechaza: se crea notificación para supervisor
   - Badge se actualiza en próximo polling

---

## Características Técnicas

### Polling Inteligente
- Intervalo: 30 segundos
- No bloquea la UI
- Maneja errores silenciosamente
- Se detiene al cerrar sesión

### Sonido de Notificación
```javascript
function reproducirSonidoNotificacion() {
    const audioContext = new AudioContext();
    const oscillator = audioContext.createOscillator();
    
    oscillator.frequency.value = 800; // Hz
    oscillator.type = 'sine';
    
    // Fade out suave
    gainNode.gain.exponentialRampToValueAtTime(0.01, time + 0.3);
    
    oscillator.start();
    oscillator.stop(time + 0.3);
}
```

### Navegación Directa
- Click en notificación → Abre modal correspondiente
- Usa `data-action` y `data-id` para encontrar botones
- Timeout de 500ms para esperar carga de contenido

### Diseño Responsive
- Dropdown de 384px de ancho (w-96)
- Máximo 10 notificaciones mostradas
- Scroll automático si hay más
- Modo oscuro compatible

---

## Estructura del Dropdown

```
┌─────────────────────────────────────┐
│ 🔔 Notificaciones  [Marcar todas]  │ ← Header verde
├─────────────────────────────────────┤
│ ❌  Imagen Rechazada                │
│     Código 001-01: Foto borrosa     │
│     6 mar, 10:30                    │ ← Notificación 1
├─────────────────────────────────────┤
│ 📸  Nueva Imagen para Validar       │
│     Código 001-02: Zona A           │
│     6 mar, 10:35                    │ ← Notificación 2
├─────────────────────────────────────┤
│              [Cerrar]                │ ← Footer
└─────────────────────────────────────┘
```

---

## Estados del Badge

| Estado | Apariencia | Descripción |
|--------|-----------|-------------|
| Sin notificaciones | Oculto | `hidden` class |
| 1-9 notificaciones | Badge rojo "N" | `bg-red-500 animate-pulse` |
| 10+ notificaciones | Badge rojo "10+" | Muestra número exacto |

---

## Interacciones del Usuario

### Click en Campana
1. Abre/cierra dropdown
2. Carga notificaciones frescas
3. No marca como vistas automáticamente

### Click en Notificación
1. Cierra dropdown
2. Navega a sección correspondiente
3. Abre modal automáticamente
4. Marca como vista (solo rechazos)

### Click en "Marcar todas como vistas"
1. Llama a `/api/notificaciones/marcar-todas-vistas`
2. Actualiza badge a 0
3. Muestra mensaje de éxito
4. Mantiene notificaciones en lista (para referencia)

### Click fuera del Dropdown
1. Cierra dropdown automáticamente
2. Event listener en `document`

---

## Optimizaciones

### Performance
- Consulta SQL optimizada con LIMIT 10
- Índices en `Visto`, `Estado`, `idUsuarioRegistro`
- Polling solo cuando usuario está activo
- Cache de contador anterior para detectar cambios

### UX
- Animación suave de apertura/cierre
- Hover effects en notificaciones
- Loading states durante fetch
- Fallback si falla el sonido

### Accesibilidad
- Aria labels en botones
- Contraste de colores WCAG AA
- Keyboard navigation (Esc para cerrar)
- Screen reader friendly

---

## Archivos Modificados

1. **templates/base.html**
   - Header con campana (líneas ~140-210)
   - JavaScript de notificaciones (líneas ~410-650)
   - Función `cargarContenido` actualizada

2. **app.py**
   - Endpoint `/api/notificaciones` (nuevo)
   - Endpoint `/api/notificaciones/marcar-todas-vistas` (nuevo)

---

## Pruebas Recomendadas

### Test 1: Recepción de Notificación
1. Como ADMINISTRADOR, rechazar una imagen
2. Como SUPERVISOR, esperar 30 segundos
3. Verificar que badge aparece con "1"
4. Verificar que suena el beep

### Test 2: Click en Notificación
1. Hacer clic en campana
2. Verificar que dropdown se abre
3. Hacer clic en una notificación
4. Verificar que abre el modal correcto

### Test 3: Marcar Todas como Vistas
1. Tener 3 notificaciones pendientes
2. Hacer clic en "Marcar todas como vistas"
3. Verificar que badge desaparece
4. Verificar mensaje de éxito

### Test 4: Polling Automático
1. Dejar la página abierta
2. Desde otra sesión, crear notificación
3. Esperar máximo 30 segundos
4. Verificar que badge se actualiza automáticamente

### Test 5: Modo Oscuro
1. Activar modo oscuro
2. Abrir dropdown de notificaciones
3. Verificar que colores son legibles
4. Verificar contraste adecuado

---

## Mejoras Futuras

### Nivel 1: Básico
- [ ] Filtro por tipo de notificación
- [ ] Búsqueda en notificaciones
- [ ] Paginación (más de 10)

### Nivel 2: Intermedio
- [ ] WebSocket para notificaciones instantáneas
- [ ] Notificaciones push del navegador
- [ ] Historial completo de notificaciones
- [ ] Configuración de sonido (on/off)

### Nivel 3: Avanzado
- [ ] Email al recibir notificación
- [ ] SMS/WhatsApp integration
- [ ] Notificaciones agrupadas por tipo
- [ ] Estadísticas de notificaciones

---

## Diferencias con Badge del Sidebar

| Característica | Badge Sidebar | Campana Header |
|---------------|---------------|----------------|
| Ubicación | Junto a "Desvíos Ambientales" | Header superior derecho |
| Actualización | Al cargar página | Cada 30 segundos |
| Interacción | Solo visual | Dropdown con lista |
| Sonido | No | Sí |
| Navegación | No | Sí, directa al reporte |
| Marcar vistas | Automático al abrir modal | Manual o al hacer click |

**Recomendación:** Mantener ambos sistemas:
- Badge sidebar: Indicador visual rápido
- Campana header: Sistema completo de notificaciones

---

## Estado Actual
✅ **COMPLETADO** - Sistema funcional con polling automático

## Próximos Pasos
1. Probar con usuarios reales
2. Ajustar intervalo de polling según necesidad
3. Considerar WebSocket para tiempo real instantáneo
4. Agregar configuración de preferencias de notificación

---

**Documentado por:** Kiro AI Assistant
**Fecha:** 6 de marzo de 2026
