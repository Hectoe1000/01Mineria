#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Script para probar la conexión a MySQL de Railway
"""

import mysql.connector
from mysql.connector import Error

# Credenciales de Railway
DB_CONFIG = {
    'host': 'centerbeam.proxy.rlwy.net',
    'port': 12842,
    'user': 'root',
    'password': 'xjIkFDMLeGlztTsaAlDIjEQpVKiObtPj',
    'database': 'railway'
}

def probar_conexion():
    """Prueba la conexión a MySQL de Railway"""
    print("=" * 60)
    print("PROBANDO CONEXIÓN A MYSQL DE RAILWAY")
    print("=" * 60)
    print(f"\nHost: {DB_CONFIG['host']}")
    print(f"Port: {DB_CONFIG['port']}")
    print(f"User: {DB_CONFIG['user']}")
    print(f"Database: {DB_CONFIG['database']}")
    print("\nConectando...")
    
    try:
        # Intentar conexión
        connection = mysql.connector.connect(**DB_CONFIG)
        
        if connection.is_connected():
            db_info = connection.get_server_info()
            print(f"\n✅ CONEXIÓN EXITOSA")
            print(f"Versión de MySQL: {db_info}")
            
            # Obtener información de la base de datos
            cursor = connection.cursor()
            cursor.execute("SELECT DATABASE();")
            database = cursor.fetchone()
            print(f"Base de datos actual: {database[0]}")
            
            # Listar tablas
            cursor.execute("SHOW TABLES;")
            tables = cursor.fetchall()
            
            if tables:
                print(f"\n📊 Tablas encontradas ({len(tables)}):")
                for table in tables:
                    print(f"  - {table[0]}")
            else:
                print("\n⚠️  No hay tablas en la base de datos")
                print("Necesitas importar el schema con: importar_bd_railway.bat")
            
            # Verificar usuarios
            cursor.execute("SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'railway' AND table_name = 'tbl_usuario';")
            tiene_usuarios = cursor.fetchone()[0] > 0
            
            if tiene_usuarios:
                cursor.execute("SELECT COUNT(*) FROM tbl_usuario;")
                num_usuarios = cursor.fetchone()[0]
                print(f"\n👥 Usuarios en tbl_usuario: {num_usuarios}")
            
            cursor.close()
            connection.close()
            
            print("\n" + "=" * 60)
            print("✅ TODO CORRECTO - Listo para desplegar")
            print("=" * 60)
            return True
            
    except Error as e:
        print(f"\n❌ ERROR DE CONEXIÓN")
        print(f"Error: {e}")
        print("\nPosibles causas:")
        print("1. Credenciales incorrectas")
        print("2. No tienes conexión a internet")
        print("3. El servicio MySQL de Railway está detenido")
        print("\nVerifica las credenciales en Railway dashboard")
        return False

if __name__ == '__main__':
    probar_conexion()
    input("\nPresiona Enter para salir...")
