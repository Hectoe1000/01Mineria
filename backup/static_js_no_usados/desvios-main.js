/**
 * FUNCIONES PRINCIPALES - Sistema de Reportes de Desvíos Ambientales
 * Manejo de contenido, tabla y paginación
 */

// ============================================
// VARIABLES GLOBALES
// ============================================

let currentPage = 1;
let totalPages = 1;
let reportesData = [];
let filtroEstadoActual = '';

// ============================================
// CARGA DE CONTENIDO
// ============================================

/**
 * Carga el contenido de una sección
 * @param {string} seccion - Nombre de la sección ('desvios', 'dashboard')
 * @param {string} params - Parámetros adicionales de URL
 */
function cargarContenido(seccion, params = '') {
    const url = `/${seccion}${params}`;
    
    fetch(url)
        .then(response => response.text())
        .then(html => {
            document.getElementById('contenido-principal').innerHTML = html;
            
            // Inicializar funcionalidad según la sección
            if (seccion === 'desvios' || seccion === 'desvios-ambientales') {
                inicializarDesvios();
            }
        })
        .catch(error => {
            console.error('Error al cargar contenido:', error);
            mostrarNotificacion('Error al cargar el contenido', 'error');
        });
}

/**
 * Inicializa la funcionalidad de la sección de desvíos
 */
function inicializarDesvios() {
    // Cargar tabla de reportes
    if (document.getElementById('tabla-reportes-body')) {
        cargarTablaReportes();
    }
    
    // Inicializar filtros
    const filtroEstado = document.getElementById('filtroEstado');
    if (filtroEstado) {
        filtroEstado.addEventListener('change', () => {
            currentPage = 1;
            cargarTablaReportes();
        });
    }
    
    // Inicializar selector de items por página
    const porPagina = document.getElementById('porPagina');
    if (porPagina) {
        porPagina.addEventListener('change', () => {
            currentPage = 1;
            cargarTablaReportes();
        });
    }
}

// ============================================
// TABLA DE REPORTES
// ============================================

/**
 * Carga la tabla de reportes desde el servidor
 */
function cargarTablaReportes() {
    const perPagina = document.getElementById('porPagina')?.value || 10;
    const estado = document.getElementById('filtroEstado')?.value || '';
    
    let params = `?page=${currentPage}&per_page=${perPagina}`;
    if (estado) {
        params += `&estado=${encodeURIComponent(estado)}`;
        filtroEstadoActual = estado;
    }
    
    // Mostrar loading
    const tbody = document.getElementById('tabla-reportes-body');
    if (tbody) {
        tbody.innerHTML = '<tr><td colspan="10" class="text-center py-4">Cargando...</td></tr>';
    }
    
    fetch(`/desvios-ambientales${params}`)
        .then(response => response.text())
        .then(html => {
            // Actualizar contenido completo
            document.getElementById('contenido-principal').innerHTML = html;
            
            // Re-inicializar eventos
            inicializarDesvios();
        })
        .catch(error => {
            console.error('Error al cargar reportes:', error);
            mostrarNotificacion('Error al cargar los reportes', 'error');
        });
}

/**
 * Renderiza la tabla de reportes (si se usa AJAX puro)
 * @param {Array} reportes - Array de reportes
 */
function renderizarTabla(reportes) {
    const tbody = document.getElementById('tabla-reportes-body');
    if (!tbody) return;
    
    if (reportes.length === 0) {
        tbody.innerHTML = '<tr><td colspan="10" class="text-center py-4 text-slate-500">No hay reportes para mostrar</td></tr>';
        return;
    }
    
    tbody.innerHTML = reportes.map(reporte => `
        <tr class="hover:bg-slate-50 dark:hover:bg-slate-800 transition-colors">
            <td class="px-4 py-3 text-sm">${reporte.Codigo || '-'}</td>
            <td class="px-4 py-3 text-sm">${formatearFecha(reporte.FechaInicio)}</td>
            <td class="px-4 py-3 text-sm">${reporte.AreaReportante || '-'}</td>
            <td class="px-4 py-3 text-sm max-w-xs truncate">${reporte.Descripcion || '-'}</td>
            <td class="px-4 py-3 text-sm">
                <span class="badge badge-${reporte.Riesgo?.toLowerCase() || 'medio'}">
                    ${reporte.Riesgo || '-'}
                </span>
            </td>
            <td class="px-4 py-3 text-sm">${reporte.AreaResponsable || '-'}</td>
            <td class="px-4 py-3 text-sm">
                <span class="badge badge-${reporte.Estado?.toLowerCase() || 'pendiente'}">
                    ${reporte.Estado || '-'}
                </span>
            </td>
            <td class="px-4 py-3 text-sm">${formatearFecha(reporte.FechaEjecucion)}</td>
            <td class="px-4 py-3">
                ${reporte.Evidencia ? '<span class="text-green-600">✓</span>' : '<span class="text-slate-400">-</span>'}
            </td>
            <td class="px-4 py-3">
                <div class="flex gap-2">
                    ${generarBotonesAccion(reporte)}
                </div>
            </td>
        </tr>
    `).join('');
}

/**
 * Genera los botones de acción según permisos y estado
 * @param {Object} reporte - Datos del reporte
 * @returns {string} HTML de los botones
 */
function generarBotonesAccion(reporte) {
    const botones = [];
    const rol = window.userRole || 'SUPERVISOR'; // Obtener del contexto global
    
    // Botón Ver (todos)
    botones.push(`
        <button onclick="verReporte(${reporte.idRegistro})" 
                class="btn-accion bg-blue-500 hover:bg-blue-600 text-white"
                title="Ver detalles">
            👁️
        </button>
    `);
    
    // Botón Editar (solo ADMIN)
    if (rol === 'ADMINISTRADOR') {
        botones.push(`
            <button onclick="abrirModalEditar(${reporte.idRegistro})" 
                    class="btn-accion bg-amber-500 hover:bg-amber-600 text-white"
                    title="Editar">
                ✏️
            </button>
        `);
    }
    
    // Botón Eliminar (solo ADMIN)
    if (rol === 'ADMINISTRADOR') {
        botones.push(`
            <button onclick="confirmarEliminar(${reporte.idRegistro}, '${reporte.Codigo}')" 
                    class="btn-accion bg-red-500 hover:bg-red-600 text-white"
                    title="Eliminar">
                🗑️
            </button>
        `);
    }
    
    // Botón Subir Levantamiento (SUPERVISOR en PENDIENTE/PROCESO sin imagen)
    if (rol === 'SUPERVISOR' && 
        (reporte.Estado === 'PENDIENTE' || reporte.Estado === 'PROCESO') && 
        !reporte.TieneImagenPendiente) {
        botones.push(`
            <button onclick="abrirModalSubirLevantamiento(${reporte.idRegistro})" 
                    class="btn-accion bg-purple-500 hover:bg-purple-600 text-white"
                    title="Subir levantamiento">
                📤
            </button>
        `);
    }
    
    // Botón Validar (ADMIN si tiene imagen pendiente)
    if (rol === 'ADMINISTRADOR' && reporte.TieneImagenPendiente) {
        botones.push(`
            <button onclick="abrirModalValidarLevantamiento(${reporte.idRegistro})" 
                    class="btn-accion bg-green-500 hover:bg-green-600 text-white"
                    title="Validar imagen de levantamiento">
                ✓
            </button>
        `);
    }
    
    return botones.join('');
}

// ============================================
// PAGINACIÓN
// ============================================

/**
 * Cambia a una página específica
 * @param {number} pagina - Número de página
 */
function cargarPagina(pagina) {
    if (pagina < 1 || pagina > totalPages) return;
    currentPage = pagina;
    cargarTablaReportes();
}

/**
 * Página anterior
 */
function paginaAnterior() {
    if (currentPage > 1) {
        cargarPagina(currentPage - 1);
    }
}

/**
 * Página siguiente
 */
function paginaSiguiente() {
    if (currentPage < totalPages) {
        cargarPagina(currentPage + 1);
    }
}

// ============================================
// EXPORTAR A EXCEL
// ============================================

/**
 * Exporta los reportes filtrados a Excel
 */
function exportarExcel() {
    const estado = document.getElementById('filtroEstado')?.value || '';
    let url = '/exportar-excel';
    
    if (estado) {
        url += `?estado=${encodeURIComponent(estado)}`;
    }
    
    window.location.href = url;
    mostrarNotificacion('Exportando a Excel...', 'info');
}

// ============================================
// INICIALIZACIÓN
// ============================================

// Inicializar cuando el DOM esté listo
document.addEventListener('DOMContentLoaded', () => {
    console.log('desvios-main.js cargado');
});


// Exponer funciones globalmente para uso desde HTML
window.cargarContenido = cargarContenido;
window.cargarTablaReportes = cargarTablaReportes;
window.cargarPagina = cargarPagina;
window.paginaAnterior = paginaAnterior;
window.paginaSiguiente = paginaSiguiente;
window.exportarExcel = exportarExcel;

console.log('✅ desvios-main.js cargado');
