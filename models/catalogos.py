"""Modelos para tablas de catálogos - OPTIMIZADO CON SP"""
from models.database import execute_query, get_db_connection


class CatalogosModel:
    """Modelo unificado para cargar todos los catálogos en una sola llamada"""
    
    @staticmethod
    def cargar_todos():
        """
        Carga TODOS los catálogos en una sola llamada a BD
        Optimizado para conexiones lentas
        """
        with get_db_connection() as conn:
            cursor = conn.cursor(dictionary=True)
            
            # Llamar SP que retorna múltiples result sets
            cursor.callproc('sp_cargar_catalogos_formulario')
            
            # Obtener todos los result sets en orden
            catalogos = {
                'areas_reportantes': [],
                'ubicaciones': [],
                'riesgos': [],
                'descripcion_tipos': [],
                'estados': [],
                'areas_responsables': []
            }
            
            # Iterar sobre todos los result sets
            result_names = [
                'areas_reportantes',
                'ubicaciones', 
                'riesgos',
                'descripcion_tipos',
                'estados',
                'areas_responsables'
            ]
            
            idx = 0
            for result in cursor.stored_results():
                if idx < len(result_names):
                    catalogos[result_names[idx]] = result.fetchall()
                    idx += 1
            
            cursor.close()
            
            return catalogos


# Mantener modelos individuales para casos específicos
class AreaReportanteModel:
    """Model for Tbl_AreaReportante"""
    
    @staticmethod
    def get_all():
        """Get all areas reportantes"""
        return execute_query(
            "SELECT idAreaReportante, AreaReportante FROM Tbl_AreaReportante ORDER BY AreaReportante",
            fetch_all=True
        )
    
    @staticmethod
    def get_by_id(id_area):
        """Get area reportante by ID"""
        return execute_query(
            "SELECT * FROM Tbl_AreaReportante WHERE idAreaReportante = %s",
            (id_area,),
            fetch_one=True
        )


class UbicacionModel:
    """Model for Tbl_Ubicacion"""
    
    @staticmethod
    def get_all():
        """Get all ubicaciones"""
        return execute_query(
            "SELECT idUbicacion, Zona, Sector, Detalle FROM Tbl_Ubicacion ORDER BY Zona, Sector",
            fetch_all=True
        )
    
    @staticmethod
    def get_by_id(id_ubicacion):
        """Get ubicacion by ID"""
        return execute_query(
            "SELECT * FROM Tbl_Ubicacion WHERE idUbicacion = %s",
            (id_ubicacion,),
            fetch_one=True
        )
    
    @staticmethod
    def get_ubicacion_completa(ubicacion):
        """Format ubicacion as string"""
        if not ubicacion:
            return 'N/A'
        partes = []
        if ubicacion.get('Zona'):
            partes.append(f"Zona {ubicacion['Zona']}")
        if ubicacion.get('Sector'):
            partes.append(ubicacion['Sector'])
        if ubicacion.get('Detalle'):
            partes.append(ubicacion['Detalle'])
        return ' - '.join(partes) if partes else 'N/A'


class RiesgoModel:
    """Model for Tbl_Riesgo"""
    
    @staticmethod
    def get_all():
        """Get all riesgos"""
        return execute_query(
            "SELECT idRiesgo, Riesgo FROM Tbl_Riesgo ORDER BY FIELD(Riesgo, 'ALTO', 'MEDIO', 'BAJO')",
            fetch_all=True
        )
    
    @staticmethod
    def get_by_id(id_riesgo):
        """Get riesgo by ID"""
        return execute_query(
            "SELECT * FROM Tbl_Riesgo WHERE idRiesgo = %s",
            (id_riesgo,),
            fetch_one=True
        )


class DescripcionTipoModel:
    """Model for Tbl_DescripcionTipo"""
    
    @staticmethod
    def get_all():
        """Get all descripcion tipos"""
        return execute_query(
            "SELECT idDescripcionTipo, DescripcionTipo FROM Tbl_DescripcionTipo ORDER BY DescripcionTipo",
            fetch_all=True
        )
    
    @staticmethod
    def get_by_id(id_tipo):
        """Get descripcion tipo by ID"""
        return execute_query(
            "SELECT * FROM Tbl_DescripcionTipo WHERE idDescripcionTipo = %s",
            (id_tipo,),
            fetch_one=True
        )


class EstadoModel:
    """Model for managing tbl_estado"""
    
    @staticmethod
    def get_all():
        """Get all estados"""
        return execute_query(
            "SELECT idEstado, Estado FROM tbl_estado ORDER BY FIELD(Estado, 'PENDIENTE', 'PROCESO', 'CULMINADO')",
            fetch_all=True
        )
    
    @staticmethod
    def get_by_id(id_estado):
        """Get estado by ID"""
        return execute_query(
            "SELECT * FROM tbl_estado WHERE idEstado = %s",
            (id_estado,),
            fetch_one=True
        )
    
    @staticmethod
    def get_by_nombre(nombre):
        """Get estado by nombre"""
        return execute_query(
            "SELECT * FROM tbl_estado WHERE Estado = %s",
            (nombre,),
            fetch_one=True
        )


class AreaResponsableModel:
    """Model for Tbl_AreaResponsable"""
    
    @staticmethod
    def get_all():
        """Get all areas responsables"""
        return execute_query(
            "SELECT idAreaResponsable, AreaResponsable FROM Tbl_AreaResponsable ORDER BY AreaResponsable",
            fetch_all=True
        )
    
    @staticmethod
    def get_by_id(id_area):
        """Get area responsable by ID"""
        return execute_query(
            "SELECT * FROM Tbl_AreaResponsable WHERE idAreaResponsable = %s",
            (id_area,),
            fetch_one=True
        )


class ProyectoModel:
    """Model for Tbl_Proyectos"""
    
    @staticmethod
    def get_all():
        """Get all proyectos"""
        return execute_query(
            "SELECT idProyectos, Proyecto FROM Tbl_Proyectos ORDER BY Proyecto",
            fetch_all=True
        )
    
    @staticmethod
    def get_by_id(id_proyecto):
        """Get proyecto by ID"""
        return execute_query(
            "SELECT * FROM Tbl_Proyectos WHERE idProyectos = %s",
            (id_proyecto,),
            fetch_one=True
        )


