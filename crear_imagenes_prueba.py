#!/usr/bin/env python3
"""Script para crear imágenes de prueba"""

import os
from PIL import Image, ImageDraw, ImageFont

def crear_imagen_prueba(nombre_archivo, texto):
    """Crear una imagen de prueba con texto"""
    
    # Crear imagen de 800x600 con fondo blanco
    img = Image.new('RGB', (800, 600), color='white')
    draw = ImageDraw.Draw(img)
    
    # Dibujar un rectángulo de color
    draw.rectangle([50, 50, 750, 550], fill='#3b82f6', outline='#1e40af', width=5)
    
    # Agregar texto
    try:
        # Intentar usar una fuente del sistema
        font = ImageFont.truetype("arial.ttf", 40)
    except:
        # Si no encuentra la fuente, usar la predeterminada
        font = ImageFont.load_default()
    
    # Calcular posición del texto (centrado)
    bbox = draw.textbbox((0, 0), texto, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    x = (800 - text_width) // 2
    y = (600 - text_height) // 2
    
    # Dibujar texto
    draw.text((x, y), texto, fill='white', font=font)
    
    # Agregar información adicional
    info_text = f"Imagen de prueba: {nombre_archivo}"
    draw.text((100, 500), info_text, fill='white', font=font)
    
    return img

def main():
    """Crear imágenes de prueba en static/uploads"""
    
    print("\n" + "="*60)
    print("CREAR IMÁGENES DE PRUEBA")
    print("="*60)
    
    # Asegurar que existe el directorio
    os.makedirs('static/uploads', exist_ok=True)
    
    imagenes = [
        ('levantamiento_prueba_1.jpg', 'LEVANTAMIENTO 1'),
        ('levantamiento_prueba_2.jpg', 'LEVANTAMIENTO 2')
    ]
    
    for nombre, texto in imagenes:
        ruta = os.path.join('static/uploads', nombre)
        
        print(f"\n📸 Creando: {nombre}")
        img = crear_imagen_prueba(nombre, texto)
        img.save(ruta, 'JPEG', quality=85)
        
        # Verificar que se creó
        if os.path.exists(ruta):
            tamaño = os.path.getsize(ruta)
            print(f"   ✅ Creada exitosamente ({tamaño} bytes)")
        else:
            print(f"   ❌ Error al crear la imagen")
    
    print("\n" + "="*60)
    print("✅ Imágenes de prueba creadas en static/uploads/")
    print("="*60)
    print("\nAhora puedes:")
    print("1. Reiniciar el servidor Flask")
    print("2. Ir al dashboard y hacer clic en 'Verificar Imágenes'")
    print("3. Las imágenes deberían cargarse correctamente")

if __name__ == '__main__':
    try:
        main()
    except Exception as e:
        print(f"\n❌ Error: {e}")
        print("\nSi no tienes Pillow instalado, ejecuta:")
        print("  pip install Pillow")
