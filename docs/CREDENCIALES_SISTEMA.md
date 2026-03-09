# Credenciales del Sistema

## Usuarios Configurados

Según la verificación de la base de datos, tienes 2 usuarios creados:

### 👤 ADMINISTRADOR

```
DNI: 12345678
Contraseña: 123456
Rol: ADMINISTRADOR
```

**Funcionalidades:**
- Acceso completo al dashboard
- Crear, editar, eliminar reportes
- Exportar a Excel
- Validar imágenes de levantamiento
- Ver indicador de pendientes

---

### 👤 SUPERVISOR

```
DNI: 87654321
Contraseña: 123456
Rol: SUPERVISOR
```

**Funcionalidades:**
- Ver tabla de reportes (solo lectura)
- Ver detalles de reportes
- Subir imágenes de levantamiento en reportes PENDIENTES
- NO puede crear, editar o eliminar reportes
- NO puede exportar a Excel
- NO puede acceder al Dashboard

---

## Cómo Ingresar

1. Abrir navegador en: `http://localhost:5000`
2. Ingresar DNI (8 dígitos)
3. Ingresar Contraseña
4. Click en "Iniciar Sesión"

---

## Verificar Usuarios en Base de Datos

Para ver todos los usuarios y sus roles, ejecuta:

```bash
python ver_usuarios_simple.py
```

---

## Crear Nuevos Usuarios

### Opción 1: Usando SQL

```sql
-- 1. Crear usuario
INSERT INTO tbl_usuario (Dni, Contrasena, Nombre) 
VALUES ('11111111', MD5('micontraseña'), 'Nombre Usuario');

-- 2. Obtener ID del usuario recién creado
SELECT idUsuario FROM tbl_usuario WHERE Dni = '11111111';

-- 3. Asignar rol (1=ADMINISTRADOR, 2=SUPERVISOR)
INSERT INTO tbl_usuariorol (idUsuario, idRoles) 
VALUES (ID_OBTENIDO, 2);  -- 2 para SUPERVISOR
```

### Opción 2: Usando Python

Crea un script similar a `insertar_admin_tbl_usuario.py` pero para SUPERVISOR.

---

## Cambiar Contraseña

Si necesitas cambiar la contraseña de un usuario:

```sql
-- Cambiar contraseña del SUPERVISOR
UPDATE tbl_usuario 
SET Contrasena = MD5('nueva_contraseña') 
WHERE Dni = '87654321';
```

---

## Notas Importantes

1. **Formato de Contraseñas:**
   - Las contraseñas se guardan en formato MD5 (hash)
   - No puedes ver la contraseña original en la base de datos
   - Solo puedes ver el hash MD5

2. **DNI:**
   - Debe tener exactamente 8 dígitos
   - Se usa como nombre de usuario para el login

3. **Roles:**
   - ID 1 = ADMINISTRADOR
   - ID 2 = SUPERVISOR
   - Los roles se asignan en la tabla `tbl_usuariorol`

4. **Seguridad:**
   - Cambia las contraseñas por defecto en producción
   - Usa contraseñas más seguras
   - No compartas las credenciales

---

## Solución de Problemas

### "DNI o contraseña incorrectos"

1. Verifica que el DNI tenga 8 dígitos
2. Verifica que la contraseña sea correcta
3. Ejecuta `python ver_usuarios_simple.py` para ver usuarios disponibles
4. Verifica que el usuario tenga un rol asignado

### "No tienes permisos para acceder a esta función"

- El usuario no tiene el rol adecuado para esa función
- Verifica el rol del usuario en la base de datos
- SUPERVISOR tiene funcionalidades limitadas

### "Error de conexión a la base de datos"

1. Verifica que MySQL esté corriendo
2. Verifica las credenciales en `config.py`
3. Verifica que la base de datos `sistema_reportes` exista
