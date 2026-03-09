/**
 * Configuración Global - Desvíos Ambientales
 * Constantes y variables globales del sistema
 * 
 * @module config
 * @author Sistema de Desvíos Ambientales
 * @version 1.0.0
 */

/**
 * Configuración del sistema
 */
export const CONFIG = {
    // Validación de archivos
    MAX_FILE_SIZE_MB: 16,
    ALLOWED_IMAGE_TYPES: ['image/jpeg', 'image/jpg', 'image/png', 'image/webp'],
    
    // Notificaciones
    TOAST_DURATION: 5000, // 5 segundos
    
    // Paginación
    DEFAULT_PER_PAGE: 10,
    
    // API Endpoints
    ENDPOINTS: {
        DESVIOS: '/desvios-ambientales',
        REPORTE: '/reporte',
        SUBIR_LEVANTAMIENTO: '/subir-levantamiento',
        APROBAR_LEVANTAMIENTO: '/aprobar-levantamiento',
        RECHAZAR_LEVANTAMIENTO: '/rechazar-levantamiento',
        ULTIMO_RECHAZO: '/ultimo-rechazo',
        IMAGENES: '/imagenes',
        IMAGEN_PENDIENTE: '/imagen-pendiente'
    }
};

/**
 * Variables de estado global
 */
export let reporteIdActual = null;
export let imagenesPendientesActuales = [];

/**
 * Establece el ID del reporte actual
 * @param {number} id - ID del reporte
 */
export function setReporteIdActual(id) {
    reporteIdActual = id;
    window.reporteIdActual = id;
}

/**
 * Obtiene el ID del reporte actual
 * @returns {number|null} ID del reporte actual
 */
export function getReporteIdActual() {
    return reporteIdActual || window.reporteIdActual;
}

/**
 * Establece las imágenes pendientes actuales
 * @param {Array} imagenes - Array de imágenes pendientes
 */
export function setImagenesPendientesActuales(imagenes) {
    imagenesPendientesActuales = imagenes;
    window.imagenesPendientesActuales = imagenes;
}

/**
 * Obtiene las imágenes pendientes actuales
 * @returns {Array} Array de imágenes pendientes
 */
export function getImagenesPendientesActuales() {
    return imagenesPendientesActuales || window.imagenesPendientesActuales || [];
}
