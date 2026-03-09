"""Modelo para Tbl_ImagenesRegistro - Gestión de múltiples imágenes"""
from models.database import get_db_connection


class ImagenRegistroModel:
    """Model for managing multiple images per registro using Stored Procedures"""
    
    @staticmethod
    def obtener_imagenes(id_registro, tipo_imagen=None):
        """
        Obtener todas las imágenes de un registro
        
        Args:
            id_registro: ID del registro
            tipo_imagen: 'EVIDENCIA', 'LEVANTAMIENTO' o None para todas
            
        Returns:
            Lista de diccionarios con información de las imágenes
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # El SP solo acepta 1 parámetro (id_registro)
            cursor.callproc('sp_obtener_imagenes_registro', [id_registro])
            
            # Obtener el result set
            imagenes = []
            for result in cursor.stored_results():
                imagenes = result.fetchall()
                break
            
            cursor.close()
            
            # Si se especificó tipo_imagen, filtrar en Python
            if tipo_imagen and imagenes:
                imagenes = [img for img in imagenes if img.get('TipoImagen') == tipo_imagen]
            
            return imagenes
    
    @staticmethod
    def agregar_imagen(id_registro, tipo_imagen, ruta_archivo, descripcion=None, orden=0):
        """
        Agregar una nueva imagen a un registro
        
        Args:
            id_registro: ID del registro
            tipo_imagen: 'EVIDENCIA' o 'LEVANTAMIENTO'
            ruta_archivo: Ruta del archivo (ej: 'uploads/imagen.jpg')
            descripcion: Descripción opcional de la imagen
            orden: Orden de la imagen (para ordenar en galería)
            
        Returns:
            ID de la imagen creada
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            cursor.callproc('sp_agregar_imagen_registro', [
                id_registro,
                tipo_imagen,
                ruta_archivo,
                descripcion,
                orden
            ])
            
            # Obtener el ID de la imagen creada
            id_imagen = None
            for result in cursor.stored_results():
                rows = result.fetchall()
                if rows:
                    id_imagen = rows[0]['idImagen']
                    break
            
            conn.commit()
            cursor.close()
            
            return id_imagen
    
    @staticmethod
    def eliminar_imagen(id_imagen):
        """
        Eliminar una imagen específica
        
        Args:
            id_imagen: ID de la imagen a eliminar
            
        Returns:
            Diccionario con información de la imagen eliminada (para borrar archivo físico)
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            cursor.callproc('sp_eliminar_imagen_registro', [id_imagen])
            
            # Obtener información de la imagen antes de eliminar
            imagen_info = None
            result_count = 0
            for result in cursor.stored_results():
                rows = result.fetchall()
                if rows:
                    if result_count == 0:
                        # Primer result set: información de la imagen
                        imagen_info = rows[0]
                    result_count += 1
            
            conn.commit()
            cursor.close()
            
            return imagen_info
    
    @staticmethod
    def reordenar_imagen(id_imagen, nuevo_orden):
        """
        Cambiar el orden de una imagen
        
        Args:
            id_imagen: ID de la imagen
            nuevo_orden: Nuevo valor de orden
            
        Returns:
            Diccionario con información actualizada
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            cursor.callproc('sp_reordenar_imagenes', [id_imagen, nuevo_orden])
            
            # Obtener resultado
            resultado = None
            for result in cursor.stored_results():
                rows = result.fetchall()
                if rows:
                    resultado = rows[0]
                    break
            
            conn.commit()
            cursor.close()
            
            return resultado
    
    @staticmethod
    def agregar_multiples_imagenes(id_registro, tipo_imagen, rutas_archivos):
        """
        Agregar múltiples imágenes de una vez
        
        Args:
            id_registro: ID del registro
            tipo_imagen: 'EVIDENCIA' o 'LEVANTAMIENTO'
            rutas_archivos: Lista de rutas de archivos
            
        Returns:
            Lista de IDs de las imágenes creadas
        """
        ids_creados = []
        
        for idx, ruta in enumerate(rutas_archivos):
            id_imagen = ImagenRegistroModel.agregar_imagen(
                id_registro=id_registro,
                tipo_imagen=tipo_imagen,
                ruta_archivo=ruta,
                descripcion=f'Imagen {idx + 1}',
                orden=idx
            )
            if id_imagen:
                ids_creados.append(id_imagen)
        
        return ids_creados

