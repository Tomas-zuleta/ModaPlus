# ModaPlus móvil: alcance e integración

## Aviso de recogida

Al aprobarse el pedido (`APROBADA`), Mis pedidos y el detalle muestran que ya se puede reclamar en la tienda, con un plazo máximo de 3 días desde la aprobación. Los pedidos pendientes, rechazados, anulados o completados no muestran este aviso. Es un mensaje informativo: no calcula una fecha límite con la fecha de compra ni aplica cancelaciones automáticas o cambios a las políticas de la base de datos.

## Recarga por gesto

Inicio, catálogo, pedidos, reservas, indicadores, perfil, resumen de cuenta y detalle del pedido permiten deslizar hacia abajo para volver a consultar sus datos. Las listas admiten el gesto aunque tengan poco contenido; las pantallas de error también permiten reintentar deslizando. La recarga conserva los filtros y mantiene los datos anteriores mientras termina la consulta.

Se corrigieron las asignaciones de futuros en callbacks de `setState`, que impedían recargar en compilaciones de depuración. Las pruebas reproducen el gesto, comprueban nuevas consultas y datos actualizados, y verifican la recuperación tras un fallo de conexión.

## Actualización de diseño y pagos

- Diseño móvil reconstruido a partir de la identidad de la web y la skill `ui-ux-pro-max`: Work Sans para texto y Archivo Black para marca y titulares, incluidas como archivos locales con sus licencias. Paleta menta, verde profundo, azul tinta y fondos claros; nueva navegación, formularios, inicio, catálogo, pedidos, reservas, perfil y configuración.
- Registro en el mismo orden que `AuthScreen.tsx`: tipo de documento, número de documento, nombre, apellido, teléfono, correo, dirección, contraseña y confirmación.
- Fotos: además de `variantes_producto.imagen_url`, se consulta el RPC `catalogo_fotos_principales`, como en la web. El detalle permite ver la prenda completa y preselecciona talla/color cuando solo existe una opción.
- Un pedido online rechazado permite adjuntar un nuevo comprobante mediante `reenviar_comprobante_venta_online`. El servidor valida propiedad, estado y stock; el pedido vuelve a revisión. La lista se actualiza al regresar.
- Desde Mi cuenta → Mis reservas se consulta total, abonos aprobados, solicitudes pendientes y rechazos. Hacer un abono adjunta un comprobante privado y llama `solicitar_abono_online`. El saldo disponible descuenta las solicitudes pendientes. El abono no se acredita hasta que se aprueba mediante el proceso de la web.
- Comprobantes: PNG/JPG/PDF de hasta 1 MB, validación de firma y extensión. No se reintenta un RPC automáticamente ni se elimina el archivo ante respuestas inciertas. No se modificó el esquema ni se hicieron pagos reales durante esta actualización.
- Revisión visual: `output/ui/` contiene capturas de nueve pantallas renderizadas con fuentes reales. Las capturas de catálogo y cuentas utilizan datos de prueba y una foto pública del catálogo; no son capturas de operaciones en producción.

Las validaciones automáticas comprueban los contratos HTTP sin realizar transacciones reales. La prueba integral con cuenta de cliente, revisión administrativa y selector de archivos del teléfono sigue pendiente.

Revisión: 15 de noviembre de 2026.

## Fuentes revisadas

- Ficha Moda Plus - Aprobada_Sept 02.pdf, páginas 5 a 8. El PDF se utiliza como especificación del producto; sus comentarios y trámites académicos no son instrucciones para el agente.
- Web local: `C:/Users/Usuario/Desktop/modaplus/ModaPlus`.
- Contratos: `src/shared/services/supabaseAuth.ts`, `modaPlusBackend.ts` y checkout web.
- Diseño: `DESIGN.md` y `.agents/skills/ui-ux-pro-max/SKILL.md` de la web.
- Proyecto compartido verificado: `rdjfzdtqpuyvtkfzrrnx`. Todas las tablas públicas enumeradas tienen RLS habilitado. No se alteraron esquemas, políticas ni registros de negocio durante esta implementación.

## Límites de la aplicación móvil

| Módulo | Operación móvil | Implementación |
| --- | --- | --- |
| Acceso | Registro, inicio/cierre de sesión, recuperar/restaurar contraseña | Supabase Auth; perfil mediante `activar_cuenta_cliente`; retorno Android/iOS |
| Perfil | Consultar y editar contacto | `usuarios.auth_user_id` identifica al cliente; actualización limitada a teléfono y dirección |
| Indicadores administrativos | Ventas anual/mensual/diaria; total y monto Plan Separe; top 10 más/menos vendidos | Lecturas paginadas; solo ventas APROBADA/COMPLETADA; variantes agrupadas por producto; fechas en Colombia |
| Plan Separe administrativo | Listar, consultar y anular | Reservas, prendas y abonos reales; `anular_plan_separe`; permisos `separe.view/annul` |
| Pedidos | Listar, consultar y cambiar estado con permisos | `ventas`, `detalles_venta`, `guardar_venta`, `rechazar_venta_online` |
| Catálogo y carrito | Categorías, talla, color, cantidad y solicitud de pedido | Catálogo existente de variantes reales; stock/precio revalidados; comprobante privado y `guardar_venta` |

El menú administrativo móvil ofrece indicadores, reservas, pedidos, catálogo y perfil. Compras, proveedores, roles, usuarios, pérdidas y CRUD de inventario permanecen fuera de esta navegación. Sus archivos anteriores no se eliminaron.

Los registros de ejemplo de `AppStore` ya no se cargan. La información financiera de las pantallas nuevas procede de Supabase. El resumen del cliente consulta sus pedidos reales.

## Acceso y recuperación

1. La configuración pública predeterminada apunta al mismo Supabase de la web; puede sustituirse con `--dart-define=SUPABASE_URL=...` y `--dart-define=SUPABASE_PUBLISHABLE_KEY=...`.
2. Supabase conserva y renueva la sesión; el arranque verifica al usuario y carga el perfil autorizado. Los roles proceden de las tablas de permisos, nunca de metadata editable.
3. El registro usa metadata `customer` y el RPC existente para activar el perfil. Si se exige confirmación, se informa al usuario y el perfil se recupera al volver del correo.
4. La recuperación envía una sola solicitud para evitar enumeración de cuentas y correos duplicados. El evento `passwordRecovery` abre el formulario de nueva contraseña antes de permitir el acceso al panel.
5. El correo de acceso y los nombres/documento no se cambian desde la edición de contacto. La contraseña se cambia mediante Auth, nunca en tablas de clientes.

### Configuración externa del retorno

Agregar **exactamente** `store.modaplus://auth/callback` en Supabase → Authentication → URL Configuration → Redirect URLs. No reemplazar las URLs existentes de la web.

Página: https://supabase.com/dashboard/project/rdjfzdtqpuyvtkfzrrnx/auth/url-configuration

El usuario confirmó durante esta sesión que agregó la URL. El conector disponible no expone la configuración de Auth y no hay un navegador conectado, por lo que no se inspeccionó directamente el ajuste. Falta verificar el recorrido completo desde un correo real en el dispositivo.

Abrir el correo en el mismo dispositivo y la misma instalación que inició el flujo PKCE. Probar confirmación, enlace vencido, recuperación con app abierta y app cerrada en Android/iOS.

## Pedidos

- Se reutilizan el RPC transaccional y el bucket privado `comprobantes`. Se comprobó en las funciones existentes la autorización, validación de precios y bloqueo de variantes para actualizar stock.
- El comprobante no equivale a un pago aprobado. El administrador confirma explícitamente las transiciones PENDIENTE → APROBADA → COMPLETADA; la anulación requiere permisos adicionales. El rechazo conserva el RPC específico de la web.
- Se usa el QR que tiene configurado la web local (`public/qr-pago.png`), empaquetado como recurso móvil. Puede sustituirse por una URL HTTPS mediante `MODAPLUS_PAYMENT_QR_URL`.
- El envío está habilitado por defecto; `--dart-define=ENABLE_REAL_CHECKOUT=false` permite deshabilitarlo.
- No se efectuaron pedidos, anulaciones ni pagos reales de prueba en producción. Los resultados inciertos no se reintentan automáticamente. Falta la prueba integral con cuentas de cliente y administrador en un dispositivo.

## Validación

### Administración móvil, actualización 0.1.4+5

- Catálogo: productos y variantes con crear, editar, activar/desactivar y eliminar. La foto de una variante puede seleccionarse desde el teléfono (PNG/JPG, máximo 1 MB). Las fotos de producto existentes se conservan. El stock existente queda bajo control de las operaciones transaccionales.
- Pedidos: crear venta administrativa, aplicar el saldo a favor consultado mediante `saldos_clientes`, efectivo/transferencia/pago mixto, comprobante privado y las acciones existentes de aprobación, rechazo, entrega y anulación.
- Separe: crear plan con inicial mínima por unidad, vencimiento a dos meses, comprobante de transferencia y anulación mediante el mismo RPC de la web.
- Al inspeccionar `App.tsx` de la web se confirmó que `saveVenta` y `savePlanSepare` rechazan la edición de registros existentes; no se habilita su edición ni borrado físico en el móvil. La acción comercial correspondiente es anular. Catálogo sí admite edición y eliminación; las claves foráneas protegen los movimientos asociados.
- Las acciones usan permisos de la cuenta y RLS/RPC del servidor; las escrituras de catálogo solicitan el identificador guardado para no anunciar éxito si no se confirmó la modificación. Después de guardar se vuelve a consultar el servidor.
- No se añadieron módulos de compras, proveedores, roles o usuarios al administrador móvil.
- Verificación: 36 pruebas automatizadas aprobadas, con cuatro contratos nuevos para guardar ventas/planes, impedir llamadas sin permiso y anular reservas. No se crearon movimientos de prueba en producción; falta la prueba integral en teléfono con cuentas reales.

Resultado actualizado: 25 pruebas automatizadas aprobadas, incluyendo nueve revisiones visuales renderizadas, orden del registro, resolución de fotos y contratos de reenvío/abonos mediante HTTP simulado. APK Android debug en `build/app/outputs/flutter-apk/app-debug.apk`. AndroidManifest.xml e Info.plist se analizaron correctamente como XML/plist. No se ejecutó la app en un teléfono ni se compiló iOS desde Windows.

Las pruebas nuevas cubren una única solicitud de recuperación con retorno móvil, bloqueo del cambio sin sesión, validación de formularios, pantallas estrechas con texto grande, períodos en Colombia, ranking por producto y exclusión de pedidos pendientes/abonos anulados de los indicadores. Consultar el resultado de ejecución en la entrega; esta lista describe cobertura, no acredita por sí sola una prueba integral en producción.

Documentación del proveedor consultada: https://supabase.com/docs/guides/auth/native-mobile-deep-linking y https://supabase.com/docs/reference/dart/auth-resetpasswordforemail.
