# Cloudflare: plan gratis, límites y para qué sirve cada producto

Este documento guarda la investigación sobre el plan gratis de Cloudflare: qué incluye cada producto, sus límites y para qué sirve. Todos los valores vienen del repositorio oficial de documentación `cloudflare/cloudflare-docs` (rama `production`, carpeta `src/content/docs/`), consultado el 2026-11-30. Los ítems marcados con ⚠️ no quedaron confirmados en esa consulta.

## A. Cómputo y hosting (plan Workers Free, sin tarjeta)

| Producto | Para qué sirve | Límites Free | Caveats |
|---|---|---|---|
| **Workers** | Backend serverless en el edge (APIs, SSR, lógica) | **100.000 req/día** (reset 00:00 UTC), CPU **10 ms/invocación**, 128 MB memoria, 50 subrequests/request, 6 conexiones salientes, Worker de 64 MiB, 100 Workers/cuenta, body hasta 100 MB | Al pasar el tope diario → `Error 1027`. Paid: US$5/mes (10 M req, CPU 30 s) |
| **Workers Static Assets** | Servir HTML/JS/CSS/imágenes desde un Worker | Requests a assets **gratis e ilimitados**; 20.000 archivos por versión; 25 MiB por archivo | Con `run_worker_first` los requests que matcheen consumen cuota de Worker |
| **Pages** | Hosting estático + Functions desde Git | 500 builds/mes, 1 build a la vez, 20.000 archivos/sitio, 100 dominios custom por proyecto, retención de deployments 30 días | Functions cuentan contra la cuota de Workers. Sin límite de bandwidth documentado. Cloudflare hoy posiciona Workers+assets como sucesor (esto es de mi conocimiento, no del fetch) |
| **Workers Builds** | CI/CD para Workers | 3.000 min/mes, 1 build concurrente, timeout 20 min, 2 vCPU/8 GB/20 GB | — |
| **Cron Triggers** | Tareas programadas | 5 por cuenta | — |
| **Workflows** | Procesos multi-paso durables (sleep, reintentos, estado) | Incluido en Free: 10 ms CPU por paso, 1.024 pasos, 100 MB estado/instancia, sleep hasta 1 año | Estado y logs se retienen **3 días** (7 en Paid) |
| **Queues** | Colas async (productor/consumidor) | **1 M operaciones/mes**, 10.000 colas/cuenta, mensaje 128 KB, 100 reintentos | Retención fija **24 h** en Free; mensajes >64 KB cuentan doble |
| **Durable Objects** | Estado consistente, WebSockets, coordinación en tiempo real | 100.000 req/día, 13.000 GB-s/día, 5 M rows leídas/día, 100.000 rows escritas/día, **5 GB** storage, 100 clases/cuenta | Al exceder un tope, la operación **falla** (no se cobra). Reset 00:00 UTC |
| **Hyperdrive** | Pool de conexiones + caché hacia Postgres/MySQL externo | Incluido en Free: 10 bases por cuenta, ~20 conexiones de origen por config | La base de datos en sí la pagás afuera |
| **Browser Run** (ex Browser Rendering) | Navegador headless (scraping, PDFs, screenshots) | **10 min/día** de browser, 3 concurrentes, timeout 60 s, Quick Actions 1 req/10 s, 5 crawl jobs/día | Muy acotado; Paid: 10 h/mes incluidas |

## B. Datos

| Producto | Para qué sirve | Límites Free | Caveats |
|---|---|---|---|
| **KV** | Clave-valor global de lectura rápida (config, caché, sesiones) | 100.000 lecturas/día, **1.000 escrituras/día**, 1 write/s misma clave, 1.000 ops por invocación, 1 GB/cuenta, 1.000 namespaces, valor 25 MiB | Las escrituras son el cuello: no sirve para datos que cambian seguido |
| **D1** | SQLite relacional gestionado | 10 bases, **500 MB por base**, 5 GB/cuenta, 50 queries por invocación de Worker, Time Travel 7 días, 100 columnas/tabla, 2 MB por fila/string | Ya **no hay cuota diaria de filas** en Free; el límite real es storage + las 50 consultas |
| **R2** | Object storage compatible S3 (archivos, imágenes) | 10 GB-mes, 1 M Class A ops/mes, egress **gratis**, 100.000 buckets, 100 dominios custom por bucket | ⚠️ Class B/mes quedó fuera del extracto (histórico: 10 M). ⚠️ Requiere cargar método de pago y activar el plan R2 (de mi conocimiento) |
| **Vectorize** | Vectores para búsqueda semántica / RAG | 100 índices/cuenta, 1536 dimensiones, 20 M vectores/índice, metadata 10 KiB | ⚠️ La cuota de dimensiones incluida en Free existe pero el número no estaba en las páginas extraídas |

## C. Edge, DNS y seguridad (plan Free de zona, para tu web)

| Feature | Para qué sirve | Límites Free | Caveats |
|---|---|---|---|
| **DNS + CDN + DDoS** | Resolver tu dominio, cachear contenido, absorber ataques | DDoS estándar L3-7 **sin medición**; CDN sin cuota de bandwidth documentada | ⚠️ Registros por zona no capturado (histórico: 3.500). ⚠️ Servir video por CDN está restringido por términos sin Stream (de mi conocimiento) |
| **Universal SSL** | HTTPS automático | Gratis para apex + subdominios de primer nivel | — |
| **WAF** | Firewall a nivel de aplicación | **5 custom rules**, 3 response rules, **1 rate limiting rule**, solo "Free Managed Ruleset", leaked credentials detection (1 campo) | Sin regex en custom rules; attack score y payload logging son Business/Enterprise |
| **Rules** | Redirecciones, headers, caché, origen | Page Rules **3**; Transform **10**; Origin **10**; Configuration **10**; Compression **10** | ⚠️ Redirects (URL Forwarding) y Cache Rules: conteo no capturado (histórico: 10 c/u) |
| **Cloudflare Tunnel** | Exponer un servidor local/VPS sin IP pública | Incluido | ⚠️ Sin mención explícita de plan en su índice |
| **Access / Zero Trust Free** | Proteger paneles/admin con login antes de tu app | 50 aplicaciones custom/cuenta, 500 apps, 50 service tokens, 50 IdPs, 500 políticas | ⚠️ Seats: 50 usuarios según página de planes (no capturado). ⚠️ Sesión: histórico 24 h máx en Free |
| **Turnstile** | Alternativa a reCAPTCHA | Gratis: 20 widgets, challenges ilimitados, 10 hostnames/widget, analytics 7 días | — |

## D. Plataforma y extras

| Producto | Para qué sirve | Límites Free | Caveats |
|---|---|---|---|
| **Workers AI** | Inferencia LLM/embeddings en el edge | **10.000 Neurons/día** | Algunos modelos (Kimi K2.x, GLM 5.x…) exigen método de pago |
| **Email Service** (ex Email Routing + Email Workers) | Recibir y enviar email desde Workers | Routing entrante **ilimitado**; sending gratis **solo a direcciones verificadas de tu cuenta** | Cuota diaria dinámica (arranca baja y escala). Paid: 3.000/mes incluidos, luego US$0.35/1.000 |
| **Workers Logs** | Observabilidad de Workers | Retención 7 días, tope 5.000 M logs/día/cuenta | ⚠️ Cuota específica Free no confirmada (Paid incluye 20 M/mes) |
| **Zaraz** | Inyectar analytics de terceros sin scripts del cliente | **1 M eventos/mes** por cuenta | Se deshabilita hasta el próximo ciclo si te pasás |
| **Images** | Optimizar/transformar imágenes | Solo transformaciones: **5.000 únicas/mes** (imágenes en R2 u otro origen) | ⚠️ Almacenar/entregar en Images ya **no** es gratis: US$5/mes + US$1/100 k entregadas. Cambió respecto a lo que circula en la web |
| **Realtime SFU** (ex Calls) | Audio/video WebRTC | Primeros **1.000 GB/mes** de egreso gratis (compartido SFU + TURN) | — |
| **Registrar** | Comprar dominios | No es gratis, pero **sin markup**: pagás lo que cobran registry + ICANN | Requiere usar los nameservers de Cloudflare |

## E. No disponible en Free

- **Containers** → requiere Workers Paid (US$5) + uso (25 GiB-h, 375 vCPU-min, 200 GB-h incluidos).
- **Images** (almacenamiento/entrega) → Images Paid.
- **Stream** → sin free tier: US$5/1.000 min almacenados + US$1/1.000 min entregados.
- **Argo, Load Balancing, Polish, Advanced Rate Limiting, WAF Managed Rules completos, regex en rules** → Pro/Business/add-ons.
- **Pipelines** desapareció como producto top-level (se movió a **Basin**, una plataforma de analítica sobre Iceberg en R2; no indagué porque no aplica a apps básicas).

## Confiabilidad

- Fuente: rama `production` de `cloudflare/cloudflare-docs`, bajo hoy 30-nov-2026. Las páginas no exponen `lastUpdated` en frontmatter, así que no puedo darte fecha de cada número.
- Lo que más cambió respecto a artículos viejos: Images, Email (todo es "Email Service" ahora), Browser Rendering → "Browser Run", Calls → "Realtime", D1 sin cuota de filas, y **Durable Objects / Queues / Workflows sí están en Free**.

## Fuentes

Las rutas están bajo `src/content/docs/` en `cloudflare/cloudflare-docs@production`. La versión renderizada vive en `https://developers.cloudflare.com/<path>` (sin la extensión).

- Workers, Static Assets, Workers Builds, Cron: `workers/platform/limits.mdx`, `workers/platform/pricing.mdx`, `workers/static-assets/billing-and-limitations.mdx`, `workers/ci-cd/builds/limits-and-pricing.mdx`
- Pages: `pages/platform/limits.mdx`
- Workflows: `workflows/reference/limits.mdx`, `workflows/reference/pricing.mdx`
- Queues: `queues/platform/limits.mdx`, `queues/platform/pricing.mdx`
- Durable Objects: `durable-objects/platform/limits.mdx`, `durable-objects/platform/pricing.mdx`, `partials/durable-objects/durable-objects-pricing.mdx` (`src/content/partials/`)
- Hyperdrive: `hyperdrive/platform/limits.mdx`, `hyperdrive/platform/pricing.mdx`
- Browser Run: `browser-run/limits.mdx`, `browser-run/pricing.mdx`
- KV: `kv/platform/limits.mdx`
- D1: `d1/platform/limits.mdx`, `d1/platform/pricing.mdx`
- R2: `r2/platform/limits.mdx`, `r2/pricing.mdx`
- Vectorize: `vectorize/platform/limits.mdx`, `vectorize/platform/pricing.mdx`
- WAF y Rules: `waf/index.mdx`, `waf/custom-rules/index.mdx`, `waf/rate-limiting-rules/index.mdx`, `rules/page-rules/index.mdx`, `rules/transform/index.mdx`, `rules/origin-rules/index.mdx`, `rules/configuration-rules/index.mdx`, `rules/compression-rules/index.mdx`, `rules/url-forwarding/index.mdx`
- DDoS, SSL, Zero Trust, Tunnel: `ddos-protection/index.mdx`, `ssl/index.mdx`, `cloudflare-one/account-limits.mdx`, `cloudflare-one/networks/connectors/cloudflare-tunnel/index.mdx`
- Turnstile, Workers AI, Email, Logs, Zaraz: `turnstile/plans.mdx`, `workers-ai/platform/pricing.mdx`, `email-service/index.mdx`, `email-service/platform/limits.mdx`, `email-service/platform/pricing.mdx`, `workers/observability/logs/workers-logs.mdx`, `zaraz/pricing-info.mdx`
- Images, Stream, Realtime, Registrar, Containers, Basin: `images/pricing.mdx`, `stream/pricing.mdx`, `realtime/sfu/platform/pricing.mdx`, `registrar/about.mdx`, `containers/platform/limits.mdx`, `containers/platform/pricing.mdx`, `basin/index.mdx`
