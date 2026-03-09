#!/usr/bin/env python3
"""Script para verificar imágenes en base de datos vs archivos físicos"""

import os
from pathlib import Path
from config import DB_CONFIG
import mysql.connector

def verificar_imagenes():
    """Verificar imágenes en BD y archivos físicos"""
    
    print("\n" + "="*60)
    print("VERIFICACIÓN DE IMÁGENES")
    print("="*60)
    
    # Conectar a BD
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor(dictionary=True)
        
        # Obtener imágenes de la BD
        cursor.execute("""
            SELECT 
                idImagenPendiente,
                idRegistro,
                RutaArchivo,
                Estado,
                FechaSubida
            FROM tbl_imagenes_pendientes
            ORDER BY FechaSubida DESC
        """)
        
        imagenes_bd = cursor.fetchall()
        
        print(f"\n📊 Imágenes en base de datos: {len(imagenes_bd)}")
        print("-" * 60)
        
        for img in imagenes_bd:
            ruta_bd = img['RutaArchivo']
            print(f"\nID: {img['idImagenPendiente']}")
            print(f"  Registro: {img['idRegistro']}")
            print(f"  Ruta BD: {ruta_bd}")
            print(f"  Estado: {img['Estado']}")
            
            # Verificar si el archivo existe
            # La ruta en BD es: "uploads/levantamiento_prueba_1.jpg"
            # Necesitamos buscar en: "static/uploads/levantamiento_prueba_1.jpg"
            
            posibles_rutas = [
                f"static/{ruta_bd}",
                ruta_bd,
                f"static/uploads/{Path(ruta_bd).name}"
            ]
            
            archivo_existe = False
            for ruta in posibles_rutas:
                if os.path.exists(ruta):
                    archivo_existe = True
                    print(f"  ✅ Archivo encontrado en: {ruta}")
                    print(f"     Tamaño: {os.path.getsize(ruta)} bytes")
                    break
            
            if not archivo_existe:
                print(f"  ❌ Archivo NO encontrado en ninguna ubicación")
                print(f"     Rutas verificadas:")
                for ruta in posibles_rutas:
                    print(f"       - {ruta}")
        
        cursor.close()
        conn.close()
        
        # Verificar archivos físicos en static/uploads
        print("\n" + "="*60)
        print("ARCHIVOS FÍSICOS EN static/uploads/")
        print("="*60)
        
        uploads_dir = Path("static/uploads")
        if uploads_dir.exists():
            archivos = list(uploads_dir.glob("*"))
            print(f"\nTotal archivos: {len(archivos)}")
            for archivo in archivos:
                if archivo.is_file():
                    print(f"  - {archivo.name} ({archivo.stat().st_size} bytes)")
        else:
            print("❌ El directorio static/uploads no existe")
        
        # Verificar temp
        temp_dir = Path("static/uploads/temp")
        if temp_dir.exists():
            print(f"\n📁 Archivos en static/uploads/temp/")
            archivos_temp = list(temp_dir.glob("*"))
            print(f"Total archivos: {len(archivos_temp)}")
            for archivo in archivos_temp:
                if archivo.is_file():
                    print(f"  - {archivo.name} ({archivo.stat().st_size} bytes)")
        
    except Exception as e:
        print(f"\n❌ Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == '__main__':
    verificar_imagenes()
