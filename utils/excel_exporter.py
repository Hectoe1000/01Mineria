"""Excel export utilities"""
import os
from io import BytesIO
from datetime import datetime
from openpyxl import Workbook
from openpyxl.styles import Font, PatternFill, Alignment, Border, Side
from openpyxl.drawing.image import Image as XLImage
from openpyxl.utils import get_column_letter
from PIL import Image
from models.imagen_registro import ImagenRegistroModel


def export_reportes_to_excel(reportes):
    """Export reportes to Excel with all images from tbl_imagenesregistro"""
    wb = Workbook()
    ws = wb.active
    ws.title = "Reportes"
    
    # Styles
    header_fill = PatternFill(start_color="2C3E50", end_color="2C3E50", fill_type="solid")
    header_font = Font(bold=True, color="FFFFFF", size=11)
    border = Border(
        left=Side(style='thin', color='CCCCCC'),
        right=Side(style='thin', color='CCCCCC'),
        top=Side(style='thin', color='CCCCCC'),
        bottom=Side(style='thin', color='CCCCCC')
    )
    
    # Determinar el número máximo de imágenes por tipo en todos los reportes
    max_evidencias = 0
    max_levantamientos = 0
    
    for reporte in reportes:
        id_registro = reporte['idRegistro']
        
        # Contar imágenes
        try:
            imagenes_aprobadas = ImagenRegistroModel.obtener_imagenes(id_registro)
            evidencias_count = len([img for img in imagenes_aprobadas if img.get('TipoImagen') == 'EVIDENCIA'])
            levantamientos_count = len([img for img in imagenes_aprobadas if img.get('TipoImagen') == 'LEVANTAMIENTO'])
            
            # Agregar imágenes pendientes
            from models.database import get_db_connection
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                cursor.execute("SELECT COUNT(*) as total FROM tbl_imagenes_pendientes WHERE idRegistro = %s", (id_registro,))
                result = cursor.fetchone()
                levantamientos_count += result['total'] if result else 0
                cursor.close()
            
            max_evidencias = max(max_evidencias, evidencias_count)
            max_levantamientos = max(max_levantamientos, levantamientos_count)
        except:
            pass
    
    # Si no hay imágenes, usar al menos 1 columna
    max_evidencias = max(max_evidencias, 1)
    max_levantamientos = max(max_levantamientos, 1)
    
    # Headers base
    headers = [
        'ID', 'Código', 'Fecha Inicio', 'Área Reportante', 'Fecha Ejecución',
        'Ubicación', 'Descripción', 'Riesgo', 'Descripción Tipo',
        'Acción', 'Personal Responsable', 'Estado', 'Área Responsable'
    ]
    
    # Agregar columnas para evidencias
    for i in range(max_evidencias):
        headers.append(f'Evidencia {i+1}')
    
    # Agregar columnas para levantamientos
    for i in range(max_levantamientos):
        headers.append(f'Levantamiento {i+1}')
    
    # Write headers
    for col, header in enumerate(headers, start=1):
        cell = ws.cell(row=1, column=col, value=header)
        cell.fill = header_fill
        cell.font = header_font
        cell.alignment = Alignment(horizontal='center', vertical='center', wrap_text=True)
        cell.border = border
    
    ws.row_dimensions[1].height = 30
    
    # Write data
    for row_idx, reporte in enumerate(reportes, start=2):
        id_registro = reporte['idRegistro']
        
        # Obtener todas las imágenes del reporte desde tbl_imagenesregistro (aprobadas)
        try:
            imagenes_aprobadas = ImagenRegistroModel.obtener_imagenes(id_registro)
            evidencias = [img for img in imagenes_aprobadas if img.get('TipoImagen') == 'EVIDENCIA']
            levantamientos = [img for img in imagenes_aprobadas if img.get('TipoImagen') == 'LEVANTAMIENTO']
        except:
            evidencias = []
            levantamientos = []
        
        # Obtener imágenes pendientes de levantamiento desde tbl_imagenes_pendientes
        try:
            from models.database import get_db_connection
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                cursor.execute("""
                    SELECT RutaArchivo, Estado
                    FROM tbl_imagenes_pendientes
                    WHERE idRegistro = %s
                    ORDER BY FechaSubida ASC
                """, (id_registro,))
                imagenes_pendientes = cursor.fetchall()
                cursor.close()
                
                # Agregar imágenes pendientes a levantamientos
                for img_pend in imagenes_pendientes:
                    levantamientos.append({'RutaArchivo': img_pend['RutaArchivo']})
        except Exception as e:
            print(f"Error al obtener imágenes pendientes: {e}")
        
        # Si no hay imágenes, usar campos legacy
        if not evidencias and reporte.get('Evidencia'):
            evidencias = [{'RutaArchivo': reporte['Evidencia']}]
        if not levantamientos and reporte.get('EvidenciaLevantamiento'):
            levantamientos = [{'RutaArchivo': reporte['EvidenciaLevantamiento']}]
        
        # Altura de fila para imágenes
        ws.row_dimensions[row_idx].height = 110
        
        # Text data
        col_idx = 1
        ws.cell(row=row_idx, column=col_idx, value=id_registro).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='center', vertical='center')
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['Codigo']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='center', vertical='center')
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=str(reporte['FechaInicio']) if reporte['FechaInicio'] else '').border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='center', vertical='center')
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['AreaReportante']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=str(reporte['FechaEjecucion']) if reporte['FechaEjecucion'] else '').border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='center', vertical='center')
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['Ubicacion']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['Descripcion']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='left', vertical='top', wrap_text=True)
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['Riesgo']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='center', vertical='center')
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['DescripcionTipo']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['Accion']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='left', vertical='top', wrap_text=True)
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['PersonalResponsable']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        col_idx += 1
        
        # Estado con color
        estado_cell = ws.cell(row=row_idx, column=col_idx, value=reporte['Estado'])
        estado_cell.border = border
        estado_cell.alignment = Alignment(horizontal='center', vertical='center')
        estado_cell.font = Font(bold=True, size=10)
        
        # Aplicar color según estado
        estado = reporte['Estado']
        if estado == 'CULMINADO':
            estado_cell.fill = PatternFill(start_color="D4EDDA", end_color="D4EDDA", fill_type="solid")
            estado_cell.font = Font(bold=True, size=10, color="155724")
        elif estado == 'PROCESO':
            estado_cell.fill = PatternFill(start_color="CCE5FF", end_color="CCE5FF", fill_type="solid")
            estado_cell.font = Font(bold=True, size=10, color="004085")
        elif estado == 'PENDIENTE':
            estado_cell.fill = PatternFill(start_color="FFF3CD", end_color="FFF3CD", fill_type="solid")
            estado_cell.font = Font(bold=True, size=10, color="856404")
        col_idx += 1
        
        ws.cell(row=row_idx, column=col_idx, value=reporte['AreaResponsable']).border = border
        ws.cell(row=row_idx, column=col_idx).alignment = Alignment(horizontal='left', vertical='center', wrap_text=True)
        col_idx += 1
        
        # Agregar evidencias (una por columna)
        for i in range(max_evidencias):
            if i < len(evidencias):
                _add_image_to_cell(ws, evidencias[i].get('RutaArchivo'), row_idx, col_idx)
            else:
                ws.cell(row=row_idx, column=col_idx, value='').border = border
            col_idx += 1
        
        # Agregar levantamientos (una por columna)
        for i in range(max_levantamientos):
            if i < len(levantamientos):
                _add_image_to_cell(ws, levantamientos[i].get('RutaArchivo'), row_idx, col_idx)
            else:
                ws.cell(row=row_idx, column=col_idx, value='').border = border
            col_idx += 1
    
    # Adjust column widths
    column_widths = [6, 15, 12, 18, 15, 30, 35, 8, 25, 35, 20, 12, 18]
    # Agregar ancho para columnas de imágenes
    for i in range(max_evidencias + max_levantamientos):
        column_widths.append(15)
    
    for col, width in enumerate(column_widths, start=1):
        ws.column_dimensions[get_column_letter(col)].width = width
    
    # Freeze first row
    ws.freeze_panes = 'A2'
    
    # Save to memory
    output = BytesIO()
    wb.save(output)
    output.seek(0)
    
    return output


def _add_multiple_images_to_cell(ws, imagenes, row, col):
    """Add multiple images to a cell, stacked vertically"""
    if not imagenes or len(imagenes) == 0:
        ws.cell(row=row, column=col, value='Sin imágenes')
        ws.cell(row=row, column=col).alignment = Alignment(horizontal='center', vertical='center')
        return
    
    print(f"Agregando {len(imagenes)} imágenes a fila {row}, columna {col}")
    
    # Agregar cada imagen apilada verticalmente
    imagenes_agregadas = 0
    for idx, imagen in enumerate(imagenes):
        image_path = imagen.get('RutaArchivo', '')
        if not image_path:
            print(f"  Imagen {idx+1}: Sin ruta")
            continue
        
        # Construir la ruta correcta
        if image_path.startswith('static/'):
            img_path = image_path
        elif image_path.startswith('uploads/'):
            img_path = os.path.join('static', image_path)
        else:
            img_path = os.path.join('static', 'uploads', image_path)
        
        print(f"  Imagen {idx+1}: Buscando en {img_path}")
        
        if not os.path.exists(img_path):
            print(f"  Imagen {idx+1}: No encontrada en {img_path}")
            continue
        
        try:
            # Abrir y redimensionar imagen
            img = Image.open(img_path)
            img.thumbnail((100, 100), Image.Resampling.LANCZOS)
            
            # Convertir a PNG en memoria
            img_buffer = BytesIO()
            img.save(img_buffer, format='PNG')
            img_buffer.seek(0)
            
            # Crear imagen de Excel
            xl_img = XLImage(img_buffer)
            xl_img.width = 100
            xl_img.height = 100
            
            # Calcular posición: cada imagen 110 píxeles más abajo
            # En Excel, las filas empiezan en 1, las columnas en 0
            col_letter = get_column_letter(col)
            
            # Anclar la imagen en la celda con offset vertical
            xl_img.anchor = f'{col_letter}{row}'
            
            # Si no es la primera imagen, ajustar posición vertical manualmente
            if idx > 0:
                # Crear un ancla personalizada con offset
                from openpyxl.drawing.spreadsheet_drawing import AnchorMarker
                from openpyxl.utils.units import pixels_to_EMU
                
                # Offset vertical en píxeles convertido a EMU
                vertical_offset = pixels_to_EMU(idx * 110)
                
                # Crear marcador de ancla
                marker = AnchorMarker(
                    col=col-1,  # Columna (0-indexed)
                    colOff=0,   # Offset horizontal
                    row=row-1,  # Fila (0-indexed)
                    rowOff=vertical_offset  # Offset vertical
                )
                
                # Aplicar ancla personalizada
                from openpyxl.drawing.spreadsheet_drawing import OneCellAnchor
                xl_img.anchor = OneCellAnchor(_from=marker, ext=xl_img._ext())
            
            ws.add_image(xl_img)
            imagenes_agregadas += 1
            print(f"  Imagen {idx+1}: ✓ Agregada correctamente")
            
        except Exception as e:
            print(f"  Imagen {idx+1}: Error - {e}")
            import traceback
            traceback.print_exc()
            continue
    
    print(f"Total imágenes agregadas: {imagenes_agregadas}/{len(imagenes)}")
    
    # Agregar texto indicando cantidad de imágenes en la parte superior
    cell = ws.cell(row=row, column=col, value=f'{len(imagenes)} imagen(es)')
    cell.alignment = Alignment(horizontal='center', vertical='top')
    cell.font = Font(size=8, color="666666")


def _add_image_to_cell(ws, image_path, row, col):
    """Add a single image to a specific cell (legacy function)"""
    if not image_path:
        ws.cell(row=row, column=col, value='Sin imagen')
        return
    
    # Construir la ruta correcta
    if not image_path.startswith('uploads/'):
        img_path = os.path.join('static', 'uploads', image_path)
    else:
        img_path = os.path.join('static', image_path)
    
    if not os.path.exists(img_path):
        ws.cell(row=row, column=col, value='No encontrada')
        return
    
    try:
        img = Image.open(img_path)
        img.thumbnail((100, 100))
        
        img_buffer = BytesIO()
        img.save(img_buffer, format='PNG')
        img_buffer.seek(0)
        
        xl_img = XLImage(img_buffer)
        xl_img.width = 100
        xl_img.height = 100
        
        cell_ref = f'{get_column_letter(col)}{row}'
        ws.add_image(xl_img, cell_ref)
    except Exception as e:
        ws.cell(row=row, column=col, value=f'Error: {str(e)}')
