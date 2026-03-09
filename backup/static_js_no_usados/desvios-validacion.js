/**
 * VALIDACIÓN - Sistema de Reportes de Desvíos Ambientales
 * Sistema de validación de imágenes de levantamiento (Supervisor → Admin)
 */

// ============================================
// MODAL SUBIR LEVANTAMIENTO (SUPERVISOR)
// ============================================

let reporteIdActual = null;

/**
 * Abre el modal para subir imagen de levantamiento
 * @param {number} idReporte - ID del reporte
 */
function abrirModalSubirLevantamiento(idReporte) {
    reporteIdActual = idReporte;
    document.getElementById('modalSubirLevantamiento').classList.remove('hidden');
}

/**
 * Cierra el modal de subir levantamiento
 */
function cerrarModalSubirLevantamiento() {
    document.getElementById('modalSubirLevantamiento').classList.add('hidden');
    reporteIdActual = null;
    
    // Limpiar preview
    const preview = document.getElementById('previewLevantamiento');
    if (preview) preview.innerHTML = '';
    
    // Limpiar input
    const fileInput = document.getElementById('imagenLevantamiento');
    if (fileInput) fileInput.value = '';
}

/**
 * Sube la imagen de levantamiento
 */
function subirImagenLevantamiento() {
    const fileInput = document.getElementById('imagenLevantamiento');
    const file = fileInput.files[0];
    
    // Validar archivo
    const validacion = validarImagen(file, 5);
    if (!validacion.valido) {
        mostrarNotificacion(validacion.error, 'error');
        return;
    }
    
    const formData = new FormData();
    formData.append('imagen', file);
    
    // Mostrar loading
    const btnSubir = event.target;
    const restaurar = deshabilitarBoton(btnSubir, 'Subiendo...');
    
    fetch(`/reporte/${reporteIdActual}/subir-levantamiento`, {
        method: 'POST',
        body: formData
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            mostrarNotificacion(data.mensaje, 'success');
            cerrarModalSubirLevantamiento();
            cargarTablaReportes();
        } else {
            mostrarNotificacion(data.error || 'Error al subir imagen', 'error');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        mostrarNotificacion('Error al subir imagen', 'error');
    })
    .finally(() => {
        restaurar();
    });
}

/**
 * Previsualiza la imagen seleccionada
 */
function previsualizarLevantamiento() {
    const fileInput = document.getElementById('imagenLevantamiento');
    const preview = document.getElementById('previewLevantamiento');
    const file = fileInput.files[0];
    
    if (!file) {
        preview.innerHTML = '';
        return;
    }
    
    // Validar
    const validacion = validarImagen(file, 5);
    if (!validacion.valido) {
        mostrarNotificacion(validacion.error, 'warning');
        preview.innerHTML = '';
        return;
    }
    
    // Mostrar preview
    const reader = new FileReader();
    reader.onload = (e) => {
        preview.innerHTML = `
            <img src="${e.target.result}" 
                 class="rounded-lg max-h-48 mx-auto border-2 border-slate-200 dark:border-slate-700"
                 alt="Preview">
        `;
    };
    reader.readAsDataURL(file);
}

// ============================================
// MODAL VALIDAR LEVANTAMIENTO (ADMINISTRADOR)
// ============================================

let imagenPendienteActual = null;

/**
 * Abre el modal para validar imagen de levantamiento
 * @param {number} idReporte - ID del reporte
 */
function abrirModalValidarLevantamiento(idReporte) {
    // Obtener datos de la imagen pendiente
    fetch(`/reporte/${idReporte}/imagen-pendiente`)
        .then(response => response.json())
        .then(data => {
            if (data.error) {
                mostrarNotificacion(data.error, 'error');
                return;
            }
            
            // Guardar datos
            imagenPendienteActual = data;
            
            // Llenar información del reporte
            document.getElementById('validarCodigo').textContent = data.Codigo || '-';
            document.getElementById('validarUbicacion').textContent = data.Ubicacion || '-';
            document.getElementById('validarDescripcion').textContent = data.Descripcion || '-';
            document.getElementById('validarUsuario').textContent = data.UsuarioSubioDni || '-';
            
            // Formatear fecha
            if (data.FechaSubida) {
                const fecha = new Date(data.FechaSubida);
                document.getElementById('validarFecha').textContent = fecha.toLocaleString('es-PE');
            }
            
            // Mostrar imagen
            const rutaImagen = data.RutaArchivo.startsWith('static/') 
                ? '/' + data.RutaArchivo 
                : '/static/' + data.RutaArchivo;
            document.getElementById('imagenValidar').src = rutaImagen;
            
            // Mostrar modal
            document.getElementById('modalValidarLevantamiento').classList.remove('hidden');
        })
        .catch(error => {
            console.error('Error:', error);
            mostrarNotificacion('Error al cargar datos de la imagen', 'error');
        });
}

/**
 * Cierra el modal de validar levantamiento
 */
function cerrarModalValidarLevantamiento() {
    document.getElementById('modalValidarLevantamiento').classList.add('hidden');
    document.getElementById('motivoRechazoContainer').classList.add('hidden');
    document.getElementById('confirmarRechazoContainer').classList.add('hidden');
    document.getElementById('motivoRechazo').value = '';
    imagenPendienteActual = null;
}

/**
 * Muestra el campo de motivo de rechazo
 */
function mostrarMotivoRechazo() {
    document.getElementById('motivoRechazoContainer').classList.remove('hidden');
    document.getElementById('confirmarRechazoContainer').classList.remove('hidden');
}

/**
 * Aprueba la imagen de levantamiento
 */
function aprobarImagen() {
    if (!imagenPendienteActual) {
        mostrarNotificacion('No hay imagen seleccionada', 'error');
        return;
    }
    
    if (!confirm('¿Estás seguro de aprobar esta imagen? El reporte cambiará a estado CULMINADO.')) {
        return;
    }
    
    const boton = event.target;
    const restaurar = deshabilitarBoton(boton, 'Aprobando...');
    
    fetch(`/reporte/${imagenPendienteActual.idRegistro}/aprobar-levantamiento`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            id_imagen_pendiente: imagenPendienteActual.idImagenPendiente
        })
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            mostrarNotificacion(data.mensaje, 'success');
            cerrarModalValidarLevantamiento();
            cargarTablaReportes();
        } else {
            mostrarNotificacion(data.error || 'Error al aprobar imagen', 'error');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        mostrarNotificacion('Error al aprobar imagen', 'error');
    })
    .finally(() => {
        restaurar();
    });
}

/**
 * Rechaza la imagen de levantamiento
 */
function rechazarImagen() {
    if (!imagenPendienteActual) {
        mostrarNotificacion('No hay imagen seleccionada', 'error');
        return;
    }
    
    const motivo = document.getElementById('motivoRechazo').value.trim();
    
    if (!confirm('¿Estás seguro de rechazar esta imagen? El reporte volverá a estado PENDIENTE.')) {
        return;
    }
    
    const boton = event.target;
    const restaurar = deshabilitarBoton(boton, 'Rechazando...');
    
    fetch(`/reporte/${imagenPendienteActual.idRegistro}/rechazar-levantamiento`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            id_imagen_pendiente: imagenPendienteActual.idImagenPendiente,
            motivo: motivo || null
        })
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            mostrarNotificacion(data.mensaje, 'success');
            cerrarModalValidarLevantamiento();
            cargarTablaReportes();
        } else {
            mostrarNotificacion(data.error || 'Error al rechazar imagen', 'error');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        mostrarNotificacion('Error al rechazar imagen', 'error');
    })
    .finally(() => {
        restaurar();
    });
}

// ============================================
// INICIALIZACIÓN
// ============================================

document.addEventListener('DOMContentLoaded', () => {
    console.log('desvios-validacion.js cargado');
    
    // Event listener para preview de imagen
    const imagenInput = document.getElementById('imagenLevantamiento');
    if (imagenInput) {
        imagenInput.addEventListener('change', previsualizarLevantamiento);
    }
});


// Exponer funciones globalmente para uso desde HTML
window.abrirModalSubirLevantamiento = abrirModalSubirLevantamiento;
window.cerrarModalSubirLevantamiento = cerrarModalSubirLevantamiento;
window.subirImagenLevantamiento = subirImagenLevantamiento;
window.previsualizarLevantamiento = previsualizarLevantamiento;
window.abrirModalValidarLevantamiento = abrirModalValidarLevantamiento;
window.cerrarModalValidarLevantamiento = cerrarModalValidarLevantamiento;
window.mostrarMotivoRechazo = mostrarMotivoRechazo;
window.aprobarImagen = aprobarImagen;
window.rechazarImagen = rechazarImagen;

console.log('✅ desvios-validacion.js cargado');
