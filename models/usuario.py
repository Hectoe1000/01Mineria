"""Usuario model and authentication"""
import hashlib
from models.database import execute_query


class UsuarioModel:
    """Model for managing usuarios - usando tbl_usuario con roles"""
    
    @staticmethod
    def authenticate(dni, contraseña):
        """
        Authenticate a user using DNI and password
        
        Args:
            dni: DNI del usuario (8 dígitos)
            contraseña: Contraseña en texto plano
            
        Returns:
            User data with role if authenticated, None otherwise
        """
        contraseña_md5 = hashlib.md5(contraseña.encode()).hexdigest()
        
        user = execute_query(
            """
            SELECT 
                u.idUsuario,
                u.Dni,
                r.NombreRol as Rol
            FROM tbl_usuario u
            LEFT JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
            LEFT JOIN tbl_roles r ON ur.idRoles = r.idRoles
            WHERE u.Dni = %s AND u.Contrasena = %s
            """,
            (dni, contraseña_md5),
            fetch_one=True
        )
        
        return user
    
    @staticmethod
    def get_by_dni(dni):
        """
        Get user by DNI
        
        Args:
            dni: DNI del usuario (8 dígitos)
            
        Returns:
            User data with role if found, None otherwise
        """
        return execute_query(
            """
            SELECT 
                u.idUsuario,
                u.Dni,
                r.NombreRol as Rol
            FROM tbl_usuario u
            LEFT JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
            LEFT JOIN tbl_roles r ON ur.idRoles = r.idRoles
            WHERE u.Dni = %s
            """,
            (dni,),
            fetch_one=True
        )
