/**
 * Módulo de Validación de Imágenes - Desvíos Ambientales
 * Maneja aprobación y rechazo de imágenes de levantamiento
 * 
 * @module validation
 * @author Sistema de Desvíos Ambientales
 * @version 1.0.0
 */

/**
 * Aprueba todas las imágenes pendientes de un reporte
 * Cambia el estado del reporte a CULMINADO
 */
export function aprobarImagen() {
    // Acceder a la variable global
    const imagenes = window.imagenesPendientesActuales || [];
    
    if (!imagenes || imagenes.length === 0) {
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('No hay imágenes pendientes', 'error');
        }
        return;
    }
    
    const mensaje = `¿Aprobar TODAS las ${imagenes.length} imagen(es)? El reporte cambiará a estado CULMINADO.`;
    
    if (!confirm(mensaje)) {
        return;
    }
    
    // Aprobar todas las imágenes
    const idReporte = imagenes[0].idRegistro;
    const idsImagenes = imagenes.map(img => img.idImagenPendiente);
    
    fetch(`/reporte/${idReporte}/aprobar-levantamiento`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            ids_imagenes: idsImagenes
        })
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion(data.mensaje || 'Imágenes aprobadas exitosamente', 'success');
            }
            if (window.cerrarModalValidarLevantamiento) {
                window.cerrarModalValidarLevantamiento();
            }
            if (window.cargarContenido) {
                window.cargarContenido('desvios');
            }
        } else {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion(data.error || 'Error al aprobar imágenes', 'error');
            }
        }
    })
    .catch(error => {
        console.error('Error:', error);
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('Error al aprobar imágenes', 'error');
        }
    });
}

/**
 * Rechaza todas las imágenes pendientes con un motivo
 * Notifica al supervisor del rechazo
 */
export function rechazarImagen() {
    // Acceder a la variable global
    const imagenes = window.imagenesPendientesActuales || [];
    
    if (!imagenes || imagenes.length === 0) {
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('No hay imágenes pendientes', 'error');
        }
        return;
    }
    
    const motivoInput = document.getElementById('motivoRechazo');
    if (!motivoInput) {
        console.error('Campo motivoRechazo no encontrado');
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('Error: Campo de motivo no disponible', 'error');
        }
        return;
    }
    
    const motivo = motivoInput.value.trim();
    
    // Validar que se haya ingresado un motivo
    if (!motivo || motivo === '') {
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('Debes especificar un motivo de rechazo', 'error');
        }
        motivoInput.focus();
        return;
    }
    
    const mensaje = `¿Rechazar TODAS las ${imagenes.length} imagen(es)? El supervisor será notificado del motivo.`;
    
    if (!confirm(mensaje)) {
        return;
    }
    
    const idReporte = imagenes[0].idRegistro;
    const idsImagenes = imagenes.map(img => img.idImagenPendiente);
    
    fetch(`/reporte/${idReporte}/rechazar-levantamiento`, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json'
        },
        body: JSON.stringify({
            ids_imagenes: idsImagenes,
            motivo: motivo
        })
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion(data.mensaje || 'Imágenes rechazadas. Supervisor notificado.', 'success');
            }
            if (window.cerrarModalValidarLevantamiento) {
                window.cerrarModalValidarLevantamiento();
            }
            if (window.cargarContenido) {
                window.cargarContenido('desvios');
            }
        } else {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion(data.error || 'Error al rechazar imágenes', 'error');
            }
        }
    })
    .catch(error => {
        console.error('Error:', error);
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('Error al rechazar imágenes', 'error');
        }
    });
}
