# Sistema de Notificaciones de Rechazo

## Descripción

Sistema que permite al administrador rechazar imágenes de levantamiento con un motivo específico, y notificar al supervisor para que pueda ver por qué fueron rechazadas y subir nuevas imágenes.

## Flujo Completo

### 1. Supervisor Sube Imágenes
- Supervisor sube múltiples imágenes de levantamiento
- Reporte cambia a estado PROCESO
- Imágenes quedan en `tbl_imagenes_pendientes` con Estado='PENDIENTE'

### 2. Administrador Valida
- Administrador ve el botón "Validar" en reportes con imágenes pendientes
- Abre el modal de validación y ve todas las imágenes
- Tiene dos opciones:
  - **Aprobar**: Imágenes pasan a `Tbl_ImagenesRegistro`, reporte a CULMINADO
  - **Rechazar**: Debe escribir un motivo obligatorio

### 3. Rechazo con Motivo
- Al hacer clic en "Rechazar", aparece un campo de texto
- El administrador DEBE escribir el motivo del rechazo
- Al confirmar:
  - Se eliminan las imágenes de `tbl_imagenes_pendientes`
  - Se eliminan los archivos físicos
  - Se guarda el motivo en `tbl_historial_rechazos`
  - Reporte vuelve a estado PENDIENTE
  - Supervisor puede volver a subir imágenes

### 4. Supervisor Ve el Motivo
- Cuando el supervisor abre el modal "Subir Levantamiento" en un reporte rechazado
- Aparece una **alerta roja** en la parte superior del modal
- La alerta muestra:
  - ❌ Título: "Imágenes Rechazadas"
  - Motivo del rechazo
  - Fecha y hora del rechazo
- El supervisor puede cerrar la alerta y subir nuevas imágenes
- La notificación se marca como "vista" automáticamente

## Estructura de Base de Datos

### Tabla: tbl_historial_rechazos

```sql
CREATE TABLE tbl_historial_rechazos (
    idRechazo INT AUTO_INCREMENT PRIMARY KEY,
    idRegistro INT NOT NULL,
    MotivoRechazo TEXT NOT NULL,
    idUsuarioRechazo INT NOT NULL,
    FechaRechazo DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Visto TINYINT(1) DEFAULT 0,
    FOREIGN KEY (idRegistro) REFERENCES Tbl_Registro(idRegistro),
    FOREIGN KEY (idUsuarioRechazo) REFERENCES tbl_usuario(idUsuario)
);
```

### Campos:
- `idRechazo`: ID único del rechazo
- `idRegistro`: ID del reporte rechazado
- `MotivoRechazo`: Texto explicando por qué se rechazó
- `idUsuarioRechazo`: ID del administrador que rechazó
- `FechaRechazo`: Fecha y hora del rechazo
- `Visto`: 0 = no visto, 1 = visto por el supervisor

## Endpoints API

### 1. Rechazar Levantamiento
```
POST /reporte/<id>/rechazar-levantamiento
Rol: ADMINISTRADOR
Body: {
    "ids_imagenes": [1, 2, 3],
    "motivo": "Las imágenes están borrosas"
}
```

### 2. Obtener Último Rechazo
```
GET /reporte/<id>/ultimo-rechazo
Rol: SUPERVISOR, ADMINISTRADOR
Response: {
    "success": true,
    "rechazo": {
        "idRechazo": 1,
        "MotivoRechazo": "Las imágenes están borrosas",
        "FechaRechazo": "2026-03-06 14:30:00",
        "Visto": 0
    }
}
```

### 3. Marcar Notificación como Vista
```
POST /notificacion-rechazo/<id>/marcar-visto
Rol: SUPERVISOR
```

### 4. Obtener Mis Notificaciones
```
GET /mis-notificaciones-rechazo
Rol: SUPERVISOR
Response: {
    "success": true,
    "total": 2,
    "notificaciones": [...]
}
```

## Interfaz de Usuario

### Modal de Validación (Administrador)

1. **Botón "Rechazar"**: Al hacer clic, muestra el campo de motivo
2. **Campo de Motivo**: Textarea obligatorio para escribir el motivo
3. **Botón "Confirmar Rechazo"**: Aparece después de hacer clic en "Rechazar"
4. **Validación**: No permite rechazar sin motivo

### Modal de Subir Levantamiento (Supervisor)

1. **Alerta de Rechazo**: Aparece automáticamente si hay un rechazo previo
2. **Diseño**: Fondo rojo con borde, icono de advertencia
3. **Contenido**:
   - Título: "❌ Imágenes Rechazadas"
   - Motivo del rechazo
   - Fecha y hora
   - Botón para cerrar la alerta
4. **Comportamiento**: Se marca como "visto" automáticamente al abrir el modal

## Ejemplos de Uso

### Ejemplo 1: Rechazo por Calidad
```
Motivo: "Las imágenes están muy oscuras y no se puede ver el detalle del problema. 
Por favor, toma las fotos con mejor iluminación."
```

### Ejemplo 2: Rechazo por Contenido
```
Motivo: "Las imágenes no corresponden al reporte. Se solicitó evidencia del derrame 
de aceite, pero las fotos muestran otra área."
```

### Ejemplo 3: Rechazo por Cantidad
```
Motivo: "Se requieren al menos 3 imágenes mostrando diferentes ángulos del problema. 
Solo se subió 1 imagen."
```

## Ventajas del Sistema

1. **Comunicación Clara**: El supervisor sabe exactamente por qué se rechazó
2. **Trazabilidad**: Se guarda historial de todos los rechazos
3. **Mejora Continua**: Los supervisores aprenden qué tipo de imágenes se requieren
4. **Transparencia**: Todo queda registrado con fecha, hora y responsable
5. **Eficiencia**: Evita idas y vueltas innecesarias

## Archivos Modificados

- `database/migrations/003_sistema_notificaciones_rechazo.sql` - Migración de BD
- `app.py` - Endpoints de rechazo y notificaciones
- `templates/desvios_content.html` - UI de alertas y modales
- `docs/SISTEMA_NOTIFICACIONES_RECHAZO.md` - Esta documentación

## Pruebas

### Caso de Prueba 1: Rechazo Exitoso
1. Como ADMINISTRADOR, abrir modal de validación
2. Hacer clic en "Rechazar"
3. Escribir motivo: "Imágenes borrosas"
4. Confirmar rechazo
5. Verificar que reporte vuelve a PENDIENTE
6. Como SUPERVISOR, abrir modal de subir levantamiento
7. Verificar que aparece alerta roja con el motivo

### Caso de Prueba 2: Validación de Motivo Obligatorio
1. Como ADMINISTRADOR, abrir modal de validación
2. Hacer clic en "Rechazar"
3. Dejar el campo de motivo vacío
4. Hacer clic en "Confirmar Rechazo"
5. Verificar que muestra error: "Debes especificar un motivo de rechazo"

### Caso de Prueba 3: Múltiples Rechazos
1. Rechazar un reporte con motivo A
2. Supervisor sube nuevas imágenes
3. Rechazar nuevamente con motivo B
4. Verificar que se muestra el motivo B (el más reciente)

---

**Fecha de implementación**: 2026-03-06  
**Versión**: 1.0  
**Estado**: Implementado y probado
