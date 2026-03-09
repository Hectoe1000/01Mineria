"""Modelo para gestión de imágenes pendientes de validación"""
from models.database import execute_query


class ImagenPendienteModel:
    """Model for managing pending validation images"""
    
    @staticmethod
    def subir_imagen(id_registro, ruta_archivo, id_usuario_subio):
        """
        Sube imagen de levantamiento y cambia estado a PROCESO
        
        Args:
            id_registro: ID del reporte
            ruta_archivo: Ruta donde se guardó la imagen
            id_usuario_subio: ID del supervisor que sube
            
        Returns:
            dict con datos del reporte actualizado o None si error
        """
        from models.database import get_db_connection
        
        try:
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                
                # Llamar al SP
                cursor.callproc('sp_subir_imagen_levantamiento', 
                               [id_registro, ruta_archivo, id_usuario_subio, 0, ''])
                
                # Obtener el primer resultado (datos del reporte)
                reporte_data = None
                for result in cursor.stored_results():
                    reporte_data = result.fetchone()
                    break
                
                cursor.close()
                
                # Si obtuvimos datos del reporte, el SP funcionó correctamente
                if not reporte_data:
                    raise ValueError('No se pudo obtener datos del reporte después de subir la imagen')
                
                return reporte_data
        
        except Exception as e:
            print(f"Error en subir_imagen: {e}")
            import traceback
            traceback.print_exc()
            raise
    
    @staticmethod
    def aprobar_imagen(id_imagen_pendiente, id_usuario_valido):
        """
        Aprueba imagen de levantamiento y cambia estado a CULMINADO
        
        Args:
            id_imagen_pendiente: ID de la imagen a aprobar
            id_usuario_valido: ID del admin que aprueba
            
        Returns:
            dict con datos del reporte actualizado o None si error
        """
        from models.database import get_db_connection
        
        try:
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                
                # Llamar al SP
                cursor.callproc('sp_aprobar_imagen_levantamiento', 
                               [id_imagen_pendiente, id_usuario_valido, 0, ''])
                
                # Obtener el primer resultado (datos del reporte)
                reporte_data = None
                for result in cursor.stored_results():
                    reporte_data = result.fetchone()
                    break
                
                cursor.close()
                
                # Si obtuvimos datos del reporte, el SP funcionó correctamente
                if not reporte_data:
                    raise ValueError('No se pudo obtener datos del reporte después de aprobar la imagen')
                
                return reporte_data
        
        except Exception as e:
            print(f"Error en aprobar_imagen: {e}")
            import traceback
            traceback.print_exc()
            raise
    
    @staticmethod
    def rechazar_imagen(id_imagen_pendiente, id_usuario_valido, motivo=None):
        """
        Rechaza imagen de levantamiento y cambia estado a PENDIENTE
        
        Args:
            id_imagen_pendiente: ID de la imagen a rechazar
            id_usuario_valido: ID del admin que rechaza
            motivo: Motivo opcional del rechazo
            
        Returns:
            dict con datos del reporte actualizado y ruta del archivo a eliminar
        """
        from models.database import get_db_connection
        
        try:
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                
                # Primero obtener la ruta del archivo antes de rechazar
                cursor.execute(
                    "SELECT RutaArchivo FROM tbl_imagenes_pendientes WHERE idImagenPendiente = %s",
                    (id_imagen_pendiente,)
                )
                imagen_info = cursor.fetchone()
                ruta_archivo = imagen_info['RutaArchivo'] if imagen_info else None
                
                # Llamar al SP
                cursor.callproc('sp_rechazar_imagen_levantamiento', 
                               [id_imagen_pendiente, id_usuario_valido, motivo, 0, '', ''])
                
                # Obtener el primer resultado (datos del reporte)
                reporte_data = None
                for result in cursor.stored_results():
                    reporte_data = result.fetchone()
                    break
                
                cursor.close()
                
                # Si obtuvimos datos del reporte, el SP funcionó correctamente
                if not reporte_data:
                    raise ValueError('No se pudo obtener datos del reporte después de rechazar la imagen')
                
                return {
                    'reporte': reporte_data,
                    'ruta_archivo': ruta_archivo,
                    'mensaje': 'Imagen rechazada exitosamente'
                }
        
        except Exception as e:
            print(f"Error en rechazar_imagen: {e}")
            import traceback
            traceback.print_exc()
            raise
    
    @staticmethod
    def obtener_pendientes_validacion():
        """
        Obtiene lista de imágenes pendientes de validación
        
        Returns:
            list de dicts con datos de imágenes pendientes
        """
        from models.database import get_db_connection
        
        try:
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                cursor.callproc('sp_obtener_imagenes_pendientes_validacion', [1])
                
                result = []
                for res in cursor.stored_results():
                    result = res.fetchall()
                    break
                
                cursor.close()
                return result if result else []
        
        except Exception as e:
            print(f"Error en obtener_pendientes_validacion: {e}")
            return []
    
    @staticmethod
    def obtener_por_registro(id_registro):
        """
        Obtiene imagen pendiente de un reporte específico
        
        Args:
            id_registro: ID del reporte
            
        Returns:
            dict con datos de la imagen pendiente o None
        """
        from models.database import get_db_connection
        
        try:
            print(f"DEBUG obtener_por_registro: Buscando imagen para reporte {id_registro}")
            
            with get_db_connection() as conn:
                cursor = conn.cursor(dictionary=True)
                
                query = """
                    SELECT 
                        ip.idImagenPendiente,
                        ip.RutaArchivo,
                        ip.FechaSubida,
                        ip.Estado,
                        us.Dni as UsuarioSubioDni
                    FROM tbl_imagenes_pendientes ip
                    INNER JOIN tbl_usuario us ON ip.idUsuarioSubio = us.idUsuario
                    WHERE ip.idRegistro = %s
                    AND ip.Estado = 'PENDIENTE'
                    LIMIT 1
                """
                
                cursor.execute(query, (id_registro,))
                result = cursor.fetchone()
                
                print(f"DEBUG obtener_por_registro: Resultado = {result}")
                
                cursor.close()
                return result
        
        except Exception as e:
            print(f"Error en obtener_por_registro: {e}")
            import traceback
            traceback.print_exc()
            return None

