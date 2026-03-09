"""Flask application - Refactored version"""
from flask import Flask, render_template, request, redirect, url_for, session, flash, jsonify, send_file
from functools import wraps
from datetime import datetime
import os

from config import SECRET_KEY
from models.usuario import UsuarioModel
from models.registro import RegistroModel
from models.catalogos import CatalogosModel
from models.imagen_registro import ImagenRegistroModel
from utils.file_handler import handle_image_upload, delete_file, handle_multiple_images
from utils.excel_exporter import export_reportes_to_excel
from utils.timezone_helper import get_fecha_actual_peru
from utils.timezone_helper import get_fecha_actual_peru

app = Flask(__name__)
app.secret_key = SECRET_KEY

# Configuration
UPLOAD_FOLDER = 'static/uploads'
app.config['UPLOAD_FOLDER'] = UPLOAD_FOLDER
app.config['MAX_CONTENT_LENGTH'] = 16 * 1024 * 1024  # 16MB max

# Ensure upload folder exists
os.makedirs(UPLOAD_FOLDER, exist_ok=True)


def login_required(f):
    """Decorator to protect routes"""
    @wraps(f)
    def decorated_function(*args, **kwargs):
        if 'user_id' not in session:
            return redirect(url_for('login'))
        return f(*args, **kwargs)
    return decorated_function


def role_required(*roles):
    """
    Decorator to restrict access based on user role
    Usage: @role_required('ADMINISTRADOR', 'SUPERVISOR')
    """
    def decorator(f):
        @wraps(f)
        def decorated_function(*args, **kwargs):
            if 'user_id' not in session:
                return redirect(url_for('login'))
            
            user_role = session.get('rol', 'VISUALIZADOR')
            
            if user_role not in roles:
                flash('No tienes permisos para acceder a esta función', 'error')
                return redirect(url_for('dashboard'))
            
            return f(*args, **kwargs)
        return decorated_function
    return decorator


@app.route('/')
def index():
    """Redirect to login or dashboard"""
    if 'user_id' in session:
        return redirect(url_for('dashboard'))
    return redirect(url_for('login'))


@app.route('/login', methods=['GET', 'POST'])
def login():
    """Login page - usando DNI y contraseña"""
    if request.method == 'POST':
        dni = request.form.get('usuario', '').strip()  # Campo 'usuario' ahora es DNI
        contraseña = request.form.get('contraseña', '').strip()
        
        if not dni or not contraseña:
            flash('Por favor ingresa DNI y contraseña', 'error')
            return render_template('login.html')
        
        # Validar que DNI tenga 8 dígitos
        if not dni.isdigit() or len(dni) != 8:
            flash('El DNI debe tener 8 dígitos', 'error')
            return render_template('login.html')
        
        try:
            user = UsuarioModel.authenticate(dni, contraseña)
            
            if user:
                session['user_id'] = user['idUsuario']
                session['usuario'] = user['Dni']  # Guardamos DNI como usuario
                session['dni'] = user['Dni']
                session['rol'] = user['Rol'] if user['Rol'] else 'VISUALIZADOR'  # Rol por defecto
                session.permanent = True
                flash('Inicio de sesión exitoso', 'success')
                return redirect(url_for('dashboard'))
            else:
                flash('DNI o contraseña incorrectos', 'error')
        
        except Exception as e:
            flash('Error de conexión a la base de datos', 'error')
            print(f"Error en login: {e}")
    
    return render_template('login.html')


@app.route('/logout')
def logout():
    """Logout"""
    session.clear()
    flash('Sesión cerrada correctamente', 'success')
    return redirect(url_for('login'))


@app.route('/dashboard')
@login_required
def dashboard():
    """Main dashboard - Full page"""
    # Verificar si hay un parámetro para cargar una sección específica
    seccion = request.args.get('seccion', 'dashboard')
    
    # SUPERVISOR siempre ve la sección de desvíos
    if session.get('rol') == 'SUPERVISOR':
        seccion = 'desvios'
    
    # Obtener contador de notificaciones pendientes para badge en sidebar
    notificaciones_pendientes = 0
    
    try:
        from models.database import get_db_connection
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT COUNT(*) as total
                FROM tbl_notificaciones
                WHERE idUsuarioDestino = %s AND Visto = 0
            """, (session['user_id'],))
            result = cursor.fetchone()
            notificaciones_pendientes = result['total'] if result else 0
            cursor.close()
    except Exception as e:
        print(f"Error al obtener notificaciones pendientes: {e}")
        notificaciones_pendientes = 0
    
    # Mantener compatibilidad con código anterior
    pendientes_validacion = notificaciones_pendientes if session.get('rol') == 'ADMINISTRADOR' else 0
    rechazos_pendientes = notificaciones_pendientes if session.get('rol') == 'SUPERVISOR' else 0
    
    return render_template('base.html', 
                         usuario=session.get('usuario'), 
                         seccion_inicial=seccion,
                         fecha_actual_peru=get_fecha_actual_peru(),
                         pendientes_validacion=pendientes_validacion,
                         rechazos_pendientes=rechazos_pendientes,
                         rol=session.get('rol'))


@app.route('/dashboard/content')
@login_required
def dashboard_content():
    """Dashboard content - HTML only"""
    pendientes_validacion = 0
    
    # Solo para ADMINISTRADOR
    if session.get('rol') == 'ADMINISTRADOR':
        try:
            from models.imagen_pendiente import ImagenPendienteModel
            pendientes = ImagenPendienteModel.obtener_pendientes_validacion()
            pendientes_validacion = len(pendientes) if pendientes else 0
        except Exception as e:
            print(f"Error al obtener pendientes: {e}")
            pendientes_validacion = 0
    
    return render_template('dashboard_content.html', 
                         usuario=session.get('usuario'),
                         pendientes_validacion=pendientes_validacion)


@app.route('/desvios-ambientales', methods=['GET', 'POST'])
@login_required
def desvios_ambientales():
    """Environmental deviations management"""
    if request.method == 'POST':
        return _create_reporte()
    
    return _list_reportes()


def _create_reporte():
    """Create a new reporte"""
    try:
        # Manejar múltiples imágenes
        rutas_evidencias = handle_multiple_images(request, 'evidencias', 'evidencia')
        rutas_levantamientos = handle_multiple_images(request, 'levantamientos', 'levantamiento')
        
        # Función auxiliar para convertir a int de forma segura
        def safe_int(value, default=None):
            """Convierte a int de forma segura, retorna default si falla"""
            if value is None or value == '':
                return default
            try:
                return int(value)
            except (ValueError, TypeError):
                return default
        
        # Get form data with new field names (IDs from catalogs)
        datos = {
            'FechaInicio': request.form.get('fecha') or get_fecha_actual_peru(),
            'idAreaReportante': safe_int(request.form.get('area_reportante')),
            'FechaEjecucion': request.form.get('fecha_ejecucion'),
            'idUbicacion': safe_int(request.form.get('ubicacion')),
            'Descripcion': request.form.get('descripcion'),
            'idRiesgo': safe_int(request.form.get('riesgo')),
            'idDescripcionTipo': safe_int(request.form.get('descripcion_peligro')),
            'Accion': request.form.get('accion'),
            'PersonalResponsable': request.form.get('personal_responsable'),
            'idEstado': safe_int(request.form.get('estado')),
            'idAreaResponsable': safe_int(request.form.get('area_responsable')),
            # Guardar primera imagen en campos antiguos (compatibilidad)
            'Evidencia': rutas_evidencias[0] if rutas_evidencias else None,
            'EvidenciaLevantamiento': rutas_levantamientos[0] if rutas_levantamientos else None
        }
        
        # Validar que los campos requeridos no sean None
        campos_requeridos = ['idAreaReportante', 'idUbicacion', 'idRiesgo', 'idDescripcionTipo', 'idEstado', 'idAreaResponsable']
        for campo in campos_requeridos:
            if datos[campo] is None:
                raise ValueError(f'El campo {campo} es requerido y no puede estar vacío')
        
        # Crear registro y obtener ID
        nuevo_id = RegistroModel.create(datos)
        
        # Guardar todas las imágenes en la nueva tabla
        if rutas_evidencias:
            ImagenRegistroModel.agregar_multiples_imagenes(nuevo_id, 'EVIDENCIA', rutas_evidencias)
        
        if rutas_levantamientos:
            ImagenRegistroModel.agregar_multiples_imagenes(nuevo_id, 'LEVANTAMIENTO', rutas_levantamientos)
        
        flash('Reporte registrado exitosamente', 'success')
    
    except ValueError as e:
        flash(str(e), 'error')
    except Exception as e:
        flash(f'Error al registrar: {str(e)}', 'error')
    
    return redirect(url_for('dashboard', seccion='desvios'))


def _list_reportes():
    """List reportes with pagination and filters"""
    estado_filtro = request.args.get('estado', '')
    page = request.args.get('page', 1, type=int)
    per_page = request.args.get('per_page', 10, type=int)
    
    # Validate per_page
    if per_page not in [10, 20, 50, 100]:
        per_page = 10
    
    try:
        reportes, total_reportes = RegistroModel.get_all(
            estado_filtro=estado_filtro if estado_filtro else None,
            page=page,
            per_page=per_page
        )
        
        # DEBUG: Ver qué campos tienen los reportes
        if reportes and len(reportes) > 0:
            print(f"\n{'='*60}")
            print(f"DEBUG: Total reportes cargados: {len(reportes)}")
            print(f"DEBUG: Primer reporte tiene estos campos: {reportes[0].keys()}")
            print(f"DEBUG: TieneImagenPendiente del primer reporte = {reportes[0].get('TieneImagenPendiente', 'NO EXISTE')}")
            
            # Buscar específicamente el reporte 001-13
            for reporte in reportes:
                if reporte.get('Codigo') == '001-13':
                    print(f"\n🔍 REPORTE 001-13 ENCONTRADO:")
                    print(f"   - idRegistro: {reporte.get('idRegistro')}")
                    print(f"   - Estado: {reporte.get('Estado')}")
                    print(f"   - TieneImagenPendiente: {reporte.get('TieneImagenPendiente')}")
                    break
            print(f"{'='*60}\n")
        
        total_pages = (total_reportes + per_page - 1) // per_page
        estados = RegistroModel.get_estados()
        
        # Cargar todos los catálogos en una sola llamada (optimizado para baja latencia)
        catalogos = CatalogosModel.cargar_todos()
    
    except Exception as e:
        reportes = []
        estados = []
        # Inicializar catalogos con estructura vacía para evitar errores en template
        catalogos = {
            'areas_reportantes': [],
            'ubicaciones': [],
            'riesgos': [],
            'descripcion_tipos': [],
            'areas_responsables': [],
            'estados': []
        }
        total_reportes = 0
        total_pages = 0
        flash(f'Error al cargar reportes: {str(e)}', 'error')
    
    return render_template('desvios_content.html', 
                         usuario=session.get('usuario'),
                         rol=session.get('rol'),  # NUEVO: Pasar rol al template
                         reportes=reportes,
                         estados=estados,
                         estado_filtro=estado_filtro,
                         page=page,
                         per_page=per_page,
                         total_reportes=total_reportes,
                         total_pages=total_pages,
                         catalogos=catalogos)


@app.route('/reporte/<int:id>')
@login_required
def ver_reporte(id):
    """View reporte details"""
    try:
        reporte = RegistroModel.get_by_id(id)
        if reporte:
            # Convertir fechas a strings en formato YYYY-MM-DD para evitar problemas de zona horaria
            if 'FechaInicio' in reporte and reporte['FechaInicio']:
                if hasattr(reporte['FechaInicio'], 'strftime'):
                    reporte['FechaInicio'] = reporte['FechaInicio'].strftime('%Y-%m-%d')
                elif isinstance(reporte['FechaInicio'], str):
                    # Si ya es string, asegurar que solo tenga la fecha
                    reporte['FechaInicio'] = reporte['FechaInicio'].split('T')[0] if 'T' in reporte['FechaInicio'] else reporte['FechaInicio']
            
            if 'FechaEjecucion' in reporte and reporte['FechaEjecucion']:
                if hasattr(reporte['FechaEjecucion'], 'strftime'):
                    reporte['FechaEjecucion'] = reporte['FechaEjecucion'].strftime('%Y-%m-%d')
                elif isinstance(reporte['FechaEjecucion'], str):
                    # Si ya es string, asegurar que solo tenga la fecha
                    reporte['FechaEjecucion'] = reporte['FechaEjecucion'].split('T')[0] if 'T' in reporte['FechaEjecucion'] else reporte['FechaEjecucion']
            
            return jsonify(reporte)
        return jsonify({'error': 'Reporte no encontrado'}), 404
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/reporte/<int:id>/editar', methods=['POST'])
@login_required
def editar_reporte(id):
    """Edit an existing reporte"""
    try:
        reporte_actual = RegistroModel.get_by_id(id)
        if not reporte_actual:
            flash('Reporte no encontrado', 'error')
            return redirect(url_for('dashboard'))
        
        # Manejar múltiples imágenes nuevas
        rutas_evidencias = handle_multiple_images(request, 'evidencias', 'evidencia')
        rutas_levantamientos = handle_multiple_images(request, 'levantamientos', 'levantamiento')
        
        # Función auxiliar para convertir a int de forma segura
        def safe_int(value, default=None):
            """Convierte a int de forma segura, retorna default si falla"""
            if value is None or value == '':
                return default
            try:
                return int(value)
            except (ValueError, TypeError):
                return default
        
        # Get form data with new field names (IDs from catalogs)
        # Usar el estado actual si no viene en el formulario (campo deshabilitado)
        id_estado = safe_int(request.form.get('estado'), reporte_actual.get('idEstado'))
        
        datos = {
            'FechaInicio': request.form.get('fecha'),
            'idAreaReportante': safe_int(request.form.get('area_reportante')),
            'FechaEjecucion': request.form.get('fecha_ejecucion'),
            'idUbicacion': safe_int(request.form.get('ubicacion')),
            'Descripcion': request.form.get('descripcion'),
            'idRiesgo': safe_int(request.form.get('riesgo')),
            'idDescripcionTipo': safe_int(request.form.get('descripcion_peligro')),
            'Accion': request.form.get('accion'),
            'PersonalResponsable': request.form.get('personal_responsable'),
            'idEstado': id_estado,
            'idAreaResponsable': safe_int(request.form.get('area_responsable')),
            # Mantener imágenes antiguas si no se suben nuevas
            'Evidencia': rutas_evidencias[0] if rutas_evidencias else reporte_actual['Evidencia'],
            'EvidenciaLevantamiento': rutas_levantamientos[0] if rutas_levantamientos else reporte_actual['EvidenciaLevantamiento']
        }
        
        # Validar que los campos requeridos no sean None
        campos_requeridos = ['idAreaReportante', 'idUbicacion', 'idRiesgo', 'idDescripcionTipo', 'idAreaResponsable']
        for campo in campos_requeridos:
            if datos[campo] is None:
                raise ValueError(f'El campo {campo} es requerido y no puede estar vacío')
        
        
        RegistroModel.update(id, datos)
        
        # Agregar nuevas imágenes a la tabla de imágenes
        if rutas_evidencias:
            ImagenRegistroModel.agregar_multiples_imagenes(id, 'EVIDENCIA', rutas_evidencias)
        
        if rutas_levantamientos:
            ImagenRegistroModel.agregar_multiples_imagenes(id, 'LEVANTAMIENTO', rutas_levantamientos)
        
        flash('Reporte actualizado exitosamente', 'success')
    
    except ValueError as e:
        flash(str(e), 'error')
    except Exception as e:
        flash(f'Error al actualizar: {str(e)}', 'error')
    
    # Mantener la página y filtros actuales
    page = request.args.get('page', 1, type=int)
    per_page = request.args.get('per_page', 10, type=int)
    estado = request.args.get('estado', '')
    
    return redirect(url_for('dashboard', seccion='desvios', page=page, per_page=per_page, estado=estado))


@app.route('/reporte/<int:id>/eliminar', methods=['POST'])
@login_required
def eliminar_reporte(id):
    """Delete a reporte"""
    try:
        reporte = RegistroModel.get_by_id(id)
        
        if reporte:
            # Delete images
            delete_file(reporte['evidencia'])
            delete_file(reporte['levantamiento'])
            
            # Delete record
            RegistroModel.delete(id)
            flash('Reporte eliminado exitosamente', 'success')
        else:
            flash('Reporte no encontrado', 'error')
    
    except Exception as e:
        flash(f'Error al eliminar: {str(e)}', 'error')
    
    return redirect(url_for('dashboard', seccion='desvios'))


@app.route('/areas-responsables')
@login_required
def areas_responsables():
    """Get list of unique responsible areas"""
    try:
        from models.catalogos import AreaResponsableModel
        areas = AreaResponsableModel.get_all()
        return jsonify(areas)
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/exportar-excel')
@login_required
def exportar_excel():
    """Export all reportes to Excel with images"""
    try:
        estado_filtro = request.args.get('estado', '')
        
        # Get all reportes (no pagination limit)
        reportes, _ = RegistroModel.get_all(
            estado_filtro=estado_filtro if estado_filtro else None,
            page=1,
            per_page=999999  # Get all
        )
        
        output = export_reportes_to_excel(reportes)
        
        fecha_actual = datetime.now().strftime('%Y%m%d_%H%M%S')
        filename = f'desvios_ambientales_{fecha_actual}.xlsx'
        
        return send_file(
            output,
            mimetype='application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            as_attachment=True,
            download_name=filename
        )
    
    except Exception as e:
        flash(f'Error al exportar: {str(e)}', 'error')
        return redirect(url_for('desvios_ambientales'))


@app.route('/reporte/<int:id>/imagenes', methods=['GET'])
@login_required
def obtener_imagenes_reporte(id):
    """Get all images for a specific reporte from tbl_imagenesregistro"""
    try:
        print(f"\n=== OBTENER IMÁGENES REPORTE ===")
        print(f"ID Reporte: {id}")
        
        # Verificar que el reporte existe
        reporte = RegistroModel.get_by_id(id)
        if not reporte:
            print(f"❌ Reporte {id} no encontrado")
            return jsonify({'error': 'Reporte no encontrado'}), 404
        
        print(f"✓ Reporte encontrado: {reporte.get('Codigo', 'N/A')}")
        
        # Obtener imágenes de la tabla tbl_imagenesregistro
        try:
            imagenes_db = ImagenRegistroModel.obtener_imagenes(id)
            print(f"Consulta a tbl_imagenesregistro: {len(imagenes_db) if imagenes_db else 0} imágenes")
        except Exception as e:
            print(f"⚠️ Error al consultar tbl_imagenesregistro: {e}")
            imagenes_db = None
        
        if imagenes_db and len(imagenes_db) > 0:
            print(f"✓ Encontradas {len(imagenes_db)} imágenes en tbl_imagenesregistro")
            for img in imagenes_db:
                print(f"  - {img.get('TipoImagen')}: {img.get('RutaArchivo')}")
            return jsonify(imagenes_db)
        
        # FALLBACK: Si no hay imágenes en la nueva tabla, buscar en campos antiguos
        print(f"⚠️ No hay imágenes en tbl_imagenesregistro, buscando en campos legacy...")
        imagenes_legacy = []
        
        # Verificar Evidencia (campo antiguo)
        evidencia = reporte.get('Evidencia')
        if evidencia and str(evidencia).strip() and str(evidencia).strip().lower() != 'null':
            imagenes_legacy.append({
                'TipoImagen': 'EVIDENCIA',
                'RutaArchivo': str(evidencia).strip(),
                'Descripcion': 'Evidencia del reporte',
                'Orden': 0
            })
            print(f"  ✓ Agregada imagen de EVIDENCIA (legacy): {evidencia}")
        
        # Verificar EvidenciaLevantamiento (campo antiguo)
        levantamiento = reporte.get('EvidenciaLevantamiento')
        if levantamiento and str(levantamiento).strip() and str(levantamiento).strip().lower() != 'null':
            imagenes_legacy.append({
                'TipoImagen': 'LEVANTAMIENTO',
                'RutaArchivo': str(levantamiento).strip(),
                'Descripcion': 'Evidencia de levantamiento',
                'Orden': 0
            })
            print(f"  ✓ Agregada imagen de LEVANTAMIENTO (legacy): {levantamiento}")
        
        print(f"✓ Retornando {len(imagenes_legacy)} imágenes (legacy)")
        return jsonify(imagenes_legacy)
        
    except Exception as e:
        print(f"❌ Error en obtener_imagenes_reporte: {e}")
        import traceback
        traceback.print_exc()
        return jsonify({'error': str(e)}), 500


@app.route('/reporte/<int:id>/imagenes', methods=['POST'])
@login_required
def agregar_imagenes_reporte(id):
    """Add multiple images to a reporte"""
    try:
        # Verificar que el reporte existe
        reporte = RegistroModel.get_by_id(id)
        if not reporte:
            return jsonify({'error': 'Reporte no encontrado'}), 404
        
        # Obtener tipo de imagen del formulario
        tipo_imagen = request.form.get('tipo_imagen', 'EVIDENCIA')
        
        # Determinar el nombre del campo según el tipo
        field_name = 'evidencias' if tipo_imagen == 'EVIDENCIA' else 'levantamientos'
        
        # Guardar múltiples imágenes
        rutas = handle_multiple_images(request, field_name, tipo_imagen.lower())
        
        if not rutas:
            return jsonify({'error': 'No se subieron imágenes'}), 400
        
        # Agregar imágenes a la base de datos
        ids_creados = ImagenRegistroModel.agregar_multiples_imagenes(
            id_registro=id,
            tipo_imagen=tipo_imagen,
            rutas_archivos=rutas
        )
        
        return jsonify({
            'success': True,
            'mensaje': f'{len(ids_creados)} imágenes agregadas exitosamente',
            'ids': ids_creados,
            'rutas': rutas
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/imagen/<int:id_imagen>', methods=['DELETE'])
@login_required
def eliminar_imagen(id_imagen):
    """Delete a specific image"""
    try:
        # Eliminar de la base de datos y obtener info del archivo
        imagen_info = ImagenRegistroModel.eliminar_imagen(id_imagen)
        
        if imagen_info and 'RutaArchivo' in imagen_info:
            # Eliminar archivo físico
            delete_file(imagen_info['RutaArchivo'])
        
        return jsonify({
            'success': True,
            'mensaje': 'Imagen eliminada exitosamente'
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


# ============================================================
# RUTAS PARA CONTROL DE ACCESO POR ROLES
# Feature: control-acceso-roles
# ============================================================

@app.route('/reporte/<int:id>/subir-levantamiento', methods=['POST'])
@login_required
@role_required('SUPERVISOR')
def subir_levantamiento(id):
    """Supervisor sube múltiples imágenes de levantamiento para validación"""
    try:
        print(f"\n=== SUBIR LEVANTAMIENTO (MÚLTIPLES IMÁGENES) ===")
        print(f"ID Reporte: {id}")
        print(f"Usuario: {session.get('user_id')}")
        
        # Verificar que el reporte existe
        reporte = RegistroModel.get_by_id(id)
        if not reporte:
            print("ERROR: Reporte no encontrado")
            return jsonify({'error': 'Reporte no encontrado'}), 404
        
        print(f"Reporte encontrado - Estado: {reporte.get('Estado')}")
        
        # Verificar que esté en PENDIENTE
        if reporte.get('Estado') != 'PENDIENTE':
            print(f"ERROR: Estado incorrecto - {reporte.get('Estado')}")
            return jsonify({'error': 'Solo se puede subir imágenes en reportes PENDIENTES'}), 400
        
        # Manejar múltiples archivos
        if 'imagenes' not in request.files:
            print("ERROR: No se enviaron imágenes")
            return jsonify({'error': 'No se enviaron imágenes'}), 400
        
        archivos = request.files.getlist('imagenes')
        if not archivos or len(archivos) == 0:
            print("ERROR: Lista de archivos vacía")
            return jsonify({'error': 'No se enviaron imágenes'}), 400
        
        print(f"📦 Archivos recibidos: {len(archivos)}")
        for idx, arch in enumerate(archivos):
            print(f"   Archivo {idx+1}: {arch.filename} ({arch.content_type})")
        
        # Guardar todas las imágenes en tbl_imagenes_pendientes
        from utils.file_handler import save_file_to_temp
        from models.database import get_db_connection
        
        ids_pendientes = []
        rutas_guardadas = []
        
        for idx, archivo in enumerate(archivos):
            if archivo.filename == '':
                print(f"  ⚠️ Archivo {idx+1} tiene nombre vacío, saltando...")
                continue
                
            print(f"\n  📸 [{idx+1}/{len(archivos)}] Procesando: {archivo.filename}")
            
            # Guardar archivo
            try:
                ruta = save_file_to_temp(archivo, 'levantamiento')
                rutas_guardadas.append(ruta)
                print(f"  ✓ Guardada en: {ruta}")
            except Exception as e:
                print(f"  ❌ Error al guardar archivo: {e}")
                continue
            
            # Insertar directamente en tbl_imagenes_pendientes (sin SP)
            try:
                with get_db_connection() as conn:
                    cursor = conn.cursor()
                    cursor.execute(
                        """INSERT INTO tbl_imagenes_pendientes 
                           (idRegistro, RutaArchivo, idUsuarioSubio, Estado, FechaSubida) 
                           VALUES (%s, %s, %s, 'PENDIENTE', NOW())""",
                        (id, ruta, session['user_id'])
                    )
                    id_imagen = cursor.lastrowid
                    conn.commit()  # Commit explícito
                    cursor.close()
                    
                ids_pendientes.append(id_imagen)
                print(f"  ✓ Registrada en tbl_imagenes_pendientes con ID: {id_imagen}")
            except Exception as e:
                print(f"  ❌ Error al registrar imagen en BD: {e}")
                import traceback
                traceback.print_exc()
                continue
        
        if len(ids_pendientes) == 0:
            print("❌ No se pudo registrar ninguna imagen")
            return jsonify({'error': 'No se pudo registrar ninguna imagen'}), 400
        
        print(f"\n✅ Total imágenes procesadas exitosamente: {len(ids_pendientes)}/{len(archivos)}")
        print(f"   IDs generados: {ids_pendientes}")
        
        # Cambiar estado del reporte a PROCESO (solo una vez al final)
        try:
            with get_db_connection() as conn:
                cursor = conn.cursor()
                cursor.execute(
                    """UPDATE tbl_registro 
                       SET idEstado = (SELECT idEstado FROM tbl_estado WHERE Estado = 'PROCESO' LIMIT 1) 
                       WHERE idRegistro = %s""",
                    (id,)
                )
                conn.commit()  # Commit explícito
                cursor.close()
            print(f"✓ Estado del reporte cambiado a PROCESO")
        except Exception as e:
            print(f"❌ Error al cambiar estado: {e}")
            import traceback
            traceback.print_exc()
        
        # Crear notificaciones para TODOS los administradores
        try:
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                
                # Obtener código del reporte
                cursor.execute("SELECT Codigo FROM tbl_registro WHERE idRegistro = %s", (id,))
                reporte = cursor.fetchone()
                codigo = reporte['Codigo'] if reporte else f"#{id}"
                
                # Obtener todos los administradores
                cursor.execute("""
                    SELECT u.idUsuario 
                    FROM tbl_usuario u
                    INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
                    INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
                    WHERE r.NombreRol = 'ADMINISTRADOR'
                """)
                administradores = cursor.fetchall()
                
                # Crear notificación para cada administrador
                for admin in administradores:
                    cursor.execute("""
                        INSERT INTO tbl_notificaciones 
                        (idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
                        VALUES (%s, 'IMAGEN_SUBIDA', %s, %s, NOW(), 0)
                    """, (
                        admin['idUsuario'],
                        id,
                        f"Nueva imagen de levantamiento subida para el reporte {codigo}"
                    ))
                
                conn.commit()
                cursor.close()
                print(f"✓ Notificaciones creadas para {len(administradores)} administrador(es)")
        except Exception as e:
            print(f"⚠️ Error al crear notificaciones: {e}")
            # No fallar si las notificaciones fallan
        
        print(f"\n{'='*60}")
        print(f"RESUMEN SUBIDA:")
        print(f"  - Imágenes recibidas: {len(archivos)}")
        print(f"  - Imágenes guardadas: {len(ids_pendientes)}")
        print(f"  - IDs en tbl_imagenes_pendientes: {ids_pendientes}")
        print(f"  - Estado del reporte: PROCESO")
        print(f"  - Notificaciones enviadas a administradores")
        print(f"{'='*60}\n")
        
        return jsonify({
            'success': True,
            'mensaje': f'{len(ids_pendientes)} imagen(es) subida(s) exitosamente. Pendiente de validación por Administrador',
            'imagenes_subidas': len(ids_pendientes),
            'ids_pendientes': ids_pendientes
        })
    
    except Exception as e:
        print(f"ERROR COMPLETO: {e}")
        import traceback
        traceback.print_exc()
        return jsonify({'error': str(e)}), 500


@app.route('/reporte/<int:id>/aprobar-levantamiento', methods=['POST'])
@login_required
@role_required('ADMINISTRADOR')
def aprobar_levantamiento(id):
    """Admin aprueba TODAS las imágenes de levantamiento"""
    try:
        data = request.get_json()
        ids_imagenes = data.get('ids_imagenes', [])
        
        if not ids_imagenes or len(ids_imagenes) == 0:
            return jsonify({'error': 'No se enviaron IDs de imágenes'}), 400
        
        print(f"\n=== APROBAR MÚLTIPLES IMÁGENES ===")
        print(f"Reporte ID: {id}")
        print(f"Total imágenes a aprobar: {len(ids_imagenes)}")
        
        from models.database import get_db_connection
        from models.imagen_registro import ImagenRegistroModel
        
        imagenes_aprobadas = 0
        
        # Procesar cada imagen
        for id_imagen in ids_imagenes:
            try:
                # Obtener info de la imagen
                with get_db_connection() as conn:
                    cursor = conn.cursor(dictionary=True)
                    cursor.execute(
                        "SELECT RutaArchivo FROM tbl_imagenes_pendientes WHERE idImagenPendiente = %s",
                        (id_imagen,)
                    )
                    imagen_info = cursor.fetchone()
                    cursor.close()
                
                if not imagen_info:
                    print(f"  ⚠️ Imagen {id_imagen} no encontrada")
                    continue
                
                ruta_temp = imagen_info['RutaArchivo']
                ruta_definitiva = ruta_temp.replace('/temp/', '/') if '/temp/' in ruta_temp else ruta_temp
                
                # Mover archivo
                if '/temp/' in ruta_temp:
                    import shutil
                    import os
                    
                    ruta_temp_completa = os.path.join('static', ruta_temp)
                    ruta_definitiva_completa = os.path.join('static', ruta_definitiva)
                    
                    os.makedirs(os.path.dirname(ruta_definitiva_completa), exist_ok=True)
                    
                    if os.path.exists(ruta_temp_completa):
                        shutil.move(ruta_temp_completa, ruta_definitiva_completa)
                        print(f"  ✅ Archivo movido: {ruta_temp} → {ruta_definitiva}")
                
                # Insertar en Tbl_ImagenesRegistro
                ImagenRegistroModel.agregar_imagen(
                    id_registro=id,
                    tipo_imagen='LEVANTAMIENTO',
                    ruta_archivo=ruta_definitiva,
                    descripcion=f'Imagen de levantamiento {imagenes_aprobadas + 1}',
                    orden=imagenes_aprobadas + 1
                )
                
                # Marcar como aprobada
                with get_db_connection() as conn:
                    cursor = conn.cursor()
                    cursor.execute(
                        "UPDATE tbl_imagenes_pendientes SET Estado = 'APROBADA', FechaValidacion = NOW(), idUsuarioValido = %s WHERE idImagenPendiente = %s",
                        (session['user_id'], id_imagen)
                    )
                    cursor.close()
                
                imagenes_aprobadas += 1
                print(f"  ✅ Imagen {id_imagen} aprobada")
                
            except Exception as e:
                print(f"  ❌ Error procesando imagen {id_imagen}: {e}")
                continue
        
        if imagenes_aprobadas == 0:
            return jsonify({'error': 'No se pudo aprobar ninguna imagen'}), 500
        
        # Cambiar estado del reporte a CULMINADO
        from models.database import get_db_connection
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(
                "UPDATE tbl_registro SET idEstado = (SELECT idEstado FROM tbl_estado WHERE Estado = 'CULMINADO' LIMIT 1) WHERE idRegistro = %s",
                (id,)
            )
            cursor.close()
        
        print(f"✅ Total aprobadas: {imagenes_aprobadas}/{len(ids_imagenes)}")
        
        return jsonify({
            'success': True,
            'mensaje': f'{imagenes_aprobadas} imagen(es) aprobada(s) exitosamente'
        })
    
    except Exception as e:
        print(f"ERROR: {e}")
        import traceback
        traceback.print_exc()
        return jsonify({'error': str(e)}), 500


@app.route('/reporte/<int:id>/rechazar-levantamiento', methods=['POST'])
@login_required
@role_required('ADMINISTRADOR')
def rechazar_levantamiento(id):
    """Admin rechaza TODAS las imágenes de levantamiento"""
    try:
        data = request.get_json()
        ids_imagenes = data.get('ids_imagenes', [])
        motivo = data.get('motivo', 'Sin motivo especificado')
        
        if not ids_imagenes or len(ids_imagenes) == 0:
            return jsonify({'error': 'No se enviaron IDs de imágenes'}), 400
        
        if not motivo or motivo.strip() == '':
            return jsonify({'error': 'Debe especificar un motivo de rechazo'}), 400
        
        print(f"\n=== RECHAZAR MÚLTIPLES IMÁGENES ===")
        print(f"Reporte ID: {id}")
        print(f"Total imágenes a rechazar: {len(ids_imagenes)}")
        print(f"Motivo: {motivo}")
        print(f"Usuario que rechaza: {session['user_id']}")
        
        from models.database import get_db_connection
        import os
        
        imagenes_rechazadas = 0
        
        # Procesar cada imagen
        for id_imagen in ids_imagenes:
            try:
                # Obtener ruta del archivo
                with get_db_connection() as conn:
                    cursor = conn.cursor(dictionary=True)
                    cursor.execute(
                        "SELECT RutaArchivo FROM tbl_imagenes_pendientes WHERE idImagenPendiente = %s",
                        (id_imagen,)
                    )
                    imagen_info = cursor.fetchone()
                    cursor.close()
                
                if not imagen_info:
                    print(f"  ⚠️ Imagen {id_imagen} no encontrada")
                    continue
                
                # Eliminar archivo físico
                ruta_archivo = imagen_info['RutaArchivo']
                if ruta_archivo:
                    ruta_completa = os.path.join('static', ruta_archivo)
                    if os.path.exists(ruta_completa):
                        os.remove(ruta_completa)
                        print(f"  ✅ Archivo eliminado: {ruta_completa}")
                
                # Eliminar de BD
                with get_db_connection() as conn:
                    cursor = conn.cursor()
                    cursor.execute(
                        "DELETE FROM tbl_imagenes_pendientes WHERE idImagenPendiente = %s",
                        (id_imagen,)
                    )
                    cursor.close()
                
                imagenes_rechazadas += 1
                print(f"  ✅ Imagen {id_imagen} rechazada")
                
            except Exception as e:
                print(f"  ❌ Error procesando imagen {id_imagen}: {e}")
                continue
        
        if imagenes_rechazadas == 0:
            return jsonify({'error': 'No se pudo rechazar ninguna imagen'}), 500
        
        # Guardar el motivo del rechazo en el historial
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(
                """INSERT INTO tbl_historial_rechazos 
                   (idRegistro, MotivoRechazo, idUsuarioRechazo, FechaRechazo, Visto) 
                   VALUES (%s, %s, %s, NOW(), 0)""",
                (id, motivo, session['user_id'])
            )
            cursor.close()
        print(f"  ✅ Motivo de rechazo guardado en historial")
        
        # Crear notificación para TODOS los supervisores
        try:
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                
                # Obtener código del reporte
                cursor.execute("SELECT Codigo FROM tbl_registro WHERE idRegistro = %s", (id,))
                reporte = cursor.fetchone()
                codigo = reporte['Codigo'] if reporte else f"#{id}"
                
                # Obtener todos los supervisores
                cursor.execute("""
                    SELECT u.idUsuario 
                    FROM tbl_usuario u
                    INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
                    INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
                    WHERE r.NombreRol = 'SUPERVISOR'
                """)
                supervisores = cursor.fetchall()
                
                # Crear notificación para cada supervisor
                for supervisor in supervisores:
                    cursor.execute("""
                        INSERT INTO tbl_notificaciones 
                        (idUsuarioDestino, Tipo, idRegistro, Mensaje, FechaCreacion, Visto)
                        VALUES (%s, 'IMAGEN_RECHAZADA', %s, %s, NOW(), 0)
                    """, (
                        supervisor['idUsuario'],
                        id,
                        f"Imagen rechazada para el reporte {codigo}: {motivo}"
                    ))
                
                conn.commit()
                cursor.close()
                print(f"✓ Notificaciones creadas para {len(supervisores)} supervisor(es)")
        except Exception as e:
            print(f"⚠️ Error al crear notificaciones: {e}")
            # No fallar si las notificaciones fallan
        
        # Cambiar estado del reporte a PENDIENTE
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(
                "UPDATE tbl_registro SET idEstado = (SELECT idEstado FROM tbl_estado WHERE Estado = 'PENDIENTE' LIMIT 1) WHERE idRegistro = %s",
                (id,)
            )
            cursor.close()
        
        print(f"✅ Total rechazadas: {imagenes_rechazadas}/{len(ids_imagenes)}")
        print(f"✅ Reporte vuelve a PENDIENTE para que supervisor suba nuevas imágenes")
        print(f"✅ Notificaciones enviadas a supervisores")
        
        return jsonify({
            'success': True,
            'mensaje': f'{imagenes_rechazadas} imagen(es) rechazada(s). El supervisor será notificado.'
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/reportes/pendientes-validacion')
@login_required
@role_required('ADMINISTRADOR')
def pendientes_validacion():
    """Admin obtiene lista de imágenes pendientes"""
    try:
        from models.imagen_pendiente import ImagenPendienteModel
        pendientes = ImagenPendienteModel.obtener_pendientes_validacion()
        
        return jsonify({
            'success': True,
            'total': len(pendientes),
            'pendientes': pendientes
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/mis-notificaciones-rechazo')
@login_required
@role_required('SUPERVISOR')
def mis_notificaciones_rechazo():
    """Supervisor obtiene sus notificaciones de rechazo no vistas"""
    try:
        from models.database import get_db_connection
        
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT 
                    hr.idRechazo,
                    hr.idRegistro,
                    hr.MotivoRechazo,
                    hr.FechaRechazo,
                    hr.Visto,
                    r.Codigo,
                    u.Dni as AdminDni
                FROM tbl_historial_rechazos hr
                INNER JOIN tbl_registro r ON hr.idRegistro = r.idRegistro
                INNER JOIN tbl_usuario u ON hr.idUsuarioRechazo = u.idUsuario
                WHERE hr.Visto = 0
                ORDER BY hr.FechaRechazo DESC
            """)
            notificaciones = cursor.fetchall()
            cursor.close()
        
        return jsonify({
            'success': True,
            'total': len(notificaciones),
            'notificaciones': notificaciones
        })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/reporte/<int:id>/ultimo-rechazo')
@login_required
def obtener_ultimo_rechazo(id):
    """Obtiene el último rechazo de un reporte específico"""
    try:
        from models.database import get_db_connection
        
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            cursor.execute("""
                SELECT 
                    hr.idRechazo,
                    hr.idRegistro,
                    hr.MotivoRechazo,
                    hr.FechaRechazo,
                    hr.Visto,
                    u.Dni as AdminDni
                FROM tbl_historial_rechazos hr
                INNER JOIN tbl_usuario u ON hr.idUsuarioRechazo = u.idUsuario
                WHERE hr.idRegistro = %s
                ORDER BY hr.FechaRechazo DESC
                LIMIT 1
            """, (id,))
            rechazo = cursor.fetchone()
            cursor.close()
        
        if rechazo:
            return jsonify({
                'success': True,
                'rechazo': rechazo
            })
        else:
            return jsonify({
                'success': True,
                'rechazo': None
            })
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/notificacion-rechazo/<int:id>/marcar-visto', methods=['POST'])
@login_required
@role_required('SUPERVISOR')
def marcar_notificacion_vista(id):
    """Marcar una notificación de rechazo como vista"""
    try:
        from models.database import get_db_connection
        
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(
                "UPDATE tbl_historial_rechazos SET Visto = 1 WHERE idRechazo = %s",
                (id,)
            )
            cursor.close()
        
        return jsonify({'success': True})
    
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/reporte/<int:id>/imagen-pendiente')
@login_required
def obtener_imagen_pendiente(id):
    """Obtiene TODAS las imágenes pendientes de un reporte"""
    try:
        from models.database import get_db_connection
        
        print(f"\n=== OBTENER IMÁGENES PENDIENTES ===")
        print(f"ID Reporte: {id}")
        
        # Obtener TODAS las imágenes pendientes del reporte
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            query = """
                SELECT 
                    ip.idImagenPendiente,
                    ip.idRegistro,
                    ip.RutaArchivo,
                    ip.FechaSubida,
                    ip.Estado,
                    us.Dni as UsuarioSubioDni
                FROM tbl_imagenes_pendientes ip
                INNER JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
                WHERE ip.idRegistro = %s
                AND ip.Estado = 'PENDIENTE'
                ORDER BY ip.FechaSubida ASC
            """
            
            cursor.execute(query, (id,))
            imagenes = cursor.fetchall()
            cursor.close()
        
        print(f"Imágenes encontradas: {len(imagenes) if imagenes else 0}")
        
        if not imagenes or len(imagenes) == 0:
            print("No se encontraron imágenes pendientes")
            return jsonify({'error': 'No hay imágenes pendientes'}), 404
        
        # Obtener datos completos del reporte
        reporte = RegistroModel.get_by_id(id)
        
        # Preparar respuesta
        response = {
            'idRegistro': id,
            'Codigo': reporte.get('Codigo') if reporte else '-',
            'Ubicacion': reporte.get('Ubicacion') if reporte else '-',
            'Descripcion': reporte.get('Descripcion') if reporte else '-',
            'imagenes': imagenes,
            'total': len(imagenes)
        }
        
        print(f"Retornando {len(imagenes)} imágenes")
        return jsonify(response)
    
    except Exception as e:
        print(f"Error completo: {e}")
        import traceback
        traceback.print_exc()
        return jsonify({'error': str(e)}), 500


# ============================================
# API DE NOTIFICACIONES EN TIEMPO REAL
# ============================================

@app.route('/api/notificaciones/test')
@login_required
def test_notificaciones():
    """Endpoint de prueba para verificar el sistema de notificaciones"""
    from models.database import get_db_connection
    
    info = {
        'usuario': session.get('usuario'),
        'rol': session.get('rol'),
        'user_id': session.get('user_id'),
        'rechazos_en_bd': 0,
        'imagenes_pendientes_en_bd': 0,
        'registros_del_usuario': 0
    }
    
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Contar rechazos
            cursor.execute("SELECT COUNT(*) as total FROM tbl_historial_rechazos WHERE Visto = 0")
            info['rechazos_en_bd'] = cursor.fetchone()['total']
            
            # Contar imágenes pendientes
            cursor.execute("SELECT COUNT(*) as total FROM tbl_imagenes_pendientes WHERE Estado = 'PENDIENTE'")
            info['imagenes_pendientes_en_bd'] = cursor.fetchone()['total']
            
            # Nota: tbl_registro no tiene columna idUsuarioRegistro
            info['nota'] = 'tbl_registro no tiene relación directa con usuarios'
            
            cursor.close()
    except Exception as e:
        info['error'] = str(e)
    
    return jsonify(info)


@app.route('/api/notificaciones')
@login_required
def obtener_notificaciones():
    """Obtiene las notificaciones pendientes según el rol del usuario"""
    try:
        from models.database import get_db_connection
        notificaciones = []
        total = 0
        
        print(f"\n=== API NOTIFICACIONES ===")
        print(f"Usuario: {session.get('usuario')}")
        print(f"Rol: {session.get('rol')}")
        print(f"User ID: {session.get('user_id')}")
        
        # Obtener notificaciones de la tabla tbl_notificaciones
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            query = """
                SELECT 
                    n.idNotificacion,
                    n.Tipo as tipo,
                    n.idRegistro,
                    n.Mensaje as mensaje,
                    n.FechaCreacion as fecha,
                    r.Codigo as codigo
                FROM tbl_notificaciones n
                INNER JOIN tbl_registro r ON n.idRegistro = r.idRegistro
                WHERE n.idUsuarioDestino = %s AND n.Visto = 0
                ORDER BY n.FechaCreacion DESC
                LIMIT 10
            """
            print(f"Query: {query}")
            print(f"Parámetros: user_id={session['user_id']}")
            
            cursor.execute(query, (session['user_id'],))
            notificaciones = cursor.fetchall()
            total = len(notificaciones)
            
            print(f"Notificaciones encontradas: {total}")
            if notificaciones:
                print(f"Primera notificación: {notificaciones[0]}")
            
            cursor.close()
        
        print(f"✅ Retornando {total} notificaciones")
        return jsonify({
            'success': True,
            'notificaciones': notificaciones,
            'total': total
        })
    
    except Exception as e:
        print(f"Error al obtener notificaciones: {e}")
        return jsonify({'error': str(e)}), 500


@app.route('/api/notificaciones/marcar-todas-vistas', methods=['POST'])
@login_required
def marcar_todas_notificaciones_vistas():
    """Marca todas las notificaciones como vistas según el usuario"""
    try:
        from models.database import get_db_connection
        
        # Marcar todas las notificaciones del usuario como vistas
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("""
                UPDATE tbl_notificaciones
                SET Visto = 1, FechaVisto = NOW()
                WHERE idUsuarioDestino = %s AND Visto = 0
            """, (session['user_id'],))
            cursor.close()
        
        return jsonify({'success': True})
    
    except Exception as e:
        print(f"Error al marcar notificaciones: {e}")
        return jsonify({'error': str(e)}), 500


if __name__ == '__main__':
    import os
    port = int(os.environ.get('PORT', 5000))
    debug = os.environ.get('FLASK_DEBUG', 'False') == 'True'
    app.run(debug=debug, host='0.0.0.0', port=port)
