/**
 * Módulo de Notificaciones para Desvíos Ambientales
 * Sistema de notificaciones toast y alertas
 */

/**
 * Muestra una notificación toast en la esquina superior derecha
 * @param {string} mensaje - Mensaje a mostrar
 * @param {string} tipo - Tipo de notificación: 'success' o 'error'
 */
export function mostrarNotificacion(mensaje, tipo = 'success') {
    const container = document.getElementById('toast-container');
    if (!container) {
        console.warn('Contenedor de notificaciones no encontrado');
        return;
    }
    
    // Crear elemento de notificación
    const toast = document.createElement('div');
    toast.className = `pointer-events-auto transform transition-all duration-300 ease-in-out translate-x-full opacity-0 
                       max-w-md w-full bg-white dark:bg-gray-800 shadow-2xl rounded-xl overflow-hidden border-l-4 
                       ${tipo === 'success' ? 'border-green-500' : 'border-red-500'}`;
    
    const iconColor = tipo === 'success' ? 'text-green-500' : 'text-red-500';
    const bgColor = tipo === 'success' ? 'bg-green-50 dark:bg-green-900/20' : 'bg-red-50 dark:bg-red-900/20';
    
    toast.innerHTML = `
        <div class="p-4 flex items-start gap-3">
            <div class="flex-shrink-0 ${bgColor} rounded-lg p-2">
                <svg class="w-6 h-6 ${iconColor}" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    ${tipo === 'success' 
                        ? '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>'
                        : '<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>'
                    }
                </svg>
            </div>
            <div class="flex-1 pt-0.5">
                <p class="text-sm font-semibold text-gray-900 dark:text-white mb-1">
                    ${tipo === 'success' ? '✓ Éxito' : '✗ Error'}
                </p>
                <p class="text-sm text-gray-600 dark:text-gray-300">${mensaje}</p>
            </div>
            <button onclick="this.closest('.transform').remove()" 
                    class="flex-shrink-0 text-gray-400 hover:text-gray-600 dark:hover:text-gray-200 transition-colors">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"></path>
                </svg>
            </button>
        </div>
        <div class="h-1 ${tipo === 'success' ? 'bg-green-500' : 'bg-red-500'} animate-shrink"></div>
    `;
    
    container.appendChild(toast);
    
    // Animar entrada
    setTimeout(() => {
        toast.classList.remove('translate-x-full', 'opacity-0');
    }, 10);
    
    // Auto-remover después de 5 segundos
    setTimeout(() => {
        toast.classList.add('translate-x-full', 'opacity-0');
        setTimeout(() => toast.remove(), 300);
    }, 5000);
}

/**
 * Cierra la alerta de rechazo en el modal de subir levantamiento
 */
export function cerrarAlertaRechazo() {
    const alerta = document.getElementById('alertaRechazo');
    if (alerta) {
        alerta.classList.add('hidden');
    } else {
        console.warn('Alerta de rechazo no encontrada');
    }
}
