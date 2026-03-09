#!/usr/bin/env python3
"""Script para verificar las fechas en la base de datos"""

from config import DB_CONFIG
import mysql.connector

def verificar_fechas():
    """Verificar fechas en la tabla tbl_registro"""
    
    print("\n" + "="*80)
    print("VERIFICACIÓN DE FECHAS EN BASE DE DATOS")
    print("="*80)
    
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor(dictionary=True)
        
        # Consultar registros con sus fechas
        query = """
            SELECT 
                idRegistro,
                Codigo,
                FechaInicio,
                FechaEjecucion,
                Estado
            FROM tbl_registro
            ORDER BY idRegistro DESC
            LIMIT 10
        """
        
        cursor.execute(query)
        registros = cursor.fetchall()
        
        print(f"\n📊 Últimos {len(registros)} registros:\n")
        print("-" * 80)
        
        for reg in registros:
            print(f"\nID: {reg['idRegistro']}")
            print(f"  Código: {reg['Codigo']}")
            print(f"  Fecha Inicio: {reg['FechaInicio']} (tipo: {type(reg['FechaInicio']).__name__})")
            print(f"  Fecha Ejecución: {reg['FechaEjecucion']} (tipo: {type(reg['FechaEjecucion']).__name__})")
            print(f"  Estado: {reg['Estado']}")
            
            # Mostrar representación exacta
            if reg['FechaEjecucion']:
                print(f"  Fecha Ejecución (repr): {repr(reg['FechaEjecucion'])}")
        
        cursor.close()
        conn.close()
        
        print("\n" + "="*80)
        print("✅ Verificación completada")
        print("="*80)
        
    except Exception as e:
        print(f"\n❌ Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == '__main__':
    verificar_fechas()
