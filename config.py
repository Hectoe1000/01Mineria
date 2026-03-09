import os

# Configuración de la base de datos
# Usa variables de entorno en producción (Railway)
# o valores de Railway para desarrollo/pruebas

DB_CONFIG = {
    'host': os.environ.get('DB_HOST', 'centerbeam.proxy.rlwy.net'),
    'user': os.environ.get('DB_USER', 'root'),
    'password': os.environ.get('DB_PASSWORD', 'xjIkFDMLeGlztTsaAlDIjEQpVKiObtPj'),
    'database': os.environ.get('DB_NAME', 'sistema_reportes'),
    'port': int(os.environ.get('DB_PORT', 12842))
}

# Clave secreta de Flask
# En Railway, se configurará como variable de entorno
SECRET_KEY = os.environ.get('SECRET_KEY', 'tu_clave_secreta_aqui_cambiar_en_produccion')

# Configuración de Flask
DEBUG = os.environ.get('FLASK_DEBUG', 'False') == 'True'
PORT = int(os.environ.get('PORT', 5000))
