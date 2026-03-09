#!/usr/bin/env python3
"""
Script para limpiar archivos de imágenes en static/uploads
Elimina todas las imágenes de evidencia y levantamiento
Mantiene solo el archivo .gitkeep
"""

import os
import glob
from pathlib import Path

def limpiar_imagenes():
    """Elimina todas las imágenes de la carpeta uploads"""
    
    # Ruta a la carpeta uploads
    uploads_dir = Path(__file__).parent.parent / 'static' / 'uploads'
    
    if not uploads_dir.exists():
        print(f"❌ La carpeta {uploads_dir} no existe")
        return
    
    print(f"📁 Limpiando carpeta: {uploads_dir}")
    print("=" * 60)
    
    # Patrones de archivos a eliminar
    patrones = [
        'evidencia_*.jpg',
        'evidencia_*.jpeg',
        'evidencia_*.png',
        'evidencia_*.gif',
        'evidencia_*.webp',
        'levantamiento_*.jpg',
        'levantamiento_*.jpeg',
        'levantamiento_*.png',
        'levantamiento_*.gif',
        'levantamiento_*.webp',
        '*.jpg',  # Eliminar todos los JPG
        '*.jpeg', # Eliminar todos los JPEG
        '*.png',  # Eliminar todos los PNG
        '*.gif',  # Eliminar todos los GIF
        '*.webp', # Eliminar todos los WEBP
    ]
    
    total_eliminados = 0
    archivos_eliminados = []
    
    # Obtener todos los archivos de imagen
    extensiones = ['*.jpg', '*.jpeg', '*.png', '*.gif', '*.webp']
    archivos_a_eliminar = []
    
    for ext in extensiones:
        archivos_a_eliminar.extend(uploads_dir.glob(ext))
    
    # Eliminar archivos
    for archivo in archivos_a_eliminar:
        # No eliminar .gitkeep ni archivos del sistema
        if archivo.name in ['.gitkeep', 'image-removebg-preview.png', 'planet.png']:
            continue
            
        try:
            archivo.unlink()
            print(f"✓ Eliminado: {archivo.name}")
            archivos_eliminados.append(archivo.name)
            total_eliminados += 1
        except Exception as e:
            print(f"❌ Error al eliminar {archivo.name}: {e}")
    
    print("=" * 60)
    print(f"✅ Total de archivos eliminados: {total_eliminados}")
    
    # Verificar que .gitkeep sigue ahí
    gitkeep = uploads_dir / '.gitkeep'
    if gitkeep.exists():
        print("✓ Archivo .gitkeep preservado")
    else:
        print("⚠️ Advertencia: .gitkeep no encontrado")
        # Crear .gitkeep si no existe
        try:
            gitkeep.touch()
            print("✓ Archivo .gitkeep creado")
        except Exception as e:
            print(f"❌ Error al crear .gitkeep: {e}")
    
    # Mostrar archivos restantes
    archivos_restantes = [f for f in uploads_dir.iterdir() if f.is_file()]
    print(f"\n📊 Archivos restantes en uploads: {len(archivos_restantes)}")
    for archivo in archivos_restantes:
        print(f"   - {archivo.name}")
    
    return total_eliminados, archivos_eliminados

if __name__ == '__main__':
    print("\n🧹 LIMPIEZA DE IMÁGENES EN STATIC/UPLOADS")
    print("=" * 60)
    print("Este script eliminará TODAS las imágenes en static/uploads")
    print("Archivos que se mantendrán: .gitkeep")
    print("=" * 60)
    
    respuesta = input("\n¿Estás seguro de eliminar TODAS las imágenes? (si/no): ")
    
    if respuesta.lower() in ['si', 'sí', 's', 'yes', 'y']:
        total, archivos = limpiar_imagenes()
        print(f"\n✅ Limpieza completada - {total} archivos eliminados")
    else:
        print("\n❌ Operación cancelada")
