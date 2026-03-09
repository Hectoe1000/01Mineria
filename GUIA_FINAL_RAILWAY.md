# 🚀 Guía Final - Despliegue en Railway

## ✅ Configuración Completada

Tu proyecto ya está configurado con las credenciales de Railway:

```
Host: centerbeam.proxy.rlwy.net
Port: 12842
User: root
Password: MYSQLPASSWORD
Database: railway
```

## 📋 Pasos para Desplegar

### Paso 0: Probar Conexión (Opcional pero Recomendado)

Antes de desplegar, prueba que puedes conectarte a MySQL:

```bash
probar_conexion.bat
```

Esto verificará:
- ✅ Conexión a MySQL funciona
- ✅ Credenciales correctas
- ✅ Base de datos accesible
- ✅ Tablas existentes (si ya importaste)

### Paso 1: Login en Railway

```bash
railway login
```

Se abrirá tu navegador para autenticarte.

### Paso 2: Vincular Proyecto

```bash
railway link
```

Selecciona el proyecto que tiene el MySQL (centerbeam.proxy.rlwy.net).

### Paso 3: Configurar Variables de Entorno

```bash
configurar_railway.bat
```

Esto configura automáticamente:
- DB_HOST=centerbeam.proxy.rlwy.net
- DB_PORT=12842
- DB_USER=root
- DB_PASSWORD=MYSQLPASSWORD
- DB_NAME=railway
- SECRET_KEY=(generada automáticamente)

### Paso 4: Importar Base de Datos

```bash
importar_bd_railway.bat
```

Esto importa:
- ✅ Schema completo (todas las tablas)
- ✅ Migraciones (001-004)
- ✅ Stored procedures
- ✅ Datos iniciales

### Paso 5: Desplegar Aplicación

```bash
desplegar_railway.bat
```

Esto:
- ✅ Sube tu código a Railway
- ✅ Instala dependencias
- ✅ Inicia la aplicación
- ✅ Genera dominio público

## ⚡ Comandos Completos (Copiar y Pegar)

```bash
# 0. Probar conexión (opcional)
probar_conexion.bat

# 1. Login
railway login

# 2. Vincular proyecto
railway link

# 3. Configurar variables
configurar_railway.bat

# 4. Importar base de datos
importar_bd_railway.bat

# 5. Desplegar aplicación
desplegar_railway.bat
```

## 🎯 Verificación

### Ver Variables Configuradas
```bash
railway variables
```

### Ver Logs en Tiempo Real
```bash
railway logs
```

### Obtener URL de la Aplicación
```bash
railway domain
```

### Abrir Dashboard
```bash
railway open
```

## ✅ Probar la Aplicación

Una vez desplegada, abre la URL y prueba:

**ADMINISTRADOR:**
- DNI: `12345678`
- Contraseña: `123456`

**SUPERVISOR:**
- DNI: `87654321`
- Contraseña: `123456`

## 🐛 Solución de Problemas

### Error: "railway: command not found"

Instala Railway CLI:
```powershell
iwr https://railway.app/install.ps1 | iex
```

Luego reinicia tu terminal.

### Error: "Can't connect to MySQL server"

Ejecuta:
```bash
probar_conexion.bat
```

Si falla, verifica:
1. Tienes conexión a internet
2. Las credenciales son correctas
3. El servicio MySQL está activo en Railway

### Error al Importar Base de Datos

Si alguna migración falla:
1. No te preocupes, continúa con el despliegue
2. Puedes importar manualmente las tablas faltantes
3. O ejecutar solo el schema principal

### Aplicación No Inicia

Ver logs:
```bash
railway logs
```

Busca errores de:
- Conexión a base de datos
- Dependencias faltantes
- Errores de Python

## 📊 Archivos Importantes

### Configuración
- `config.py` - Configuración de base de datos (ya actualizado)
- `Procfile` - Configuración de Railway
- `requirements.txt` - Dependencias Python
- `runtime.txt` - Versión de Python

### Scripts de Despliegue
- `probar_conexion.bat` - Probar conexión a MySQL
- `configurar_railway.bat` - Configurar variables
- `importar_bd_railway.bat` - Importar base de datos
- `desplegar_railway.bat` - Desplegar aplicación

### Base de Datos
- `database/schema/database.sql` - Schema principal
- `database/migrations/` - Migraciones
- `database/stored_procedures/` - Stored procedures

## 💡 Consejos

1. **Prueba la conexión primero** con `probar_conexion.bat`
2. **Importa la base de datos** antes de desplegar la app
3. **Revisa los logs** si algo falla
4. **Haz backup** de tu base de datos local antes de importar
5. **Usa el dashboard de Railway** para monitorear

## 🎉 Resultado Final

Después de completar todos los pasos:

✅ MySQL en Railway con todas tus tablas
✅ Aplicación Python corriendo en Railway
✅ Dominio público accesible
✅ Sistema de notificaciones funcionando
✅ Todo conectado y operativo

## 📞 Ayuda

Si tienes problemas:
1. Ejecuta `probar_conexion.bat` para verificar MySQL
2. Ejecuta `railway logs` para ver errores
3. Revisa el dashboard de Railway
4. Verifica las variables con `railway variables`

## 🔄 Actualizar Aplicación

Para actualizar después del primer despliegue:

```bash
railway up
```

Railway desplegará automáticamente los cambios.

---

**Tiempo estimado total:** 10-15 minutos

**Estado:** ✅ Listo para desplegar
