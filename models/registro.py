"""Modelo para Tbl_Registro - OPTIMIZADO CON SP"""
from models.database import execute_query, get_db_connection


class RegistroModel:
    """Model for managing Tbl_Registro using Stored Procedures"""
    
    @staticmethod
    def get_all(estado_filtro=None, page=1, per_page=10):
        """Get all registros with pagination using SP"""
        offset = (page - 1) * per_page
        
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Llamar SP que retorna 2 result sets
            cursor.callproc('sp_obtener_registros', [estado_filtro, per_page, offset])
            
            # Obtener todos los result sets
            total = 0
            registros = []
            
            # Iterar sobre todos los result sets
            for result in cursor.stored_results():
                rows = result.fetchall()
                if rows:
                    # Primer result set: total (tiene columna 'total')
                    if 'total' in rows[0]:
                        total = rows[0]['total']
                    # Segundo result set: registros (tiene columna 'idRegistro')
                    elif 'idRegistro' in rows[0]:
                        registros = rows
            
            cursor.close()
            
            return registros, total
    
    @staticmethod
    def get_by_id(registro_id):
        """Get a single registro by ID using SP"""
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            cursor.callproc('sp_obtener_registro_por_id', [registro_id])
            
            # Obtener el result set
            registro = None
            for result in cursor.stored_results():
                rows = result.fetchall()
                if rows:
                    registro = rows[0]
                    break
            
            cursor.close()
            
            return registro
    
    @staticmethod
    def create(datos):
        """Create a new registro using SP"""
        with get_db_connection() as conn:
            cursor = conn.cursor()
            
            # Preparar parámetros (sin dictionary=True para callproc)
            args = [
                datos.get('FechaInicio'),
                datos.get('idAreaReportante'),
                datos.get('FechaEjecucion'),
                datos.get('idUbicacion'),
                datos.get('Descripcion'),
                datos.get('idRiesgo'),
                datos.get('idDescripcionTipo'),
                datos.get('Accion'),
                datos.get('PersonalResponsable'),
                datos.get('idEstado'),
                datos.get('idAreaResponsable'),
                datos.get('Evidencia'),
                datos.get('EvidenciaLevantamiento'),
                0,  # OUT p_nuevo_id
                ''  # OUT p_codigo
            ]
            
            # Llamar SP
            result = cursor.callproc('sp_crear_registro', args)
            
            # Obtener valores OUT (los últimos 2 parámetros)
            nuevo_id = result[13]  # p_nuevo_id (índice 13)
            codigo = result[14]    # p_codigo (índice 14)
            
            # Consumir todos los result sets
            try:
                for result_set in cursor.stored_results():
                    result_set.fetchall()
            except:
                pass
            
            conn.commit()
            cursor.close()
            
            return nuevo_id
    
    @staticmethod
    def update(registro_id, datos):
        """Update an existing registro using SP"""
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Preparar parámetros
            args = [
                registro_id,
                datos.get('FechaInicio'),
                datos.get('idAreaReportante'),
                datos.get('FechaEjecucion'),
                datos.get('idUbicacion'),
                datos.get('Descripcion'),
                datos.get('idRiesgo'),
                datos.get('idDescripcionTipo'),
                datos.get('Accion'),
                datos.get('PersonalResponsable'),
                datos.get('idEstado'),
                datos.get('idAreaResponsable'),
                datos.get('Evidencia'),
                datos.get('EvidenciaLevantamiento')
            ]
            
            # Llamar SP
            cursor.callproc('sp_actualizar_registro', args)
            
            conn.commit()
            cursor.close()
    
    @staticmethod
    def delete(registro_id):
        """Delete a registro using SP"""
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            cursor.callproc('sp_eliminar_registro', [registro_id])
            
            conn.commit()
            cursor.close()
    
    @staticmethod
    def get_estados():
        """Get all unique estados (for backward compatibility)"""
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            cursor.callproc('sp_obtener_estados')
            
            # Obtener el result set
            estados = []
            for result in cursor.stored_results():
                estados = result.fetchall()
                break
            
            cursor.close()
            
            return [row['Estado'] for row in estados] if estados else []

