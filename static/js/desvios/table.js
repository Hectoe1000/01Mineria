/**
 * Módulo de Gestión de Tabla - Desvíos Ambientales
 * Maneja paginación, filtros y acciones CRUD de la tabla
 * 
 * @module table
 * @author Sistema de Desvíos Ambientales
 * @version 1.0.0
 */

/**
 * Carga una página específica de la tabla
 * @param {number} pagina - Número de página a cargar
 */
export function cargarPagina(pagina) {
    const perPaginaSelect = document.getElementById('porPagina');
    const estadoSelect = document.getElementById('filtroEstado');
    
    const perPagina = perPaginaSelect ? perPaginaSelect.value : 10;
    const estado = estadoSelect ? estadoSelect.value : '';
    
    let params = '?page=' + pagina + '&per_page=' + perPagina;
    if (estado) {
        params += '&estado=' + encodeURIComponent(estado);
    }
    
    // Usar cargarContenido para mantener la arquitectura SPA
    if (window.cargarContenido) {
        window.cargarContenido('desvios', params);
    }
}

/**
 * Cambia el número de items por página y recarga la tabla
 */
export function cambiarPorPagina() {
    cargarPagina(1); // Volver a página 1 cuando cambias el número de items por página
}

/**
 * Filtra la tabla por estado y recarga
 */
export function filtrarPorEstado() {
    cargarPagina(1); // Volver a página 1 cuando cambias el filtro
}

/**
 * Abre el modal con los detalles completos de un reporte
 * @param {number} id - ID del reporte a ver
 */
export function verReporte(id) {
    console.log('Abriendo modal de detalles para reporte ID:', id);
    
    fetch('/reporte/' + id)
        .then(response => response.json())
        .then(data => {
            console.log('Datos recibidos:', data);
            
            // Usar función de utilidades para formatear fechas
            const formatearFechaLegible = window.formatearFechaLegible || function(fechaGMT) {
                if (!fechaGMT) return 'N/A';
                const fecha = new Date(fechaGMT);
                const day = String(fecha.getDate()).padStart(2, '0');
                const month = String(fecha.getMonth() + 1).padStart(2, '0');
                const year = fecha.getFullYear();
                return `${day}/${month}/${year}`;
            };
            
            // Llenar todos los campos del modal
            document.getElementById('detalle-fecha').textContent = formatearFechaLegible(data.FechaInicio);
            document.getElementById('detalle-correlativo').textContent = data.Codigo || 'N/A';
            document.getElementById('detalle-fecha_ejecucion').textContent = formatearFechaLegible(data.FechaEjecucion);
            document.getElementById('detalle-riesgo').textContent = data.Riesgo || 'N/A';
            document.getElementById('detalle-ubicacion').textContent = data.Ubicacion || 'N/A';
            document.getElementById('detalle-descripcion').textContent = data.Descripcion || 'N/A';
            document.getElementById('detalle-descripcion_peligro').textContent = data.DescripcionTipo || 'N/A';
            document.getElementById('detalle-accion').textContent = data.Accion || 'N/A';
            document.getElementById('detalle-estado').textContent = data.Estado || 'N/A';
            document.getElementById('detalle-area_reportante').textContent = data.AreaReportante || 'N/A';
            document.getElementById('detalle-area_responsable').textContent = data.AreaResponsable || 'N/A';
            document.getElementById('detalle-personal_responsable').textContent = data.PersonalResponsable || 'N/A';
            document.getElementById('detalle-fecha-meta').textContent = formatearFechaLegible(data.FechaInicio);
            
            // Cargar galería de imágenes
            if (window.cargarGaleriaImagenes) {
                window.cargarGaleriaImagenes(id);
            }
            
            // Mostrar el modal
            document.getElementById('modalVer').classList.remove('hidden');
        })
        .catch(error => {
            if (window.mostrarNotificacion) {
                window.mostrarNotificacion('Error al cargar los detalles del reporte', 'error');
            }
            console.error('Error completo:', error);
        });
}

/**
 * Abre el modal de edición y carga los datos del reporte
 * @param {number} id - ID del reporte a editar
 */
export function editarReporte(id) {
    console.log('=== INICIO EDITAR REPORTE ===');
    console.log('Editando reporte ID:', id);
    
    fetch('/reporte/' + id)
        .then(response => {
            if (!response.ok) {
                throw new Error('Error al obtener el reporte: ' + response.status);
            }
            return response.json();
        })
        .then(data => {
            console.log('Datos del reporte a editar:', data);
            
            // Verificar que el modal existe
            const modal = document.getElementById('modalEditar');
            if (!modal) {
                console.error('Modal de editar no encontrado');
                alert('Error: Modal de edición no encontrado');
                return;
            }
            
            // Usar función de utilidades para formatear fechas
            const formatearFecha = window.formatearFecha || function(fechaGMT) {
                if (!fechaGMT) return '';
                const fecha = new Date(fechaGMT);
                const year = fecha.getFullYear();
                const month = String(fecha.getMonth() + 1).padStart(2, '0');
                const day = String(fecha.getDate()).padStart(2, '0');
                return `${year}-${month}-${day}`;
            };
            
            // Llenar campos del formulario
            document.getElementById('edit-id').value = id;
            document.getElementById('edit-fecha').value = formatearFecha(data.FechaInicio);
            
            // Área Reportante
            const selectAreaReportante = document.getElementById('edit-area_reportante');
            if (selectAreaReportante && data.idAreaReportante) {
                selectAreaReportante.value = data.idAreaReportante;
            }
            
            // Correlativo
            const correlativoInput = document.getElementById('edit-correlativo');
            if (correlativoInput) {
                correlativoInput.value = data.Codigo || '';
            }
            
            document.getElementById('edit-fecha_ejecucion').value = formatearFecha(data.FechaEjecucion);
            
            // Ubicación
            const selectUbicacion = document.getElementById('edit-ubicacion');
            if (selectUbicacion && data.idUbicacion) {
                selectUbicacion.value = data.idUbicacion;
            }
            
            document.getElementById('edit-descripcion').value = data.Descripcion || '';
            
            // Descripción Tipo
            const selectDescripcionTipo = document.getElementById('edit-descripcion_peligro');
            if (selectDescripcionTipo && data.idDescripcionTipo) {
                selectDescripcionTipo.value = data.idDescripcionTipo;
            }
            
            document.getElementById('edit-accion').value = data.Accion || '';
            
            // Área Responsable
            const selectAreaResponsable = document.getElementById('edit-area_responsable');
            if (selectAreaResponsable && data.idAreaResponsable) {
                selectAreaResponsable.value = data.idAreaResponsable;
            }
            
            // Personal Responsable
            document.getElementById('edit-personal_responsable').value = data.PersonalResponsable || '';
            
            // Riesgo
            const selectRiesgo = document.getElementById('edit-riesgo');
            if (selectRiesgo && data.idRiesgo) {
                selectRiesgo.value = data.idRiesgo;
            }
            
            // Estado
            const selectEstado = document.getElementById('edit-estado');
            if (selectEstado && data.idEstado) {
                selectEstado.value = data.idEstado;
            }
            
            // Actualizar header
            const header = document.getElementById('edit-correlativo-header');
            if (header) {
                header.textContent = data.Codigo || '';
            }
            
            // Establecer action del formulario con parámetros actuales
            const formEditar = document.getElementById('formEditar');
            if (formEditar) {
                const currentUrl = new URL(window.location.href);
                const urlParams = new URLSearchParams(currentUrl.search);
                
                let page = urlParams.get('page');
                let per_page = urlParams.get('per_page');
                let estado = urlParams.get('estado');
                
                // Valores por defecto si no hay parámetros
                if (!page) {
                    const paginaActual = document.querySelector('.bg-blue-500.text-white');
                    page = paginaActual ? paginaActual.textContent.trim() : '1';
                }
                if (!per_page) {
                    const selectPorPagina = document.getElementById('porPagina');
                    per_page = selectPorPagina ? selectPorPagina.value : '10';
                }
                if (!estado) {
                    const selectEstadoFiltro = document.getElementById('filtroEstado');
                    estado = selectEstadoFiltro ? selectEstadoFiltro.value : '';
                }
                
                let action = '/reporte/' + id + '/editar?page=' + page + '&per_page=' + per_page;
                if (estado) action += '&estado=' + encodeURIComponent(estado);
                
                console.log('Action del formulario:', action);
                formEditar.action = action;
            }
            
            // Abrir modal
            modal.classList.remove('hidden');
            console.log('=== FIN EDITAR REPORTE ===');
        })
        .catch(error => {
            console.error('Error completo:', error);
            alert('Error al cargar el reporte: ' + error.message);
        });
}

/**
 * Elimina un reporte después de confirmación del usuario
 * @param {number} id - ID del reporte a eliminar
 * @param {string} correlativo - Código correlativo del reporte (para mensaje)
 */
export function eliminarReporte(id, correlativo) {
    const mensaje = correlativo 
        ? `¿Estás seguro de que deseas eliminar el reporte ${correlativo}?`
        : '¿Estás seguro de que deseas eliminar este reporte?';
    
    if (confirm(mensaje)) {
        const form = document.createElement('form');
        form.method = 'POST';
        form.action = '/reporte/' + id + '/eliminar';
        document.body.appendChild(form);
        form.submit();
    }
}
