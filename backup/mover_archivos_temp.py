"""
Script para mover archivos de levantamiento de temp/ a la carpeta definitiva
Ejecutar UNA SOLA VEZ después de corregir las rutas en la BD
"""
import os
import shutil
from pathlib import Path

def mover_archivos_temp():
    """Mover todos los archivos de levantamiento de temp/ a uploads/"""
    
    temp_dir = Path('static/uploads/temp')
    uploads_dir = Path('static/uploads')
    
    if not temp_dir.exists():
        print("❌ Carpeta temp no existe")
        return
    
    # Buscar archivos de levantamiento en temp
    archivos_movidos = 0
    archivos_error = 0
    
    for archivo in temp_dir.glob('levantamiento_*'):
        if archivo.is_file():
            destino = uploads_dir / archivo.name
            
            try:
                # Si el archivo ya existe en destino, no mover
                if destino.exists():
                    print(f"⚠️  Ya existe: {archivo.name}")
                    continue
                
                # Mover archivo
                shutil.move(str(archivo), str(destino))
                print(f"✅ Movido: {archivo.name}")
                archivos_movidos += 1
                
            except Exception as e:
                print(f"❌ Error moviendo {archivo.name}: {e}")
                archivos_error += 1
    
    print(f"\n📊 Resumen:")
    print(f"   - Archivos movidos: {archivos_movidos}")
    print(f"   - Errores: {archivos_error}")
    
    if archivos_movidos > 0:
        print(f"\n✅ Proceso completado. Los archivos están ahora en static/uploads/")

if __name__ == '__main__':
    print("🔄 Moviendo archivos de levantamiento de temp/ a uploads/...\n")
    mover_archivos_temp()
