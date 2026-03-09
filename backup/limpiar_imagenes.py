"""
Script para limpiar todas las imágenes de uploads y temp
Ejecutar ANTES de reset_datos_completo.sql
"""
import os
import shutil
from pathlib import Path

def limpiar_imagenes():
    """Eliminar todas las imágenes excepto .gitkeep"""
    
    # Carpetas a limpiar
    carpetas = [
        Path('static/uploads'),
        Path('static/uploads/temp')
    ]
    
    archivos_eliminados = 0
    
    for carpeta in carpetas:
        if not carpeta.exists():
            print(f"⚠️  Carpeta no existe: {carpeta}")
            continue
        
        print(f"\n🔍 Limpiando: {carpeta}")
        
        for archivo in carpeta.iterdir():
            # No eliminar .gitkeep ni carpetas
            if archivo.name == '.gitkeep' or archivo.is_dir():
                continue
            
            try:
                archivo.unlink()
                print(f"  ✅ Eliminado: {archivo.name}")
                archivos_eliminados += 1
            except Exception as e:
                print(f"  ❌ Error eliminando {archivo.name}: {e}")
    
    print(f"\n📊 Resumen:")
    print(f"   - Archivos eliminados: {archivos_eliminados}")
    print(f"\n✅ Limpieza completada")

if __name__ == '__main__':
    print("🗑️  Limpiando todas las imágenes...\n")
    
    respuesta = input("⚠️  ¿Estás seguro de eliminar TODAS las imágenes? (si/no): ")
    
    if respuesta.lower() in ['si', 's', 'yes', 'y']:
        limpiar_imagenes()
    else:
        print("❌ Operación cancelada")
