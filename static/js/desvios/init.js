/**
 * Inicialización del Sistema - Desvíos Ambientales
 * Configura event listeners y inicializa el sistema
 * 
 * @module init
 * @author Sistema de Desvíos Ambientales
 * @version 1.0.0
 */

/**
 * Inicializa el sistema de desvíos ambientales
 * - Procesa mensajes flash
 * - Verifica botones de acción
 * - Configura event listeners
 */
export function inicializarDesvios() {
    console.log('🚀 Inicializando sistema de desvíos ambientales...');
    
    // Procesar mensajes flash del servidor
    procesarMensajesFlash();
    
    // Verificar botones de acción
    verificarBotonesAccion();
    
    // Configurar event listeners
    configurarEventListeners();
    
    // Agregar estilos de animación
    agregarEstilosAnimacion();
    
    console.log('✅ Sistema inicializado correctamente');
}

/**
 * Procesa mensajes flash del servidor y los convierte en notificaciones toast
 */
function procesarMensajesFlash() {
    const flashMessages = document.querySelectorAll('[class*="animate-slideDown"]');
    
    flashMessages.forEach(msg => {
        const isError = msg.classList.contains('bg-red-50') || msg.classList.contains('text-red-700');
        const texto = msg.textContent.trim();
        
        if (texto && window.mostrarNotificacion) {
            window.mostrarNotificacion(texto, isError ? 'error' : 'success');
        }
    });
}

/**
 * Verifica y registra los botones de acción encontrados en la página
 */
function verificarBotonesAccion() {
    const botones = document.querySelectorAll('.btn-accion');
    console.log(`📊 Botones de acción encontrados: ${botones.length}`);
    
    botones.forEach((btn, index) => {
        const action = btn.getAttribute('data-action');
        const id = btn.getAttribute('data-id');
        const correlativo = btn.getAttribute('data-correlativo');
        
        console.log(`  Botón ${index + 1}:`, { action, id, correlativo });
    });
}

/**
 * Configura todos los event listeners del sistema
 */
function configurarEventListeners() {
    // Event delegation para botones de acción
    configurarEventDelegation();
    
    // Preview de imagen de levantamiento
    configurarPreviewImagen();
}

/**
 * Configura event delegation para los botones de acción
 * Usa un solo listener en el documento para manejar todos los clicks
 */
function configurarEventDelegation() {
    // Verificar si ya existe el listener
    if (window.desviosClickListenerAdded) {
        console.log('⚠️ Event listener ya configurado, omitiendo...');
        return;
    }
    
    window.desviosClickListenerAdded = true;
    
    document.addEventListener('click', function(e) {
        // Buscar el botón más cercano (incluso si se hizo click en SVG interno)
        const boton = e.target.closest('.btn-accion');
        
        if (!boton) return;
        
        // Prevenir comportamiento por defecto
        e.preventDefault();
        e.stopPropagation();
        
        const accion = boton.getAttribute('data-action');
        const id = boton.getAttribute('data-id');
        
        if (!accion || !id) {
            console.warn('⚠️ Botón sin data-action o data-id:', boton);
            return;
        }
        
        console.log(`🎯 Ejecutando acción: ${accion} con ID: ${id}`);
        
        // Ejecutar la acción correspondiente
        switch(accion) {
            case 'ver':
                if (window.verReporte) window.verReporte(id);
                break;
            case 'editar':
                if (window.editarReporte) window.editarReporte(id);
                break;
            case 'eliminar':
                const correlativo = boton.getAttribute('data-correlativo');
                if (window.eliminarReporte) window.eliminarReporte(id, correlativo);
                break;
            case 'validar':
                if (window.abrirModalValidarLevantamiento) window.abrirModalValidarLevantamiento(id);
                break;
            case 'subir-levantamiento':
                if (window.abrirModalSubirLevantamiento) window.abrirModalSubirLevantamiento(id);
                break;
            default:
                console.error('❌ Acción desconocida:', accion);
        }
    });
    
    console.log('✅ Event delegation configurado');
}

/**
 * Configura el preview de imagen de levantamiento
 */
function configurarPreviewImagen() {
    // Esperar a que el DOM esté listo
    const configurar = () => {
        const fileInput = document.getElementById('imagenLevantamiento');
        
        if (fileInput && !fileInput.dataset.listenerAdded) {
            fileInput.dataset.listenerAdded = 'true';
            
            fileInput.addEventListener('change', function(e) {
                const file = e.target.files[0];
                
                if (file && file.type.startsWith('image/')) {
                    const reader = new FileReader();
                    
                    reader.onload = function(e) {
                        const preview = document.getElementById('previewLevantamiento');
                        if (preview) {
                            preview.innerHTML = `<img src="${e.target.result}" class="max-w-full h-auto rounded-lg border-2 border-gray-200" />`;
                        }
                    };
                    
                    reader.readAsDataURL(file);
                }
            });
            
            console.log('✅ Preview de imagen configurado');
        }
    };
    
    // Intentar configurar inmediatamente
    configurar();
    
    // También intentar después de un pequeño delay (por si el elemento no existe aún)
    setTimeout(configurar, 100);
}

/**
 * Agrega estilos CSS para las animaciones del sistema
 */
function agregarEstilosAnimacion() {
    // Verificar si ya existen los estilos
    if (document.getElementById('toast-animation-styles')) {
        return;
    }
    
    const style = document.createElement('style');
    style.id = 'toast-animation-styles';
    style.textContent = `
        @keyframes shrink {
            from { width: 100%; }
            to { width: 0%; }
        }
        .animate-shrink {
            animation: shrink 5s linear forwards;
        }
    `;
    
    document.head.appendChild(style);
    console.log('✅ Estilos de animación agregados');
}

/**
 * Ejecuta la inicialización cuando el DOM esté listo
 */
export function autoInicializar() {
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', inicializarDesvios);
    } else {
        // DOM ya está cargado (carga vía AJAX)
        inicializarDesvios();
    }
}
