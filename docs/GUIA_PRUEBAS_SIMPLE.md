# Guia de Pruebas: Control de Acceso por Roles

**Feature:** control-acceso-roles  
**Fecha:** 2026-03-05  
**Estado:** Listo para pruebas

---

## Pre-requisitos

Antes de comenzar las pruebas, asegurate de:

1. Script SQL ejecutado: `IMPLEMENTAR_CONTROL_ACCESO_ROLES.sql`
2. Carpeta temporal creada: `static/uploads/temp/`
3. Aplicacion iniciada: `python app.py`
4. Base de datos con datos de prueba

---

## Usuarios de Prueba

### Usuario ADMINISTRADOR (Ya existe)
- **DNI:** 12345678
- **Contraseña:** 123456
- **Rol:** ADMINISTRADOR

### Usuario SUPERVISOR (Crear con este script)

```sql
-- Crear usuario SUPERVISOR
INSERT INTO tbl_usuario (Dni, Contrasena, Nombre, AreaReportante) 
VALUES ('87654321', MD5('123456'), 'Supervisor Test', 'Area Operaciones');

-- Asignar rol SUPERVISOR (ID: 2)
INSERT INTO tbl_usuariorol (idUsuario, idRoles) 
VALUES (LAST_INSERT_ID(), 2);

-- Verificar
SELECT 
    u.idUsuario,
    u.Dni,
    u.Nombre,
    r.NombreRol
FROM tbl_usuario u
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
WHERE u.Dni = '87654321';
```

---

## Casos de Prueba

### CASO 1: Login y Redireccion por Rol

#### Test 1.1: Login como ADMINISTRADOR
**Pasos:**
1. Ir a http://localhost:5000/login
2. Ingresar DNI: `12345678`
3. Ingresar Contraseña: `123456`
4. Click en "Iniciar Sesion"

**Resultado Esperado:**
- Login exitoso
- Redirige al dashboard principal
- Muestra estadisticas y graficos
- Sidebar muestra "ADMINISTRADOR" en la parte inferior

#### Test 1.2: Login como SUPERVISOR
**Pasos:**
1. Ir a http://localhost:5000/login
2. Ingresar DNI: `87654321`
3. Ingresar Contraseña: `123456`
4. Click en "Iniciar Sesion"

**Resultado Esperado:**
- Login exitoso
- Redirige DIRECTAMENTE a la tabla de reportes (NO al dashboard)
- Muestra mensaje informativo azul: "Modo Supervisor: Puedes ver reportes y subir imagenes..."
- Sidebar muestra "SUPERVISOR" en la parte inferior

---

### CASO 2: Permisos de ADMINISTRADOR

#### Test 2.1: Ver botones de Admin
**Pasos:**
1. Login como ADMINISTRADOR
2. Ir a "Desvios Ambientales"
3. Observar los botones en la tabla

**Resultado Esperado:**
- Boton "Nuevo Reporte Ambiental" visible
- Boton "Exportar a Excel" visible
- En cada fila: botones Ver (azul), Editar (amarillo), Eliminar (rojo)
- Si hay reportes en PROCESO: boton Validar (verde)

---

### CASO 3: Permisos de SUPERVISOR

#### Test 3.1: Ver botones de Supervisor
**Pasos:**
1. Login como SUPERVISOR
2. Observar la interfaz

**Resultado Esperado:**
- Boton "Nuevo Reporte Ambiental" NO visible
- Boton "Exportar a Excel" NO visible
- Mensaje informativo azul visible
- En cada fila: solo boton Ver (azul)
- Si hay reportes PENDIENTES: boton Subir Levantamiento (morado)

---

### CASO 4: Flujo Completo de Validacion

#### Test 4.1: Supervisor sube imagen de levantamiento
**Pasos:**
1. Login como ADMINISTRADOR
2. Crear un reporte con estado PENDIENTE
3. Logout
4. Login como SUPERVISOR
5. Buscar el reporte PENDIENTE
6. Click en boton "Subir Levantamiento" (morado)
7. Arrastrar o seleccionar una imagen JPG/PNG
8. Verificar preview
9. Click en "Subir Imagen"

**Resultado Esperado:**
- Modal se abre correctamente
- Drag & drop funciona
- Preview de imagen se muestra
- Validacion de formato (solo JPG, PNG)
- Validacion de tamaño (max 5MB)
- Mensaje: "Imagen subida exitosamente. Estado cambiado a PROCESO"
- Estado del reporte cambia a PROCESO automaticamente
- Boton "Subir Levantamiento" desaparece
- Imagen guardada en `static/uploads/temp/`

#### Test 4.2: Admin ve indicador de pendientes
**Pasos:**
1. Logout
2. Login como ADMINISTRADOR
3. Ir al dashboard

**Resultado Esperado:**
- Tarjeta naranja/roja destacada visible
- Muestra numero de imagenes pendientes (1)
- Texto: "Imagen de levantamiento esperando validacion"
- Badge rojo animado en sidebar (numero 1)
- Click en tarjeta redirige a tabla filtrada por PROCESO

#### Test 4.3: Admin valida imagen (Aprobar)
**Pasos:**
1. Login como ADMINISTRADOR
2. Ir a "Desvios Ambientales"
3. Buscar reporte en PROCESO
4. Click en boton "Validar" (verde)
5. Verificar que se muestra la imagen
6. Click en "Aprobar"
7. Confirmar

**Resultado Esperado:**
- Modal se abre correctamente
- Muestra informacion del reporte
- Muestra informacion de la imagen (usuario, fecha)
- Imagen se visualiza correctamente
- Confirmacion solicitada
- Mensaje: "Imagen aprobada exitosamente"
- Estado cambia a CULMINADO automaticamente
- Imagen movida de `temp/` a `uploads/`
- Campo EvidenciaLevantamiento actualizado
- Indicador de pendientes desaparece del dashboard

#### Test 4.4: Admin valida imagen (Rechazar)
**Pasos:**
1. Repetir Test 4.1 (Supervisor sube imagen)
2. Login como ADMINISTRADOR
3. Ir a reporte en PROCESO
4. Click en "Validar"
5. Click en "Rechazar"
6. Escribir motivo (opcional): "Imagen borrosa"
7. Click en "Confirmar Rechazo"

**Resultado Esperado:**
- Campo de motivo aparece
- Boton "Confirmar Rechazo" aparece
- Confirmacion solicitada
- Mensaje: "Imagen rechazada. Estado cambiado a PENDIENTE"
- Estado vuelve a PENDIENTE automaticamente
- Imagen eliminada del servidor
- Supervisor puede volver a subir imagen

---

## Checklist Final de Pruebas

### Funcionalidades Basicas
- [ ] Login como ADMINISTRADOR funciona
- [ ] Login como SUPERVISOR funciona
- [ ] Redireccion automatica de SUPERVISOR funciona
- [ ] Logout funciona para ambos roles

### Permisos ADMINISTRADOR
- [ ] Puede ver dashboard
- [ ] Puede crear reportes
- [ ] Puede editar reportes
- [ ] Puede eliminar reportes
- [ ] Puede exportar a Excel
- [ ] Puede validar imagenes
- [ ] Ve boton "Validar" en reportes PROCESO
- [ ] Ve indicador de pendientes en dashboard
- [ ] Ve badge en sidebar

### Permisos SUPERVISOR
- [ ] NO puede ver dashboard
- [ ] NO puede crear reportes
- [ ] NO puede editar reportes
- [ ] NO puede eliminar reportes
- [ ] NO puede exportar a Excel
- [ ] Puede ver reportes
- [ ] Puede subir imagenes en reportes PENDIENTES
- [ ] Ve boton "Subir Levantamiento" solo en PENDIENTES
- [ ] Ve mensaje informativo

### Flujo de Validacion
- [ ] Supervisor sube imagen correctamente
- [ ] Estado cambia a PROCESO automaticamente
- [ ] Admin ve indicador de pendientes
- [ ] Admin puede aprobar imagen
- [ ] Estado cambia a CULMINADO al aprobar
- [ ] Imagen se mueve a carpeta definitiva
- [ ] Admin puede rechazar imagen
- [ ] Estado vuelve a PENDIENTE al rechazar
- [ ] Imagen se elimina al rechazar
- [ ] Supervisor puede volver a subir despues de rechazo

---

## Solucion de Problemas

### Error: "Tabla tbl_imagenes_pendientes no existe"
```bash
mysql -u root -p sistema_reportes < IMPLEMENTAR_CONTROL_ACCESO_ROLES.sql
```

### Error: "No se puede subir imagen"
```bash
mkdir -p static/uploads/temp
chmod 755 static/uploads/temp
```

### Error: "No tienes permisos"
```sql
-- Verificar rol del usuario
SELECT u.Dni, r.NombreRol
FROM tbl_usuario u
INNER JOIN tbl_usuariorol ur ON u.idUsuario = ur.idUsuario
INNER JOIN tbl_roles r ON ur.idRoles = r.idRoles
WHERE u.Dni = '87654321';
```

---

**Creado por:** Kiro AI  
**Fecha:** 2026-03-05  
**Version:** 1.0

