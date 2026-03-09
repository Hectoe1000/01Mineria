"""Reporte model and database operations"""
from models.database import execute_query, get_db_connection


class ReporteModel:
    """Model for managing reportes"""
    
    @staticmethod
    def get_all(estado_filtro=None, page=1, per_page=10):
        """Get all reportes with pagination and optional filter"""
        offset = (page - 1) * per_page
        
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Count total
            if estado_filtro:
                cursor.execute(
                    "SELECT COUNT(*) as total FROM reportes WHERE estado = %s",
                    (estado_filtro,)
                )
            else:
                cursor.execute("SELECT COUNT(*) as total FROM reportes")
            
            total = cursor.fetchone()['total']
            
            # Get paginated results
            if estado_filtro:
                cursor.execute(
                    "SELECT * FROM reportes WHERE estado = %s ORDER BY id DESC LIMIT %s OFFSET %s",
                    (estado_filtro, per_page, offset)
                )
            else:
                cursor.execute(
                    "SELECT * FROM reportes ORDER BY id DESC LIMIT %s OFFSET %s",
                    (per_page, offset)
                )
            
            reportes = cursor.fetchall()
            cursor.close()
            
            return reportes, total
    
    @staticmethod
    def get_by_id(reporte_id):
        """Get a single reporte by ID"""
        return execute_query(
            "SELECT * FROM reportes WHERE id = %s",
            (reporte_id,),
            fetch_one=True
        )
    
    @staticmethod
    def create(datos):
        """Create a new reporte"""
        query = """
            INSERT INTO reportes (
                fecha, area_reportante, correlativo, fecha_ejecucion, 
                ubicacion, descripcion, riesgo, descripcion_peligro, 
                accion, area_responsable, cyya_responsable, 
                personal_responsable, estado, evidencia, levantamiento
            ) VALUES (
                %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s
            )
        """
        return execute_query(query, tuple(datos.values()))
    
    @staticmethod
    def update(reporte_id, datos):
        """Update an existing reporte"""
        query = """
            UPDATE reportes SET
                fecha = %s, area_reportante = %s, correlativo = %s, 
                fecha_ejecucion = %s, ubicacion = %s, descripcion = %s, 
                riesgo = %s, descripcion_peligro = %s, accion = %s, 
                area_responsable = %s, cyya_responsable = %s, 
                personal_responsable = %s, estado = %s, 
                evidencia = %s, levantamiento = %s
            WHERE id = %s
        """
        params = tuple(datos.values()) + (reporte_id,)
        execute_query(query, params)
    
    @staticmethod
    def delete(reporte_id):
        """Delete a reporte"""
        execute_query("DELETE FROM reportes WHERE id = %s", (reporte_id,))
    
    @staticmethod
    def get_estados():
        """Get all unique estados"""
        result = execute_query(
            "SELECT DISTINCT estado FROM reportes WHERE estado IS NOT NULL ORDER BY estado",
            fetch_all=True
        )
        return [row['estado'] for row in result]
    
    @staticmethod
    def get_areas_responsables():
        """Get all unique areas responsables"""
        result = execute_query(
            "SELECT DISTINCT area_responsable FROM reportes WHERE area_responsable IS NOT NULL ORDER BY area_responsable",
            fetch_all=True
        )
        return [row['area_responsable'] for row in result]
