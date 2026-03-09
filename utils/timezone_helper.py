"""Helper para manejar zonas horarias - Perú (UTC-5)"""
from datetime import datetime, timezone, timedelta

# Zona horaria de Perú (UTC-5)
PERU_TZ = timezone(timedelta(hours=-5))


def get_fecha_actual_peru():
    """Obtiene la fecha actual en Perú en formato YYYY-MM-DD"""
    return datetime.now(PERU_TZ).strftime('%Y-%m-%d')


def get_datetime_actual_peru():
    """Obtiene la fecha y hora actual en Perú"""
    return datetime.now(PERU_TZ)


def convertir_a_peru(dt):
    """Convierte un datetime UTC a zona horaria de Perú"""
    if dt is None:
        return None
    
    # Si no tiene zona horaria, asumir que es UTC
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)
    
    # Convertir a zona horaria de Perú
    return dt.astimezone(PERU_TZ)


def formatear_fecha_peru(dt):
    """Formatea un datetime a string en formato YYYY-MM-DD en zona horaria de Perú"""
    if dt is None:
        return None
    
    dt_peru = convertir_a_peru(dt)
    return dt_peru.strftime('%Y-%m-%d')
