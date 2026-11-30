# When to use a web, an app, or both?

_Last review: 2026-11-30._

The rules in this document apply to projects living in `proyectos/` per [`./convenciones.md`](./convenciones.md).

## 1. The rule in one sentence

**Web** = content that does not change per user and stores no data; **app** = there is login, a database or business logic; **web-app** = a public site and a panel/app that are the same project.

## 2. Decision checklist

Answer yes or no. With a single yes in questions 1 to 6, you need an app (or a web-app if there is also a public site).

1. Does anyone log in (clients, employees, admins)?
2. Is changing data stored (orders, shifts, clients, stock, movements)?
3. Is there an admin panel with creates, updates or deletes?
4. Is there business logic (calculations, states, approvals, balances, due dates)?
5. Is there real time (notifications, chat, self-updating boards)?
6. Are there file uploads consulted later (invoices, photos, receipts)?
7. Does the client edit the site content (texts, prices, photos) instead of asking you for the change?

How to read the result:

- If everything is no → **web**.
- If any yes in 1 to 6 → **app**. If there is also a public site (landing, catalog, institutional) → **web-app**.
- If only 7 is yes → still **web**, but with a small editing app next to it (or an app if editing is frequent). See section 5.

**"Contact form" case:** still **web**. A minimal Worker receives the form and sends the email, no database. If the destination is your or the client's mailbox, Email Service is enough (on Free it only delivers to verified account addresses); if the email goes to arbitrary users, use Resend from the Worker.

## 3. Comparison table

| | Web | App | Web-app |
|---|---|---|---|
| **What it includes** | Static pages and assets, plus a minimal Worker only if there is a contact form | One Worker with backend and front (Hono in JavaScript with JSX, server-rendered HTML, HTMX + Alpine), forms, login with sessions, panel/admin | Both things as one project: public site + panel/app |
| **Cloudflare products it uses** | Workers Static Assets; Workers only for the form; Email Service or Resend for contact | Workers, D1 for relational data, KV only for intensive reads of rarely changing data, R2 for files, Durable Objects for real time, Resend for user emails | The web ones plus the app ones, separated by part (`web/` and `app/`) |
| **What Free quota it consumes** | Static assets free and unlimited; the form Worker consumes from the 100,000 req/day shared per account | Every dynamic request consumes from the 100,000 req/day shared per account; the caps of each used product also count (D1: 10 databases per account; KV: 1,000 writes/day; Durable Objects: 100,000 req/day and 5 GB of storage; R2: 10 GB-month) | The sum of both parts against the same shared caps per account |
| **Estimated maintenance** | Low: updated when content or design changes | Medium-high: users, data and logic to care for, plus daily consumption tracking on the dashboard | Highest: two surfaces to maintain as one project |

## 4. Examples

### Web

- Service landing (plumber, lawyer, course).
- Institutional corporate site of 5 to 10 pages.
- Photographer or studio portfolio.
- Personal or company blog.
- Catalog without cart (product list with prices and WhatsApp button or form).

### App

- Internal accounting system (movements, balances, reports).
- Order panel for a shop (states, deliveries, history).
- Booking system with users (shifts, cancellations, reminders).
- Small CRM (contacts, follow-up, tasks, history).

### Web-app

- Accounting system with public site (institutional landing + accounting panel).
- Shop with public catalog and panel (showcase + product, order and stock admin).
- School with public web and platform (information and enrollment + classrooms, payments and users).
- Clinic with site and shifts (institutional + bookings with login and medical panel).
- Real estate with portal and management (visible properties + CRM and visit agenda).

## 5. Edge cases

- **The client wants to edit texts.** If changes are one-off, it stays web and they ask you for the change. If they edit often (prices, photos, promotions), it is web + small editing app (a simple CRUD over D1), or directly an app.
- **Online payment.** If there is only a pay button leading to an external gateway and nothing is stored, it can stay web. If there is cart, payment states, history or invoices, it is an app (or web-app if there is a public showcase).
- **Catalog with cart.** Without cart it is web; with cart, stock, orders and payments it is web-app (public catalog + order panel/app).
- **Site with blog and newsletter.** While content is static and an external service handles the newsletter, it is web. If there are subscribers with login, preferences or segmented sends from your system, add an app.
- **"Just a form".** Contact form sending an email = web with minimal Worker, no database. Form storing records, generating states or triggering a flow (complaints, requests, enrollments) = app.
- **Content changing per country or campaign.** If they are fixed versions (one page per country, one landing per campaign), it stays web. If content is picked per user, detected language with saved preferences or A/B tests with data, it is an app.

## 6. Relationship with the free plan

The web barely costs quota: static assets are free and unlimited and only the form consumes requests. The app does consume budget: every dynamic request subtracts from the 100,000 req/day shared across the whole account, so a spike from one client can affect the other projects. That is why a web fits almost any budget and an app demands estimating traffic and tracking daily consumption on the dashboard.

Limit details in [`./cloudflare-free-tier.md`](./cloudflare-free-tier.md) and folder and name rules in [`./convenciones.md`](./convenciones.md).
