/**
 * Módulo de Utilidades para Desvíos Ambientales
 * Funciones auxiliares reutilizables
 */

/**
 * Formatea una fecha GMT a formato legible DD/MM/YYYY
 * @param {string|Date} fechaGMT - Fecha en formato GMT
 * @returns {string} Fecha formateada o 'N/A' si no hay fecha
 */
export function formatearFechaLegible(fechaGMT) {
    if (!fechaGMT) return 'N/A';
    
    // Si viene en formato YYYY-MM-DD, convertir directamente
    if (typeof fechaGMT === 'string' && fechaGMT.match(/^\d{4}-\d{2}-\d{2}/)) {
        const partes = fechaGMT.split('T')[0].split('-');
        return `${partes[2]}/${partes[1]}/${partes[0]}`;
    }
    
    const fecha = new Date(fechaGMT);
    const day = String(fecha.getDate()).padStart(2, '0');
    const month = String(fecha.getMonth() + 1).padStart(2, '0');
    const year = fecha.getFullYear();
    return `${day}/${month}/${year}`;
}

/**
 * Formatea una fecha GMT a formato YYYY-MM-DD para inputs de tipo date
 * @param {string|Date} fechaGMT - Fecha en formato GMT
 * @returns {string} Fecha formateada o cadena vacía si no hay fecha
 */
export function formatearFecha(fechaGMT) {
    if (!fechaGMT) return '';
    
    // Si viene en formato YYYY-MM-DD o YYYY-MM-DDTHH:MM:SS, extraer solo la fecha
    if (typeof fechaGMT === 'string' && fechaGMT.match(/^\d{4}-\d{2}-\d{2}/)) {
        return fechaGMT.split('T')[0];
    }
    
    const fecha = new Date(fechaGMT);
    const year = fecha.getFullYear();
    const month = String(fecha.getMonth() + 1).padStart(2, '0');
    const day = String(fecha.getDate()).padStart(2, '0');
    return `${year}-${month}-${day}`;
}

/**
 * Valida que un archivo sea una imagen válida
 * @param {File} file - Archivo a validar
 * @param {number} maxSizeMB - Tamaño máximo en MB (default: 16)
 * @returns {Object} {valido: boolean, error: string}
 */
export function validarArchivo(file, maxSizeMB = 16) {
    if (!file.type.startsWith('image/')) {
        return { 
            valido: false, 
            error: `El archivo "${file.name}" no es una imagen válida` 
        };
    }
    
    const maxSize = maxSizeMB * 1024 * 1024;
    if (file.size > maxSize) {
        return { 
            valido: false, 
            error: `La imagen "${file.name}" no debe superar ${maxSizeMB}MB` 
        };
    }
    
    return { valido: true };
}
