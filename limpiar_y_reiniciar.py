#!/usr/bin/env python3
"""Script para limpiar imágenes de prueba y registros en BD"""

import os
from pathlib import Path
from config import DB_CONFIG
import mysql.connector

def limpiar_todo():
    """Limpiar imágenes de prueba y registros en BD"""
    
    print("\n" + "="*60)
    print("LIMPIAR IMÁGENES DE PRUEBA")
    print("="*60)
    
    # 1. Eliminar archivos físicos de prueba
    print("\n📁 Eliminando archivos físicos...")
    uploads_dir = Path("static/uploads")
    
    archivos_eliminados = 0
    for archivo in uploads_dir.glob("levantamiento_prueba_*.jpg"):
        print(f"  🗑️  Eliminando: {archivo.name}")
        archivo.unlink()
        archivos_eliminados += 1
    
    print(f"  ✅ {archivos_eliminados} archivos eliminados")
    
    # 2. Eliminar registros de BD
    print("\n💾 Eliminando registros de base de datos...")
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        
        # Ver cuántos registros hay
        cursor.execute("SELECT COUNT(*) FROM tbl_imagenes_pendientes WHERE Estado = 'PENDIENTE'")
        total_antes = cursor.fetchone()[0]
        print(f"  📊 Registros pendientes antes: {total_antes}")
        
        # Eliminar registros pendientes
        cursor.execute("DELETE FROM tbl_imagenes_pendientes WHERE Estado = 'PENDIENTE'")
        conn.commit()
        
        # Verificar
        cursor.execute("SELECT COUNT(*) FROM tbl_imagenes_pendientes WHERE Estado = 'PENDIENTE'")
        total_despues = cursor.fetchone()[0]
        print(f"  ✅ Registros pendientes después: {total_despues}")
        
        cursor.close()
        conn.close()
        
    except Exception as e:
        print(f"  ❌ Error en BD: {e}")
    
    print("\n" + "="*60)
    print("✅ LIMPIEZA COMPLETADA")
    print("="*60)
    print("\nAhora puedes:")
    print("1. Ir al dashboard")
    print("2. Seleccionar un reporte")
    print("3. Hacer clic en 'Subir Levantamiento'")
    print("4. Subir tus imágenes reales")

if __name__ == '__main__':
    respuesta = input("\n⚠️  ¿Estás seguro de eliminar las imágenes de prueba? (s/n): ")
    if respuesta.lower() == 's':
        limpiar_todo()
    else:
        print("Operación cancelada")
