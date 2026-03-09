/**
 * MODALES - Sistema de Reportes de Desvíos Ambientales
 * Gestión de todos los modales del sistema
 */

// ============================================
// MODAL VER DETALLES
// ============================================

/**
 * Abre el modal de ver detalles de un reporte
 * @param {number} id - ID del reporte
 */
function verReporte(id) {
    console.log('Abriendo modal de detalles para reporte ID:', id);
    
    fetch(`/reporte/${id}`)
        .then(response => response.json())
        .then(data => {
            console.log('Datos recibidos:', data);
            
            // Llenar información general
            document.getElementById('detalle-fecha').textContent = formatearFecha(data.FechaInicio);
            document.getElementById('detalle-correlativo').textContent = data.Codigo || 'N/A';
            document.getElementById('detalle-fecha_ejecucion').textContent = formatearFecha(data.FechaEjecucion);
            document.getElementById('detalle-riesgo').textContent = data.Riesgo || 'N/A';
            
            // Ubicación y descripción
            document.getElementById('detalle-ubicacion').textContent = data.Ubicacion || 'N/A';
            document.getElementById('detalle-descripcion').textContent = data.Descripcion || 'N/A';
            document.getElementById('detalle-descripcion_peligro').textContent = data.DescripcionTipo || 'N/A';
            document.getElementById('detalle-accion').textContent = data.Accion || 'N/A';
            
            // Estado y responsables
            document.getElementById('detalle-estado').textContent = data.Estado || 'N/A';
            document.getElementById('detalle-area_reportante').textContent = data.AreaReportante || 'N/A';
            document.getElementById('detalle-area_responsable').textContent = data.AreaResponsable || 'N/A';
            document.getElementById('detalle-personal_responsable').textContent = data.PersonalResponsable || 'N/A';
            document.getElementById('detalle-fecha-meta').textContent = formatearFecha(data.FechaInicio);
            
            // Cargar galería de imágenes
            cargarGaleriaImagenes(id);
            
            // Mostrar el modal
            document.getElementById('modalVer').classList.remove('hidden');
        })
        .catch(error => {
            mostrarNotificacion('Error al cargar los detalles del reporte', 'error');
            console.error('Error completo:', error);
        });
}

/**
 * Cierra el modal de ver detalles
 */
function cerrarModalVer() {
    document.getElementById('modalVer').classList.add('hidden');
}

/**
 * Carga la galería de imágenes de un reporte
 * @param {number} idRegistro - ID del registro
 */
function cargarGaleriaImagenes(idRegistro) {
    fetch(`/reporte/${idRegistro}/imagenes`)
        .then(response => response.json())
        .then(imagenes => {
            mostrarGaleriaImagenes(imagenes);
        })
        .catch(error => {
            console.error('Error al cargar imágenes:', error);
        });
}

/**
 * Muestra la galería de imágenes en el modal
 * @param {Array} imagenes - Array de imágenes
 */
function mostrarGaleriaImagenes(imagenes) {
    const evidencias = imagenes.filter(img => img.TipoImagen === 'EVIDENCIA');
    const levantamientos = imagenes.filter(img => img.TipoImagen === 'LEVANTAMIENTO');
    
    // Contenedor de evidencias
    const evidenciaContainer = document.getElementById('imagen-evidencia-container');
    if (evidencias.length > 0) {
        evidenciaContainer.innerHTML = `
            <label class="text-xs font-medium text-slate-500 dark:text-slate-400 block mb-2">
                📸 Evidencias (${evidencias.length})
            </label>
            <div class="grid grid-cols-2 gap-2">
                ${evidencias.map((img, idx) => `
                    <img src="/static/${img.RutaArchivo}"
                         alt="Evidencia ${idx + 1}"
                         class="rounded-lg w-full h-32 object-cover border border-slate-200 dark:border-slate-700 cursor-pointer hover:opacity-90 transition-opacity"
                         onclick="openLightbox(${idx}, 'evidencias')">
                `).join('')}
            </div>
        `;
        evidenciaContainer.classList.remove('hidden');
    } else {
        evidenciaContainer.classList.add('hidden');
    }
    
    // Contenedor de levantamientos
    const levantamientoContainer = document.getElementById('imagen-levantamiento-container');
    if (levantamientos.length > 0) {
        levantamientoContainer.innerHTML = `
            <label class="text-xs font-medium text-slate-500 dark:text-slate-400 block mb-2">
                🔧 Levantamientos (${levantamientos.length})
            </label>
            <div class="grid grid-cols-2 gap-2">
                ${levantamientos.map((img, idx) => `
                    <img src="/static/${img.RutaArchivo}"
                         alt="Levantamiento ${idx + 1}"
                         class="rounded-lg w-full h-32 object-cover border border-slate-200 dark:border-slate-700 cursor-pointer hover:opacity-90 transition-opacity"
                         onclick="openLightbox(${idx}, 'levantamientos')">
                `).join('')}
            </div>
        `;
        levantamientoContainer.classList.remove('hidden');
    } else {
        levantamientoContainer.classList.add('hidden');
    }
    
    // Mensaje si no hay imágenes
    const sinImagenes = document.getElementById('sin-imagenes');
    if (evidencias.length === 0 && levantamientos.length === 0) {
        sinImagenes.classList.remove('hidden');
    } else {
        sinImagenes.classList.add('hidden');
    }
    
    // Guardar imágenes para lightbox
    window.currentImages = {
        evidencias: evidencias,
        levantamientos: levantamientos
    };
}

// ============================================
// LIGHTBOX
// ============================================

let currentLightboxIndex = 0;
let currentLightboxType = 'evidencias';

/**
 * Abre el lightbox para ver una imagen en grande
 * @param {number} index - Índice de la imagen
 * @param {string} type - Tipo: 'evidencias' o 'levantamientos'
 */
function openLightbox(index, type) {
    currentLightboxIndex = index;
    currentLightboxType = type;
    
    const images = window.currentImages[type];
    if (!images || images.length === 0) return;
    
    const lightbox = document.getElementById('lightbox');
    const lightboxImage = document.getElementById('lightbox-image');
    const lightboxCurrent = document.getElementById('lightbox-current');
    const lightboxTotal = document.getElementById('lightbox-total');
    
    lightboxImage.src = `/static/${images[index].RutaArchivo}`;
    lightboxCurrent.textContent = index + 1;
    lightboxTotal.textContent = images.length;
    
    lightbox.classList.remove('hidden');
}

/**
 * Cierra el lightbox
 */
function closeLightbox() {
    document.getElementById('lightbox').classList.add('hidden');
}

/**
 * Imagen anterior en el lightbox
 */
function prevImage() {
    const images = window.currentImages[currentLightboxType];
    if (!images) return;
    
    currentLightboxIndex = (currentLightboxIndex - 1 + images.length) % images.length;
    openLightbox(currentLightboxIndex, currentLightboxType);
}

/**
 * Imagen siguiente en el lightbox
 */
function nextImage() {
    const images = window.currentImages[currentLightboxType];
    if (!images) return;
    
    currentLightboxIndex = (currentLightboxIndex + 1) % images.length;
    openLightbox(currentLightboxIndex, currentLightboxType);
}

// ============================================
// MODAL CREAR REPORTE
// ============================================

/**
 * Abre el modal para crear un nuevo reporte
 */
function abrirModalCrear() {
    document.getElementById('modalCrear').classList.remove('hidden');
}

/**
 * Cierra el modal de crear
 */
function cerrarModalCrear() {
    document.getElementById('modalCrear').classList.add('hidden');
    document.getElementById('formCrear').reset();
}

// ============================================
// MODAL EDITAR REPORTE
// ============================================

/**
 * Abre el modal para editar un reporte
 * @param {number} id - ID del reporte
 */
function abrirModalEditar(id) {
    fetch(`/reporte/${id}`)
        .then(response => response.json())
        .then(data => {
            // Llenar formulario con datos actuales
            document.getElementById('edit-id').value = data.idRegistro;
            document.getElementById('edit-fecha').value = formatearFechaInput(data.FechaInicio);
            document.getElementById('edit-fecha_ejecucion').value = formatearFechaInput(data.FechaEjecucion);
            document.getElementById('edit-descripcion').value = data.Descripcion || '';
            document.getElementById('edit-accion').value = data.Accion || '';
            document.getElementById('edit-personal').value = data.PersonalResponsable || '';
            
            // Seleccionar opciones en los selects
            if (data.idAreaReportante) document.getElementById('edit-area_reportante').value = data.idAreaReportante;
            if (data.idUbicacion) document.getElementById('edit-ubicacion').value = data.idUbicacion;
            if (data.idRiesgo) document.getElementById('edit-riesgo').value = data.idRiesgo;
            if (data.idDescripcionTipo) document.getElementById('edit-descripcion_tipo').value = data.idDescripcionTipo;
            if (data.idEstado) document.getElementById('edit-estado').value = data.idEstado;
            if (data.idAreaResponsable) document.getElementById('edit-area_responsable').value = data.idAreaResponsable;
            
            // Mostrar modal
            document.getElementById('modalEditar').classList.remove('hidden');
        })
        .catch(error => {
            mostrarNotificacion('Error al cargar datos del reporte', 'error');
            console.error(error);
        });
}

/**
 * Cierra el modal de editar
 */
function cerrarModalEditar() {
    document.getElementById('modalEditar').classList.add('hidden');
}

// ============================================
// MODAL ELIMINAR
// ============================================

let reporteAEliminar = null;

/**
 * Confirma la eliminación de un reporte
 * @param {number} id - ID del reporte
 * @param {string} codigo - Código del reporte
 */
function confirmarEliminar(id, codigo) {
    reporteAEliminar = { id, codigo };
    document.getElementById('eliminar-codigo').textContent = codigo;
    document.getElementById('modalEliminar').classList.remove('hidden');
}

/**
 * Cierra el modal de eliminar
 */
function cerrarModalEliminar() {
    document.getElementById('modalEliminar').classList.add('hidden');
    reporteAEliminar = null;
}

/**
 * Elimina el reporte confirmado
 */
function eliminarReporte() {
    if (!reporteAEliminar) return;
    
    const boton = event.target;
    const restaurar = deshabilitarBoton(boton, 'Eliminando...');
    
    fetch(`/reporte/${reporteAEliminar.id}/eliminar`, {
        method: 'POST'
    })
    .then(response => response.json())
    .then(data => {
        if (data.success) {
            mostrarNotificacion('Reporte eliminado exitosamente', 'success');
            cerrarModalEliminar();
            cargarTablaReportes();
        } else {
            mostrarNotificacion(data.error || 'Error al eliminar', 'error');
        }
    })
    .catch(error => {
        console.error('Error:', error);
        mostrarNotificacion('Error al eliminar el reporte', 'error');
    })
    .finally(() => {
        restaurar();
    });
}

// ============================================
// INICIALIZACIÓN
// ============================================

document.addEventListener('DOMContentLoaded', () => {
    console.log('desvios-modales.js cargado');
    
    // Cerrar lightbox con ESC
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            const lightbox = document.getElementById('lightbox');
            if (lightbox && !lightbox.classList.contains('hidden')) {
                closeLightbox();
            }
        }
    });
});


// Exponer funciones globalmente para uso desde HTML
window.verReporte = verReporte;
window.cerrarModalVer = cerrarModalVer;
window.cargarGaleriaImagenes = cargarGaleriaImagenes;
window.openLightbox = openLightbox;
window.closeLightbox = closeLightbox;
window.prevImage = prevImage;
window.nextImage = nextImage;
window.abrirModalCrear = abrirModalCrear;
window.cerrarModalCrear = cerrarModalCrear;
window.abrirModalEditar = abrirModalEditar;
window.cerrarModalEditar = cerrarModalEditar;
window.confirmarEliminar = confirmarEliminar;
window.cerrarModalEliminar = cerrarModalEliminar;
window.eliminarReporte = eliminarReporte;

// Aliases para compatibilidad con HTML
window.abrirModalNuevo = abrirModalCrear;
window.cerrarModalNuevo = cerrarModalCrear;

console.log('✅ desvios-modales.js cargado - Funciones disponibles:', {
    verReporte: typeof window.verReporte,
    abrirModalNuevo: typeof window.abrirModalNuevo,
    abrirModalEditar: typeof window.abrirModalEditar
});
