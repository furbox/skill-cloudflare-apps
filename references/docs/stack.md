# Stack for static sites and apps on Cloudflare (free plan)

Decision document. The cited limits are in [`cloudflare-free-tier.md`](./cloudflare-free-tier.md) (verified on 30-nov-2026 against cloudflare/cloudflare-docs). Items marked with ⚠️ were not confirmed in that consultation.

## 1. Profile and requirements

Target profile: developers building websites for clients, mostly static, with some dynamic applications. Usual tools: PHP, Node.js, HTML, CSS with Tailwind and Bun as local environment. For static sites, plain HTML or Astro; for applications, Hono on the backend with JavaScript on the frontend.

| Need | Frequency | Impact on the stack |
|---|---|---|
| Admin panels with CRUD | Yes | Server-rendered HTML + forms |
| Forms sending email | Yes | See Email Service restriction on Free (section 7) |
| Client-editable sites | Rare | Simple CRUD over D1; no heavy CMS |
| Highly interactive interfaces | Maybe | HTMX + Alpine as base; islands only where needed |
| End-user login | Yes | Own sessions in Hono + D1 |
| Everything in the developer account | Yes | Free quotas are per account: see section 8 |
| Real time | Yes | Durable Objects + WebSockets |
| Files | Not large | R2 |

## 2. Cloudflare rules shaping the architecture

1. **The runtime is `workerd`, not Bun, Node or PHP.** Code runs in V8 isolates with standard Web APIs (`fetch`, `Request`, `Response`). Bun stays as a local tool (`bun install`, `bun test`, scripts) and `wrangler dev` for local runs. PHP would only run in Containers (paid).
2. **Static assets are free and unlimited.** All HTML, compiled JS/CSS and images go as assets; the Worker only serves dynamic routes.
3. **10 ms of CPU per invocation.** Hono fits because it is minimal and does no extra work; heavy SSR frameworks (Next.js) fall outside the budget.
4. **Free plan quotas are per account, not per project.** With everything in one account: 100,000 req/day of Workers shared across all projects, 10 D1 databases, 1,000 KV writes/day, 5 GB of Durable Objects, 100 Workers, 50 custom applications in Access, 50 Zero Trust Free users (⚠️ per the plans page).
5. **Email Sending on Free only delivers to verified account addresses.** See section 7.

## 3. Proposed stack

### Static webs (two levels)

- **Landing / 1 to 5 pages:** HTML + Tailwind (standalone CLI or via Bun) deployed as Worker assets.
- **Sites with repeated layout, blog, i18n or collections:** Astro written in JavaScript, static output, same deploy. The Cloudflare adapter only if some page needs SSR.

### Apps (one Worker per project = backend + front)

- **Backend:** Hono in **JavaScript with JSX**. Wrangler compiles `.jsx` with esbuild; zero types. For `c.env` autocomplete, a `@typedef` in JSDoc for `Bindings` is enough. TypeScript with `"strict": false` is the open door if ever needed; not a requirement.
- **Frontend:** server-rendered HTML with `hono/jsx` + **HTMX** (static asset) for interactivity + **Alpine.js** for client state (dropdowns, modals, toggles). Islands with Preact or Vue via Vite only on the views that demand it.
- **EJS:** works (`ejs.render` in memory, no `fs`), but not recommended: templates as strings, no components; `hono/jsx` and `hono/html` do the same natively and composably.
- **Data:** D1 for everything relational; KV only for intensive reads of rarely changing data (1,000 writes/day is the bottleneck); R2 for files, with signed URLs; Durable Objects for real time.
- **Layout per project:** `/public` (compiled Tailwind, `htmx.min.js`, Alpine) + `src/index.js` (Hono) + `wrangler.jsonc`. Deploy with `wrangler deploy`.
- **Progressive adoption:** start with full-reload pages and forms (Post → Redirect → Get) and add `hx-*` attributes as needed, without rewriting anything.

## 4. HTMX: what it is and why it fits

**What it is.** A small JavaScript library (~14 kB minified), Zero-Clause BSD license, version 2.0.11 (verified 30-nov-2026). It loads as a `<script>` with no build. Instead of writing JavaScript that calls a JSON API and manipulates the DOM, you put `hx-*` attributes on the HTML and **the server responds with HTML**, which HTMX swaps into the page.

Main attributes:

- `hx-get`, `hx-post`, `hx-put`, `hx-patch`, `hx-delete`: the request made and to which URL.
- `hx-trigger`: what fires it (`click`, `submit`, `change`, `keyup changed`, `every 5s`, etc.).
- `hx-target`: which element receives the response.
- `hx-swap`: how it is inserted (`innerHTML`, `outerHTML`, `beforeend`, `none`).
- `hx-vals`, `hx-headers`, `hx-params`: extra or filtered data.
- Official extensions at `htmx.org/extensions/`: `ws` (WebSocket), `sse` (Server-Sent Events), `head-support`, `loading-states`, `response-targets`, `alpine-morph`, `morphdom-swap`, `path-params`, `client-side-templates`, `class-names`, `invalidate`, `multi-swap`.

**Typical flow with Hono.** `GET /clientes` returns the full page. The "Save" button carries `hx-post="/clientes"` and `hx-target="#tabla"`; Hono validates, inserts into D1 and returns the updated table fragment; HTMX swaps it. A delete is `hx-delete="/clientes/42"` with `hx-target="closest tr"` and `hx-swap="delete"`.

**Why it fits this project.** It is the request → HTML model, no SPA or frontend build, the travelling HTML is small and CPU per request stays far from 10 ms. Logic lives on the server.

**When it falls short.** Very rich interfaces (complex drag and drop, canvas editing, grids with thousands of cells). There an island (Preact/Vue) is added for that view, and HTMX keeps handling the rest. Hence the base is HTMX + Alpine and islands are the exception.

### 4.1 Alternatives considered

| Option | How it works | Interactivity | Work | CPU on Free | Verdict |
|---|---|---|---|---|---|
| **A. HTMX + Alpine** | Server returns HTML fragments; `hx-*` attributes | High (partial, no reload) | Low | Minimal | **Chosen** |
| **B. Hotwire Turbo + Stimulus** | HTML over the wire à la Rails: navigation that feels like SPA, Turbo Frames and Turbo Streams | High | Low-medium (more conventions and headers) | Minimal | Valid alternative, more opinionated |
| **C. Classic SSR with full reload** | Only `hono/jsx`; Post → Redirect → Get | Low (reloads on every action) | Lowest | Minimal | Starting shape; HTMX layers on top |
| **D. SPA + API** | Vite + Preact/Vue as assets; Hono answers JSON | Very high | High (two apps, state, routes, auth) | Minimal (assets are free) | Only if almost everything is a rich interface; used as island per view |
| **E. Astro + islands + Hono API** | Content site with interactive widgets | Medium | Medium | Low | For content sites, not for panels |
| **F. SSR meta-frameworks** (SvelteKit, Nuxt, React Router) | Full-stack framework over Workers | High | Medium-high | ⚠️ SSR usually exceeds 10 ms on non-trivial pages | Discarded for Free |

If the JSX syntax does not fit: `hono/html` (template literals) or `eta` (EJS-like syntax, runs on Workers).

## 5. Real time

- **Durable Objects with WebSockets.** The Worker receives the upgrade and delegates it to the Durable Object; HTMX connects with the `ws` extension (`hx-ws`). For one-way notifications, the `sse` extension.
- Free quotas per account: 100,000 req/day (every message counts), 13,000 GB-s/day, 5 GB of storage. Enough for low-volume panels and notifications; size up if real time is massive.

## 6. End-user login

- Sessions with signed cookie (`hono/cookie`, `setSignedCookie`, HMAC from Web Crypto) + `users` and `sessions` tables in D1. Password hashing with Web Crypto PBKDF2 (native; bcrypt and argon2 on Workers require WASM).
- The admin role uses the same mechanism with role `admin`. Cloudflare Access stays for internal access: given the 50 custom applications and 50 Zero Trust Free users limit, it does not scale to give Access to every client.

## 7. Email

- **Forms sending to your own or the client's mailbox:** Email Service on Free is enough, because the destination is a verified account address. Dynamic daily quota.
- **Emails to arbitrary users (registration, password reset):** Free does not allow it. Options: (a) Workers Paid, US$5/month on the account, 3,000 emails/month included then US$0.35/1,000; (b) an external provider with free tier called over HTTP from the Worker (e.g. Resend: 3,000/month and 100/day).

**Decision (2026-11-30): external provider.** Values verified on the pricing pages that day:

| Provider | Free tier | Notes |
|---|---|---|
| **Resend** | 3,000 emails/month, 100/day | Chosen. Simple HTTP API; requires own domain (DKIM) |
| Brevo | Permanent free plan, no card | ⚠️ Daily number not captured (historic: 300/day) |
| MailerSend / Postmark | Have a free plan | ⚠️ Numbers not captured |

The HTTP call is made from the Worker; network waiting does not count as CPU (Workers bills CPU time and duration is free on Free). When moving to Workers Paid (US$5/month), the included 3,000 emails/month replace the external provider.

## 8. Everything in one account: implications and options

- **Static webs:** no problem. Unlimited assets and up to 100 Workers.
- **Dynamic apps:** quotas are shared. A spike from one client can cause `Error 1027` on all of them, and there is a maximum of 10 D1 databases per account.
- Options:
  - **A. Everything in your account.** Valid for statics and for few small apps; separate clients in one database with prefixes only past 10 databases.
  - **B. One account per client** with the developer as admin/member. Each app gets its own free quotas, a spike does not affect the others, and the client pays their domain. Recommended for dynamic apps with clients.
  - **C. Workers Paid on your account** when some app's volume justifies it.
- **Decision: operate only with the developer account.** Consequence: multi-tenant design from day one, with `tenant_id` on every table (at most 10 D1 databases per account), one Worker per client sharing a database (or one shared Worker), and tracking daily request consumption on the dashboard.

## 9. Client-editable sites (rare)

Content in D1 + a Hono/HTMX admin with CRUD. The static site reads a JSON from the Worker at build time, or that specific site renders on the Worker (SSR) with the same routes.

## 10. Decisions

| Decision | Status |
|---|---|
| Language: JavaScript, no TypeScript | Closed |
| Account: only the developer's; will pay when volume demands it | Closed |
| Email to end users: external provider with free tier (Resend) | Closed |
| Frontend: HTMX + Alpine, islands by exception, progressive adoption | Closed |
| Base template for projects: created by the `crear-proyecto-cloudflare` skill following `convenciones.md` | Pending |

## 11. Sources

- Cloudflare limits: [`cloudflare-free-tier.md`](./cloudflare-free-tier.md).
- HTMX: <https://htmx.org/>, <https://htmx.org/extensions/>, <https://htmx.org/extensions/ws/>, <https://htmx.org/extensions/sse/>, <https://github.com/bigskysoftware/htmx> (LICENSE: Zero-Clause BSD; version 2.0.11 verified 30-nov-2026).
- Hono: <https://hono.dev/>.
- Resend: <https://resend.com/pricing> (3,000/month, 100/day; verified 30-nov-2026). Brevo: <https://www.brevo.com/pricing/> (permanent free plan; daily number not captured).
- Frontend options: own evaluation against the `cloudflare-free-tier.md` limits; Hotwire: <https://turbo.hotwired.dev/>.
- Project conventions: [convenciones.md](./convenciones.md) and [cuando-usar-cada-stack.md](./cuando-usar-cada-stack.md).
- Skill: `SKILL.md` (root of this repository).
