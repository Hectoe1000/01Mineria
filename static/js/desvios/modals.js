/**
 * Módulo de Gestión de Modales para Desvíos Ambientales
 * Maneja la apertura, cierre y estado de todos los modales
 */

// Variable global para el ID del reporte actual
export let reporteIdActual = null;

/**
 * Establece el ID del reporte actual
 * @param {number} id - ID del reporte
 */
export function setReporteIdActual(id) {
    reporteIdActual = id;
}

/**
 * Obtiene el ID del reporte actual
 * @returns {number|null} ID del reporte o null
 */
export function getReporteIdActual() {
    return reporteIdActual;
}

// ============================================
// MODAL NUEVO REPORTE
// ============================================

/**
 * Abre el modal para crear un nuevo reporte
 * Establece la fecha actual por defecto
 */
export function abrirModalNuevo() {
    const modal = document.getElementById('modalNuevo');
    if (!modal) {
        console.error('Modal "modalNuevo" no encontrado');
        return;
    }
    
    modal.classList.remove('hidden');
    
    // Establecer fecha actual
    const hoy = new Date().toISOString().split('T')[0];
    const fechaDisplay = document.getElementById('nuevo-fecha-display');
    const fecha = document.getElementById('nuevo-fecha');
    
    if (fechaDisplay) fechaDisplay.value = hoy;
    if (fecha) fecha.value = hoy;
}

/**
 * Cierra el modal de nuevo reporte
 */
export function cerrarModalNuevo() {
    const modal = document.getElementById('modalNuevo');
    if (modal) {
        modal.classList.add('hidden');
    }
}

// ============================================
// MODAL VER DETALLES
// ============================================

/**
 * Cierra el modal de ver detalles
 */
export function cerrarModalVer() {
    const modal = document.getElementById('modalVer');
    if (modal) {
        modal.classList.add('hidden');
    }
}

// ============================================
// MODAL SUBIR LEVANTAMIENTO (SUPERVISOR)
// ============================================

/**
 * Abre el modal para subir imágenes de levantamiento
 * Verifica si hay rechazos previos y los muestra
 * @param {number} idReporte - ID del reporte
 */
export function abrirModalSubirLevantamiento(idReporte) {
    reporteIdActual = idReporte;
    
    // Verificar si hay un rechazo previo para este reporte
    fetch(`/reporte/${idReporte}/ultimo-rechazo`)
        .then(response => response.json())
        .then(data => {
            if (data.success && data.rechazo) {
                // Mostrar alerta de rechazo
                const alertaRechazo = document.getElementById('alertaRechazo');
                const textoMotivoRechazo = document.getElementById('textoMotivoRechazo');
                const fechaRechazo = document.getElementById('fechaRechazo');
                
                if (textoMotivoRechazo) {
                    textoMotivoRechazo.textContent = `Motivo: ${data.rechazo.MotivoRechazo}`;
                }
                
                if (fechaRechazo) {
                    const fecha = new Date(data.rechazo.FechaRechazo);
                    fechaRechazo.textContent = `Rechazado el ${fecha.toLocaleDateString('es-ES')} a las ${fecha.toLocaleTimeString('es-ES')}`;
                }
                
                if (alertaRechazo) {
                    alertaRechazo.classList.remove('hidden');
                }
                
                // Marcar como visto
                fetch(`/notificacion-rechazo/${data.rechazo.idRechazo}/marcar-visto`, {
                    method: 'POST'
                }).catch(error => console.error('Error al marcar como visto:', error));
            }
        })
        .catch(error => console.error('Error al verificar rechazo:', error));
    
    const modal = document.getElementById('modalSubirLevantamiento');
    if (modal) {
        modal.classList.remove('hidden');
    }
}

/**
 * Cierra el modal de subir levantamiento
 * Limpia el preview de imágenes y resetea el estado
 */
export function cerrarModalSubirLevantamiento() {
    const modal = document.getElementById('modalSubirLevantamiento');
    const alertaRechazo = document.getElementById('alertaRechazo');
    const preview = document.getElementById('previewLevantamiento');
    
    if (modal) modal.classList.add('hidden');
    if (alertaRechazo) alertaRechazo.classList.add('hidden');
    if (preview) preview.innerHTML = '';
    
    reporteIdActual = null;
}

// ============================================
// MODAL VALIDAR LEVANTAMIENTO (ADMINISTRADOR)
// ============================================

/**
 * Cierra el modal de validar levantamiento
 * Limpia el formulario y resetea el estado
 */
export function cerrarModalValidarLevantamiento() {
    const modal = document.getElementById('modalValidarLevantamiento');
    const motivoContainer = document.getElementById('motivoRechazoContainer');
    const confirmarContainer = document.getElementById('confirmarRechazoContainer');
    const motivoInput = document.getElementById('motivoRechazo');
    
    if (modal) modal.classList.add('hidden');
    if (motivoContainer) motivoContainer.classList.add('hidden');
    if (confirmarContainer) confirmarContainer.classList.add('hidden');
    if (motivoInput) motivoInput.value = '';
    
    // Limpiar array de imágenes pendientes (se maneja en validation.js)
    if (window.imagenesPendientesActuales) {
        window.imagenesPendientesActuales = [];
    }
}

/**
 * Muestra el campo de motivo de rechazo en el modal de validación
 */
export function mostrarMotivoRechazo() {
    const motivoContainer = document.getElementById('motivoRechazoContainer');
    const confirmarContainer = document.getElementById('confirmarRechazoContainer');
    const motivoInput = document.getElementById('motivoRechazo');
    
    if (motivoContainer) motivoContainer.classList.remove('hidden');
    if (confirmarContainer) confirmarContainer.classList.remove('hidden');
    if (motivoInput) motivoInput.focus();
}

// ============================================
// MODAL EDITAR REPORTE
// ============================================

/**
 * Cierra el modal de editar reporte
 */
export function cerrarModalEditar() {
    const modal = document.getElementById('modalEditar');
    if (modal) {
        modal.classList.add('hidden');
    }
}


// ============================================
// MODAL VALIDAR LEVANTAMIENTO (ADMINISTRADOR)
// ============================================

/**
 * Abre el modal para validar imágenes de levantamiento (administrador)
 * Carga las imágenes pendientes del reporte
 * @param {number} idReporte - ID del reporte a validar
 */
export function abrirModalValidarLevantamiento(idReporte) {
    console.log('=== ABRIR MODAL VALIDAR ===');
    console.log('ID Reporte:', idReporte);
    
    fetch(`/reporte/${idReporte}/imagen-pendiente`)
        .then(response => response.json())
        .then(data => {
            console.log('Datos recibidos:', data);
            
            if (data.error) {
                if (window.mostrarNotificacion) {
                    window.mostrarNotificacion(data.error, 'error');
                }
                return;
            }
            
            // Guardar imágenes en variable global
            window.imagenesPendientesActuales = data.imagenes || [];
            console.log('Total imágenes:', window.imagenesPendientesActuales.length);
            
            if (window.imagenesPendientesActuales.length === 0) {
                if (window.mostrarNotificacion) {
                    window.mostrarNotificacion('No hay imágenes pendientes', 'error');
                }
                return;
            }
            
            // Llenar información del reporte
            const validarCodigo = document.getElementById('validarCodigo');
            const validarUbicacion = document.getElementById('validarUbicacion');
            const validarDescripcion = document.getElementById('validarDescripcion');
            const validarTotalImagenes = document.getElementById('validarTotalImagenes');
            
            if (validarCodigo) validarCodigo.textContent = data.Codigo || '-';
            if (validarUbicacion) validarUbicacion.textContent = data.Ubicacion || '-';
            if (validarDescripcion) validarDescripcion.textContent = data.Descripcion || '-';
            if (validarTotalImagenes) validarTotalImagenes.textContent = `${window.imagenesPendientesActuales.length} imagen(es)`;
            
            // Mostrar primera imagen (para info de usuario y fecha)
            const primeraImagen = window.imagenesPendientesActuales[0];
            const validarUsuario = document.getElementById('validarUsuario');
            const validarFecha = document.getElementById('validarFecha');
            
            if (validarUsuario) validarUsuario.textContent = primeraImagen.UsuarioSubioDni || '-';
            if (validarFecha && primeraImagen.FechaSubida) {
                const fecha = new Date(primeraImagen.FechaSubida);
                validarFecha.textContent = fecha.toLocaleString('es-PE');
            }
            
            // Mostrar galería de imágenes
            console.log('Llamando a mostrarGaleriaValidacion...');
            if (window.mostrarGaleriaValidacion) {
                window.mostrarGaleriaValidacion();
            }
            
            // Mostrar modal
            const modal = document.getElementById('modalValidarLevantamiento');
            if (modal) {
                modal.classList.remove('hidden');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion('Error al cargar imágenes', 'error');
            }
        });
}
