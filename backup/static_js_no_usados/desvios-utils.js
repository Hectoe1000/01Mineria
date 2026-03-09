/**
 * UTILIDADES - Sistema de Reportes de Desvíos Ambientales
 * Funciones auxiliares y utilidades generales
 */

// ============================================
// FORMATEO DE FECHAS
// ============================================

/**
 * Formatea una fecha en formato español (dd/mm/yyyy)
 * @param {string} fechaStr - Fecha en formato ISO o GMT
 * @returns {string} Fecha formateada o 'N/A'
 */
function formatearFecha(fechaStr) {
    if (!fechaStr) return 'N/A';
    const fecha = new Date(fechaStr);
    return fecha.toLocaleDateString('es-PE', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit'
    });
}

/**
 * Formatea una fecha para input type="date" (yyyy-mm-dd)
 * @param {string} fechaGMT - Fecha en formato GMT
 * @returns {string} Fecha en formato yyyy-mm-dd
 */
function formatearFechaInput(fechaGMT) {
    if (!fechaGMT) return '';
    const fecha = new Date(fechaGMT);
    const year = fecha.getFullYear();
    const month = String(fecha.getMonth() + 1).padStart(2, '0');
    const day = String(fecha.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
}

// ============================================
// SISTEMA DE NOTIFICACIONES
// ============================================

/**
 * Muestra una notificación toast
 * @param {string} mensaje - Mensaje a mostrar
 * @param {string} tipo - Tipo: 'success', 'error', 'warning', 'info'
 */
function mostrarNotificacion(mensaje, tipo = 'success') {
    const container = document.getElementById('toast-container');
    if (!container) return;
    
    const iconos = {
        success: '✓',
        error: '✕',
        warning: '⚠',
        info: 'ℹ'
    };
    
    const colores = {
        success: 'bg-green-500',
        error: 'bg-red-500',
        warning: 'bg-yellow-500',
        info: 'bg-blue-500'
    };
    
    const toast = document.createElement('div');
    toast.className = `${colores[tipo]} text-white px-6 py-4 rounded-lg shadow-lg flex items-center gap-3 animate-slide-in`;
    toast.innerHTML = `
        <span class="text-xl font-bold">${iconos[tipo]}</span>
        <span>${mensaje}</span>
    `;
    
    container.appendChild(toast);
    
    setTimeout(() => {
        toast.classList.add('animate-slide-out');
        setTimeout(() => toast.remove(), 300);
    }, 3000);
}

// ============================================
// VALIDACIÓN DE ARCHIVOS
// ============================================

/**
 * Valida que un archivo sea una imagen válida
 * @param {File} file - Archivo a validar
 * @param {number} maxSizeMB - Tamaño máximo en MB (default: 5)
 * @returns {Object} {valido: boolean, error: string}
 */
function validarImagen(file, maxSizeMB = 5) {
    if (!file) {
        return { valido: false, error: 'No se seleccionó ningún archivo' };
    }
    
    if (!file.type.startsWith('image/')) {
        return { valido: false, error: 'El archivo debe ser una imagen' };
    }
    
    const maxSize = maxSizeMB * 1024 * 1024;
    if (file.size > maxSize) {
        return { valido: false, error: `La imagen no debe superar ${maxSizeMB}MB` };
    }
    
    return { valido: true, error: null };
}

// ============================================
// MANEJO DE ESTADOS DE BOTONES
// ============================================

/**
 * Deshabilita un botón y muestra estado de carga
 * @param {HTMLElement} boton - Elemento del botón
 * @param {string} textoLoading - Texto a mostrar durante la carga
 * @returns {Function} Función para restaurar el botón
 */
function deshabilitarBoton(boton, textoLoading = 'Cargando...') {
    const textoOriginal = boton.innerHTML;
    boton.disabled = true;
    boton.innerHTML = `<i class="fas fa-spinner fa-spin"></i> ${textoLoading}`;
    
    return function restaurar() {
        boton.disabled = false;
        boton.innerHTML = textoOriginal;
    };
}

// ============================================
// MANEJO DE ERRORES HTTP
// ============================================

/**
 * Maneja errores de respuestas HTTP
 * @param {Response} response - Respuesta fetch
 * @returns {Promise} Promesa con la respuesta o error
 */
async function manejarRespuestaHTTP(response) {
    if (!response.ok) {
        const error = await response.json().catch(() => ({ error: 'Error desconocido' }));
        throw new Error(error.error || `Error HTTP ${response.status}`);
    }
    return response.json();
}


// Exponer funciones globalmente para uso desde HTML y otros módulos
window.formatearFecha = formatearFecha;
window.formatearFechaInput = formatearFechaInput;
window.mostrarNotificacion = mostrarNotificacion;
window.validarImagen = validarImagen;
window.deshabilitarBoton = deshabilitarBoton;
window.manejarRespuestaHTTP = manejarRespuestaHTTP;

console.log('✅ desvios-utils.js cargado');
