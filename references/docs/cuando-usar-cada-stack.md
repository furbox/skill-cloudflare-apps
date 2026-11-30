# ¿Cuándo uso una web, una app o las dos?

_Última revisión: 2026-11-30._

Las reglas de este documento se aplican a los proyectos que viven en `proyectos/` según [`./convenciones.md`](./convenciones.md).

## 1. La regla en una frase

**Web** = contenido que no cambia por usuario y no guarda datos; **app** = hay login, base de datos o lógica de negocio; **web-app** = un sitio público y un panel/app que son el mismo proyecto.

## 2. Checklist de decisión

Respondé sí o no. Con un solo sí en las preguntas 1 a 6, necesitás una app (o una web-app si además hay sitio público).

1. ¿Alguien inicia sesión (clientes, empleados, administradores)?
2. ¿Se guardan datos que cambian (pedidos, turnos, clientes, stock, movimientos)?
3. ¿Hay un panel de administración con altas, bajas o modificaciones?
4. ¿Hay lógica de negocio (cálculos, estados, aprobaciones, saldos, vencimientos)?
5. ¿Hay tiempo real (notificaciones, chat, tableros que se actualizan solos)?
6. ¿Hay subida de archivos que después se consultan (facturas, fotos, comprobantes)?
7. ¿El cliente edita el contenido del sitio (textos, precios, fotos) en vez de pedirte el cambio a vos?

Cómo leer el resultado:

- Si todo es no → **web**.
- Si algún sí en 1 a 6 → **app**. Si además hay un sitio público (landing, catálogo, institucional) → **web-app**.
- Si solo la 7 es sí → sigue siendo **web**, pero con una app chica de edición al lado (o una app si la edición es frecuente). Ver sección 5.

**Caso "formulario de contacto":** sigue siendo **web**. Un Worker mínimo recibe el formulario y envía el email, sin base de datos. Si el destino es una casilla tuya o del cliente, alcanza con Email Service (en Free solo entrega a direcciones verificadas de la cuenta); si el email va a usuarios arbitrarios se usa Resend desde el Worker.

## 3. Tabla comparativa

| | Web | App | Web-app |
|---|---|---|---|
| **Qué incluye** | Páginas y assets estáticos, más un Worker mínimo solo si hay formulario de contacto | Un Worker con backend y front (Hono en JavaScript con JSX, HTML renderizado en servidor, HTMX + Alpine), formularios, login con sesiones, panel/admin | Las dos cosas como un mismo proyecto: sitio público + panel/app |
| **Productos de Cloudflare que usa** | Workers Static Assets; Workers solo para el formulario; Email Service o Resend para el contacto | Workers, D1 para datos relacionales, KV solo para lectura intensiva de datos que casi no cambian, R2 para archivos, Durable Objects para tiempo real, Resend para emails a usuarios | Los de web más los de app, separados por parte (`web/` y `app/`) |
| **Qué cuota Free consume** | Assets estáticos gratis e ilimitados; el Worker del formulario consume de los 100.000 req/día compartidos por cuenta | Cada request dinámico consume de los 100.000 req/día compartidos por cuenta; además cuentan los topes de cada producto usado (D1: 10 bases por cuenta; KV: 1.000 escrituras/día; Durable Objects: 100.000 req/día y 5 GB de storage; R2: 10 GB-mes) | La suma de ambas partes contra los mismos topes compartidos por cuenta |
| **Mantenimiento estimado** | Bajo: se actualiza cuando cambia el contenido o el diseño | Medio-alto: usuarios, datos y lógica que cuidar, más seguimiento del consumo diario en el dashboard | El más alto: dos superficies que mantener como un solo proyecto |

## 4. Ejemplos

### Web

- Landing de un servicio (plomero, abogado, curso).
- Sitio corporativo institucional de 5 a 10 páginas.
- Portfolio de fotógrafo o estudio.
- Blog personal o de empresa.
- Catálogo sin carrito (lista de productos con precios y botón de WhatsApp o formulario).

### App

- Sistema contable interno (movimientos, saldos, reportes).
- Panel de pedidos para un comercio (estados, repartos, historial).
- Sistema de reservas con usuarios (turnos, cancelaciones, recordatorios).
- CRM chico (contactos, seguimiento, tareas, historial).

### Web-app

- Sistema contable con sitio público (landing institucional + panel contable).
- Tienda con catálogo público y panel (vitrina + admin de productos, pedidos y stock).
- Escuela con web pública y plataforma (información e inscripciones + aulas, pagos y usuarios).
- Clínica con sitio y turnos (institucional + reservas con login y panel médico).
- Inmobiliaria con portal y gestión (propiedades visibles + CRM y agenda de visitas).

## 5. Casos límite

- **El cliente quiere editar textos.** Si son cambios puntuales, sigue siendo web y te pide el cambio a vos. Si edita seguido (precios, fotos, promociones), es web + app chica de edición (un CRUD simple sobre D1), o directamente app.
- **Pago en línea.** Si solo hay un botón de pago que lleva a una pasarela externa y no se guarda nada, puede seguir siendo web. Si hay carrito, estados de pago, historial o facturas, es app (o web-app si hay vidriera pública).
- **Catálogo con carrito.** Sin carrito es web; con carrito, stock, pedidos y pagos es web-app (catálogo público + panel/app de pedidos).
- **Sitio con blog y newsletter.** Mientras el contenido sea estático y el newsletter lo maneja un servicio externo, es web. Si hay suscriptores con login, preferencias o envíos segmentados desde tu sistema, suma una app.
- **"Solo un formulario".** Formulario de contacto que envía un email = web con Worker mínimo, sin base de datos. Formulario que guarda registros, genera estados o dispara un flujo (reclamos, solicitudes, inscripciones) = app.
- **Contenido que cambia por país o campaña.** Si son versiones fijas (una página por país, una landing por campaña), sigue siendo web. Si el contenido se elige por usuario, idioma detectado con preferencias guardadas o pruebas A/B con datos, es app.

## 6. Relación con el plan gratis

La web casi no te cuesta cuota: los assets estáticos son gratis e ilimitados y solo el formulario consume requests. La app sí consume presupuesto: cada request dinámico resta de los 100.000 req/día compartidos por toda la cuenta, así que un pico de un cliente puede afectar a los demás proyectos. Por eso una web entra en casi cualquier presupuesto y una app exige estimar tráfico y seguir el consumo diario en el dashboard.

Detalle de límites en [`./cloudflare-free-tier.md`](./cloudflare-free-tier.md) y reglas de carpetas y nombres en [`./convenciones.md`](./convenciones.md).
