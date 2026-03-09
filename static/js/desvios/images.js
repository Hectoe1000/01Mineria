/**
 * Módulo de Gestión de Imágenes - Desvíos Ambientales
 * Maneja preview, galerías y visualización de imágenes
 * 
 * @module images
 * @author Sistema de Desvíos Ambientales
 * @version 1.0.0
 */

/**
 * Muestra preview de múltiples imágenes antes de subir
 * @param {HTMLInputElement} input - Input file con las imágenes seleccionadas
 * @param {string} containerId - ID del contenedor donde mostrar el preview
 */
export function previewImages(input, containerId) {
    const container = document.getElementById(containerId);
    if (!container) {
        console.error(`Contenedor ${containerId} no encontrado`);
        return;
    }
    
    container.innerHTML = '';
    
    if (!input.files || input.files.length === 0) {
        return;
    }
    
    Array.from(input.files).forEach((file, index) => {
        const reader = new FileReader();
        reader.onload = (e) => {
            const div = document.createElement('div');
            div.className = 'image-preview-item';
            div.innerHTML = `
                <img src="${e.target.result}" alt="Preview ${index + 1}">
                <button type="button" onclick="removePreviewImage(this, '${input.name}', ${index})" title="Eliminar">
                    ✕
                </button>
                <span class="image-number">${index + 1}</span>
            `;
            container.appendChild(div);
        };
        reader.readAsDataURL(file);
    });
}

/**
 * Remueve una imagen del preview antes de subir
 * @param {HTMLButtonElement} button - Botón que disparó la acción
 * @param {string} inputName - Nombre del input file
 * @param {number} index - Índice de la imagen a eliminar
 */
export function removePreviewImage(button, inputName, index) {
    const input = document.querySelector(`input[name="${inputName}"]`);
    if (!input) return;
    
    // Crear nuevo FileList sin el archivo eliminado
    const dt = new DataTransfer();
    const files = Array.from(input.files);
    
    files.forEach((file, i) => {
        if (i !== index) {
            dt.items.add(file);
        }
    });
    
    input.files = dt.files;
    
    // Actualizar preview
    const containerId = button.closest('.image-preview-grid').id;
    previewImages(input, containerId);
}

/**
 * Carga la galería de imágenes de un reporte desde el servidor
 * @param {number} idRegistro - ID del reporte
 */
export function cargarGaleriaImagenes(idRegistro) {
    fetch(`/reporte/${idRegistro}/imagenes`)
        .then(response => {
            if (!response.ok) {
                throw new Error(`Error ${response.status}: ${response.statusText}`);
            }
            return response.json();
        })
        .then(data => {
            // Verificar que data sea un array
            if (!Array.isArray(data)) {
                console.error('La respuesta no es un array:', data);
                if (data.error) {
                    throw new Error(data.error);
                }
                // Si no es array, convertir a array vacío
                data = [];
            }
            mostrarGaleriaImagenes(data);
        })
        .catch(error => {
            console.error('Error al cargar imágenes:', error);
            // Mostrar mensaje al usuario
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion('Error al cargar imágenes: ' + error.message, 'error');
            }
            // Mostrar galería vacía
            mostrarGaleriaImagenes([]);
        });
}

/**
 * Muestra galería de imágenes en el modal Ver (evidencias y levantamientos)
 * @param {Array} imagenes - Array de objetos con información de imágenes
 */
export function mostrarGaleriaImagenes(imagenes) {
    // Asegurar que imagenes sea un array
    if (!Array.isArray(imagenes)) {
        console.warn('mostrarGaleriaImagenes: imagenes no es un array, usando array vacío');
        imagenes = [];
    }
    
    const evidencias = imagenes.filter(img => img.TipoImagen === 'EVIDENCIA');
    const levantamientos = imagenes.filter(img => img.TipoImagen === 'LEVANTAMIENTO');
    
    // Guardar rutas en variables globales para el lightbox
    window.rutasEvidencias = evidencias.map(img => `/static/${img.RutaArchivo}`);
    window.rutasLevantamientos = levantamientos.map(img => `/static/${img.RutaArchivo}`);
    
    // Actualizar contenedor de evidencias
    const evidenciaContainer = document.getElementById('imagen-evidencia-container');
    if (evidenciaContainer) {
        if (evidencias.length > 0) {
            evidenciaContainer.innerHTML = `
                <label class="text-xs font-medium text-slate-500 dark:text-slate-400 block mb-2">
                    📸 Evidencias (${evidencias.length})
                </label>
                <div class="grid grid-cols-2 gap-2">
                    ${evidencias.map((img, idx) => `
                        <div class="relative group cursor-pointer" onclick="abrirImagenGrande('/static/${img.RutaArchivo}', window.rutasEvidencias, ${idx})">
                            <img src="/static/${img.RutaArchivo}" 
                                 alt="Evidencia ${idx + 1}"
                                 class="rounded-lg w-full h-32 object-cover border border-slate-200 dark:border-slate-700 hover:border-blue-500 hover:scale-105 transition-all">
                            <div class="absolute inset-0 bg-black/0 group-hover:bg-black/20 transition-all rounded-lg flex items-center justify-center pointer-events-none">
                                <svg class="w-8 h-8 text-white opacity-0 group-hover:opacity-100 transition-all" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0zM10 7v3m0 0v3m0-3h3m-3 0H7"/>
                                </svg>
                            </div>
                        </div>
                    `).join('')}
                </div>
            `;
            evidenciaContainer.classList.remove('hidden');
        } else {
            evidenciaContainer.classList.add('hidden');
        }
    }
    
    // Actualizar contenedor de levantamientos
    const levantamientoContainer = document.getElementById('imagen-levantamiento-container');
    if (levantamientoContainer) {
        if (levantamientos.length > 0) {
            levantamientoContainer.innerHTML = `
                <label class="text-xs font-medium text-slate-500 dark:text-slate-400 block mb-2">
                    🔧 Levantamientos (${levantamientos.length})
                </label>
                <div class="grid grid-cols-2 gap-2">
                    ${levantamientos.map((img, idx) => `
                        <div class="relative group cursor-pointer" onclick="abrirImagenGrande('/static/${img.RutaArchivo}', window.rutasLevantamientos, ${idx})">
                            <img src="/static/${img.RutaArchivo}" 
                                 alt="Levantamiento ${idx + 1}"
                                 class="rounded-lg w-full h-32 object-cover border border-slate-200 dark:border-slate-700 hover:border-green-500 hover:scale-105 transition-all">
                            <div class="absolute inset-0 bg-black/0 group-hover:bg-black/20 transition-all rounded-lg flex items-center justify-center pointer-events-none">
                                <svg class="w-8 h-8 text-white opacity-0 group-hover:opacity-100 transition-all" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0zM10 7v3m0 0v3m0-3h3m-3 0H7"/>
                                </svg>
                            </div>
                        </div>
                    `).join('')}
                </div>
            `;
            levantamientoContainer.classList.remove('hidden');
        } else {
            levantamientoContainer.classList.add('hidden');
        }
    }
}

/**
 * Muestra galería de imágenes pendientes en modal de validación (administrador)
 * Usa la variable global imagenesPendientesActuales
 */
export function mostrarGaleriaValidacion() {
    console.log('=== MOSTRAR GALERÍA VALIDACIÓN ===');
    const container = document.getElementById('galeriaImagenesValidar');
    console.log('Container encontrado:', container);
    
    if (!container) {
        console.error('ERROR: No se encontró el contenedor galeriaImagenesValidar');
        return;
    }
    
    container.innerHTML = '';
    
    // Acceder a la variable global
    const imagenes = window.imagenesPendientesActuales || [];
    
    if (!imagenes || imagenes.length === 0) {
        console.warn('No hay imágenes para mostrar');
        container.innerHTML = '<p class="text-gray-500">No hay imágenes para mostrar</p>';
        return;
    }
    
    console.log('Procesando', imagenes.length, 'imágenes...');
    
    // Crear array de rutas para el lightbox y guardarlo globalmente
    window.rutasValidacion = imagenes.map(imagen => {
        // La ruta viene como "uploads/temp/archivo.jpg" o "uploads/archivo.jpg"
        // Necesitamos agregar /static/ al inicio
        let ruta = imagen.RutaArchivo;
        
        // Si no empieza con static/, agregarlo
        if (!ruta.startsWith('static/')) {
            ruta = 'static/' + ruta;
        }
        
        // Si no empieza con /, agregarlo
        if (!ruta.startsWith('/')) {
            ruta = '/' + ruta;
        }
        
        return ruta;
    });
    
    imagenes.forEach((imagen, index) => {
        console.log(`Imagen ${index + 1}:`, imagen);
        const rutaImagen = window.rutasValidacion[index];
        console.log(`  Ruta procesada: ${rutaImagen}`);
        
        const div = document.createElement('div');
        div.className = 'relative group';
        div.innerHTML = `
            <img src="${rutaImagen}" 
                 alt="Imagen ${index + 1}" 
                 class="w-full h-48 object-cover rounded-lg border-2 border-gray-200 dark:border-gray-600 cursor-pointer hover:border-green-500 hover:scale-105 transition-all"
                 onclick="abrirImagenGrande('${rutaImagen}', window.rutasValidacion, ${index})">
            <div class="absolute top-2 right-2 bg-green-600 text-white px-2 py-1 rounded-full text-xs font-semibold">
                ${index + 1}
            </div>
            <div class="absolute inset-0 bg-black/0 group-hover:bg-black/20 transition-all rounded-lg flex items-center justify-center pointer-events-none">
                <svg class="w-12 h-12 text-white opacity-0 group-hover:opacity-100 transition-all" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0zM10 7v3m0 0v3m0-3h3m-3 0H7"/>
                </svg>
            </div>
        `;
        container.appendChild(div);
        console.log(`  ✓ Imagen ${index + 1} agregada al DOM`);
    });
    
    console.log('✓ Galería completada');
}

/**
 * Abre una imagen en tamaño grande con lightbox
 * @param {string} ruta - Ruta de la imagen a abrir
 * @param {Array} todasLasImagenes - Array opcional con todas las imágenes para navegación
 * @param {number} indiceActual - Índice de la imagen actual en el array
 */
export function abrirImagenGrande(ruta, todasLasImagenes = null, indiceActual = 0) {
    const modal = document.getElementById('lightboxModal');
    const img = document.getElementById('lightboxImage');
    const counter = document.getElementById('lightboxCounter');
    const info = document.getElementById('lightboxInfo');
    const thumbnails = document.getElementById('lightboxThumbnails');
    const prevBtn = document.getElementById('lightboxPrev');
    const nextBtn = document.getElementById('lightboxNext');
    
    if (!modal || !img) {
        console.error('Lightbox modal no encontrado');
        return;
    }
    
    // Guardar datos en el modal para navegación
    window.lightboxData = {
        imagenes: todasLasImagenes || [ruta],
        indiceActual: indiceActual
    };
    
    // Mostrar imagen
    img.src = ruta;
    
    // Actualizar contador
    if (todasLasImagenes && todasLasImagenes.length > 1) {
        counter.textContent = `${indiceActual + 1} / ${todasLasImagenes.length}`;
        prevBtn.classList.remove('hidden');
        nextBtn.classList.remove('hidden');
        
        // Mostrar miniaturas
        thumbnails.innerHTML = todasLasImagenes.map((imgRuta, idx) => `
            <img src="${imgRuta}" 
                 alt="Miniatura ${idx + 1}"
                 class="w-16 h-16 object-cover rounded cursor-pointer border-2 ${idx === indiceActual ? 'border-green-500' : 'border-transparent'} hover:border-white transition-all"
                 onclick="navegarLightboxA(${idx})">
        `).join('');
        thumbnails.classList.remove('hidden');
    } else {
        counter.textContent = '';
        prevBtn.classList.add('hidden');
        nextBtn.classList.add('hidden');
        thumbnails.classList.add('hidden');
    }
    
    // Mostrar info adicional
    const nombreArchivo = ruta.split('/').pop();
    info.textContent = nombreArchivo;
    
    // Mostrar modal
    modal.classList.remove('hidden');
    
    // Agregar listener para teclas
    document.addEventListener('keydown', manejarTeclasLightbox);
}

/**
 * Cierra el lightbox
 */
export function cerrarLightbox() {
    const modal = document.getElementById('lightboxModal');
    if (modal) {
        modal.classList.add('hidden');
        window.lightboxData = null;
        document.removeEventListener('keydown', manejarTeclasLightbox);
    }
}

/**
 * Navega entre imágenes en el lightbox
 * @param {number} direccion - 1 para siguiente, -1 para anterior
 */
export function navegarLightbox(direccion) {
    if (!window.lightboxData || !window.lightboxData.imagenes) return;
    
    const { imagenes, indiceActual } = window.lightboxData;
    let nuevoIndice = indiceActual + direccion;
    
    // Circular: si llega al final, vuelve al inicio
    if (nuevoIndice < 0) {
        nuevoIndice = imagenes.length - 1;
    } else if (nuevoIndice >= imagenes.length) {
        nuevoIndice = 0;
    }
    
    abrirImagenGrande(imagenes[nuevoIndice], imagenes, nuevoIndice);
}

/**
 * Navega a una imagen específica
 * @param {number} indice - Índice de la imagen
 */
export function navegarLightboxA(indice) {
    if (!window.lightboxData || !window.lightboxData.imagenes) return;
    
    const { imagenes } = window.lightboxData;
    abrirImagenGrande(imagenes[indice], imagenes, indice);
}

/**
 * Maneja las teclas del teclado en el lightbox
 * @param {KeyboardEvent} e - Evento de teclado
 */
function manejarTeclasLightbox(e) {
    if (e.key === 'Escape') {
        cerrarLightbox();
    } else if (e.key === 'ArrowLeft') {
        navegarLightbox(-1);
    } else if (e.key === 'ArrowRight') {
        navegarLightbox(1);
    }
}
