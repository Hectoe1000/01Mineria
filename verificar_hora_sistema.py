#!/usr/bin/env python3
"""Verificar hora del sistema"""
from datetime import datetime
import time

print("\n" + "="*60)
print("VERIFICACIÓN DE HORA DEL SISTEMA")
print("="*60)

# Hora local del sistema
hora_local = datetime.now()
print(f"\nHora local del sistema: {hora_local}")
print(f"Fecha: {hora_local.strftime('%Y-%m-%d')}")
print(f"Hora: {hora_local.strftime('%H:%M:%S')}")

# Hora UTC
hora_utc = datetime.utcnow()
print(f"\nHora UTC: {hora_utc}")
print(f"Fecha UTC: {hora_utc.strftime('%Y-%m-%d')}")
print(f"Hora UTC: {hora_utc.strftime('%H:%M:%S')}")

# Diferencia
diferencia = (hora_local - hora_utc).total_seconds() / 3600
print(f"\nDiferencia horaria: {diferencia:.1f} horas")

# Zona horaria esperada para Perú
print(f"\nZona horaria esperada para Perú: UTC-5")
print(f"Zona horaria actual del sistema: UTC{diferencia:+.1f}")

if abs(diferencia - (-5)) > 0.5:
    print("\n⚠️ ADVERTENCIA: La zona horaria del sistema NO está configurada para Perú")
    print("   Deberías configurar tu sistema a UTC-5 (hora de Perú)")
else:
    print("\n✅ La zona horaria del sistema está correctamente configurada para Perú")
