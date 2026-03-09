/**
 * Módulo de Gestión de Formularios - Desvíos Ambientales
 * Maneja envío de formularios, validación y carga de datos
 * 
 * @module forms
 * @author Sistema de Desvíos Ambientales
 * @version 1.0.0
 */

/**
 * Envía el formulario de nuevo reporte
 * @param {Event} event - Evento de submit del formulario
 * @returns {boolean} false para prevenir submit por defecto
 */
export function enviarFormularioNuevo(event) {
    event.preventDefault();
    
    const form = document.getElementById('formNuevo');
    if (!form) {
        console.error('Formulario formNuevo no encontrado');
        return false;
    }
    
    const formData = new FormData(form);
    
    // Mostrar indicador de carga
    const btnSubmit = form.querySelector('button[type="submit"]');
    if (!btnSubmit) {
        console.error('Botón de submit no encontrado');
        return false;
    }
    
    const btnText = btnSubmit.innerHTML;
    btnSubmit.disabled = true;
    btnSubmit.innerHTML = '<i class="fas fa-spinner fa-spin mr-2"></i>Guardando...';
    
    fetch('/desvios-ambientales', {
        method: 'POST',
        body: formData
    })
    .then(response => {
        if (response.redirected) {
            // Si hay redirección, recargar el contenido
            if (window.cerrarModalNuevo) window.cerrarModalNuevo();
            if (window.cargarContenido) window.cargarContenido('desvios');
            return null;
        }
        return response.text();
    })
    .then(html => {
        if (html) {
            // Recargar el contenido de la página
            if (window.cerrarModalNuevo) window.cerrarModalNuevo();
            if (window.cargarContenido) window.cargarContenido('desvios');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        alert('Error al guardar el reporte');
    })
    .finally(() => {
        btnSubmit.disabled = false;
        btnSubmit.innerHTML = btnText;
    });
    
    return false;
}

/**
 * Envía el formulario de edición de reporte
 * @param {Event} event - Evento de submit del formulario
 * @returns {boolean} false para prevenir submit por defecto
 */
export function enviarFormularioEditar(event) {
    event.preventDefault();
    
    const form = document.getElementById('formEditar');
    if (!form) {
        console.error('Formulario formEditar no encontrado');
        return false;
    }
    
    const formData = new FormData(form);
    const reporteIdInput = document.getElementById('edit-id');
    
    if (!reporteIdInput) {
        console.error('Campo edit-id no encontrado');
        return false;
    }
    
    const reporteId = reporteIdInput.value;
    
    // Mostrar indicador de carga
    const btnSubmit = form.querySelector('button[type="submit"]');
    if (!btnSubmit) {
        console.error('Botón de submit no encontrado');
        return false;
    }
    
    const btnText = btnSubmit.innerHTML;
    btnSubmit.disabled = true;
    btnSubmit.innerHTML = '<i class="fas fa-spinner fa-spin mr-2"></i>Guardando...';
    
    fetch('/reporte/' + reporteId + '/editar', {
        method: 'POST',
        body: formData
    })
    .then(response => {
        if (response.redirected) {
            if (window.cerrarModalEditar) window.cerrarModalEditar();
            if (window.cargarContenido) window.cargarContenido('desvios');
            return null;
        }
        return response.text();
    })
    .then(html => {
        if (html) {
            if (window.cerrarModalEditar) window.cerrarModalEditar();
            if (window.cargarContenido) window.cargarContenido('desvios');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        alert('Error al actualizar el reporte');
    })
    .finally(() => {
        btnSubmit.disabled = false;
        btnSubmit.innerHTML = btnText;
    });
    
    return false;
}

/**
 * Sube imágenes de levantamiento (supervisor)
 * Valida archivos y muestra progreso
 * @param {Event} event - Evento del click en el botón
 */
export function subirImagenLevantamiento(event) {
    // Prevenir comportamiento por defecto si existe el evento
    if (event) {
        event.preventDefault();
    }
    
    const fileInput = document.getElementById('imagenLevantamiento');
    if (!fileInput) {
        console.error('Input imagenLevantamiento no encontrado');
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('Error: Campo de imagen no encontrado', 'error');
        }
        return;
    }
    
    const files = fileInput.files;
    
    if (!files || files.length === 0) {
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('Por favor selecciona al menos una imagen', 'error');
        }
        return;
    }
    
    // Validar cada archivo
    for (let i = 0; i < files.length; i++) {
        const file = files[i];
        
        // Validar tipo de archivo
        if (!file.type.startsWith('image/')) {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion(`El archivo "${file.name}" no es una imagen válida`, 'error');
            }
            return;
        }
        
        // Validar tamaño (máx 16MB)
        if (file.size > 16 * 1024 * 1024) {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion(`La imagen "${file.name}" no debe superar 16MB`, 'error');
            }
            return;
        }
    }
    
    const formData = new FormData();
    
    // Agregar todas las imágenes al FormData
    for (let i = 0; i < files.length; i++) {
        formData.append('imagenes', files[i]);
    }
    
    // Obtener ID del reporte actual
    const reporteIdActual = window.reporteIdActual || window.getReporteIdActual?.();
    
    if (!reporteIdActual) {
        console.error('No se encontró reporteIdActual');
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('Error: No se pudo identificar el reporte', 'error');
        }
        return;
    }
    
    // Mostrar loading - buscar el botón correctamente
    let btnSubir = event?.target;
    if (!btnSubir) {
        // Si no hay evento, buscar el botón por otro método
        btnSubir = document.querySelector('button[onclick*="subirImagenLevantamiento"]');
    }
    
    let btnText = '';
    if (btnSubir) {
        btnText = btnSubir.innerHTML;
        btnSubir.disabled = true;
        btnSubir.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Subiendo ' + files.length + ' imagen(es)...';
    }
    
    fetch(`/reporte/${reporteIdActual}/subir-levantamiento`, {
        method: 'POST',
        body: formData
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion(data.mensaje || `${files.length} imagen(es) subida(s) exitosamente`, 'success');
            }
            if (window.cerrarModalSubirLevantamiento) {
                window.cerrarModalSubirLevantamiento();
            }
            // Recargar la tabla
            if (window.cargarContenido) {
                window.cargarContenido('desvios');
            }
        } else {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion(data.error || 'Error al subir imágenes', 'error');
            }
        }
    })
    .catch(error => {
        console.error('Error:', error);
        if (window.mostrarNotificacion) {
            window.mostrarNotificacion('Error al subir imágenes', 'error');
        }
    })
    .finally(() => {
        if (btnSubir) {
            btnSubir.disabled = false;
            btnSubir.innerHTML = btnText;
        }
    });
}

/**
 * Valida un formulario antes de enviarlo
 * @returns {boolean} true si el formulario es válido
 */
export function validarFormulario() {
    // Aquí puedes agregar validaciones adicionales si es necesario
    return true;
}

/**
 * Maneja el submit de formularios con indicador de carga
 * @param {Event} event - Evento de submit
 * @param {string} tipo - Tipo de formulario ('nuevo' o 'editar')
 * @returns {boolean} true para permitir el submit
 */
export function handleFormSubmit(event, tipo) {
    const form = event.target;
    const submitBtn = form.querySelector('button[type="submit"]');
    
    if (!submitBtn) return true;
    
    // Deshabilitar botón y mostrar loading
    submitBtn.disabled = true;
    const originalContent = submitBtn.innerHTML;
    submitBtn.innerHTML = `
        <svg class="animate-spin h-5 w-5 mx-auto" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
            <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
            <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
        </svg>
    `;
    
    // Mostrar notificación de procesamiento
    if (window.mostrarNotificacion) {
        window.mostrarNotificacion(
            tipo === 'nuevo' ? 'Guardando nuevo reporte...' : 'Actualizando reporte...', 
            'success'
        );
    }
    
    // El formulario se enviará normalmente
    return true;
}
