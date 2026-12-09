# 📱 Guía de Usuario — Moda Plus

Bienvenido/a a Moda Plus. Esta guía te ayuda a usar la aplicación tanto como **cliente** como **administrador**.

---

## 1. Primeros pasos

### Instalación
1. Descarga e instala el APK en tu teléfono Android.
2. Abre la app y verás la pantalla de bienvenida / carga.
3. Si ya tienes cuenta, inicia sesión con tu correo y contraseña.
4. Si es tu primera vez, toca **Crear cuenta** y completa el registro.

### Roles disponibles
- **Cliente**: puede ver el catálogo, hacer pedidos, pagar reservas y ver su perfil.
- **Administrador**: puede gestionar pedidos, productos, roles, ventas y reportes.

La app detecta automáticamente tu rol al iniciar sesión y muestra el menú correspondiente.

---

## 2. Vista de Cliente (Usuario)

Cuando inicias sesión como cliente, verás estas pestañas en la parte inferior:

### 🔍 Explorar
Navega por los productos disponibles. Puedes buscar por nombre o referencia y filtrar por categoría.

### 📦 Catálogo
Lista de productos con precios y tallas disponibles.

### 🧾 Pedidos
Aquí ves **tus pedidos** con su estado actual:

| Estado | Significado |
|--------|-------------|
| 🟠 En revisión | Tu comprobante está siendo revisado por el administrador |
| 🔴 Comprobante rechazado | Necesitas subir un nuevo comprobante de pago |
| 🟢 Listo para recoger | Tu pedido fue aprobado, puedes pasar por la tienda |
| 🟢 Completado | Pedido entregado y cerrado |
| ⚫ Anulado | Pedido cancelado |

Toca cualquier pedido para ver el detalle: total, fecha, medio de pago y comprobante.

### 👤 Perfil
- Edita tu teléfono y dirección.
- Ver tus pedidos y reservas (plan separe).
- Accede a Configuración y cierra sesión.

---

## 3. Vista de Administrador

Cuando inicias sesión como administrador, verás estas pestañas:

### 📊 Inicio
Panel con indicadores del negocio.

### 🔄 Separes
Gestiona los planes de separe y abonos de los clientes.

### 📋 Pedidos
Ves **todos los pedidos de la tienda** (no solo los tuyos). Desde aquí puedes:

- **Crear venta nueva**: registra una venta directa para un cliente.
- **Aprobar pago**: cuando un cliente subió su comprobante y está correcto.
- **Marcar como completado**: cuando el pedido fue entregado.
- **Anular pedido**: cancela un pedido pendiente o aprobado.
- **Rechazar comprobante**: si el comprobante no es válido, el cliente deberá subir uno nuevo.

### 📦 Catálogo
Gestiona productos, variantes, precios y stock.

### 👤 Perfil
Tus datos de contacto y cierre de sesión.

---

## 4. Cómo aprobar o aceptar un pedido (Admin)

1. Ve a **Pedidos**.
2. Busca el pedido que está en estado **En revisión**.
3. Tócalo para abrir el detalle.
4. Verás el comprobante subido por el cliente y los productos.
5. Si todo está correcto, toca **Aprobar pago**.
6. El estado cambiará a **Listo para recoger** y el cliente recibirá la notificación.

### ¿Por qué no puedo aceptar un pedido?

Si al tocar "Aprobar pago" ves un mensaje de permiso, es porque tu usuario no tiene asignado el permiso `ventas:editar`. Debes pedirle al administrador del sistema que:

1. Entre al módulo de **Roles y permisos**.
2. Asigne a tu usuario un rol que incluya el permiso para editar ventas.

> ⚠️ Solo el administrador con rol SUPERADMIN puede asignar roles y permisos.

---

## 5. Subir comprobante de pago (Cliente)

Si tu pago fue rechazado o estás haciendo una compra online:

1. Abre el pedido en estado **Comprobante rechazado**.
2. Toca **Subir nuevo comprobante**.
3. Selecciona la imagen o PDF del comprobante.
4. Confirma el envío. El pedido volverá a **En revisión**.

Formatos aceptados: PNG, JPG, PDF (máximo 1 MB).

---

## 6. Configuración de cuenta

Desde el menú lateral o la pestaña Perfil puedes:

- Cambiar tu teléfono y dirección.
- Ver tus reservas y abonos de plan separe.
- Cambiar preferencias de la app.
- Cerrar sesión.

---

## 7. Solución de problemas comunes

| Problema | Solución |
|----------|----------|
| No puedo iniciar sesión | Verifica tu correo y contraseña. Si olvidaste la contraseña, usa "¿Olvidaste tu contraseña?". |
| No aparecen los productos | Revisa tu conexión a internet. Desliza hacia abajo para recargar. |
| No puedo aprobar un pedido | Confirma que tu usuario tiene permiso `ventas:editar`. |
| Mi comprobante fue rechazado | Revisa el motivo en el detalle del pedido y sube uno nuevo. |
| La app se cierra sola | Asegúrate de tener la última versión del APK instalada. |

---

## 8. Soporte

Si tienes problemas técnicos o dudas sobre el funcionamiento de la app, contacta al administrador de Moda Plus o al soporte técnico de tu tienda.

---

**Versión de la app:** 0.1.4  
**Última actualización:** diciembre 2026
