# Cloudflare: free plan, limits and what each product is for

This document stores the research on the Cloudflare free plan: what each product includes, its limits and what it is for. All values come from the official `cloudflare/cloudflare-docs` repository (`production` branch, `src/content/docs/` folder), consulted on 2026-11-30. Items marked with ⚠️ were not confirmed in that consultation.

## A. Compute and hosting (Workers Free plan, no card)

| Product | What it is for | Free limits | Caveats |
|---|---|---|---|
| **Workers** | Serverless backend at the edge (APIs, SSR, logic) | **100,000 req/day** (reset 00:00 UTC), **10 ms/invocation** CPU, 128 MB memory, 50 subrequests/request, 6 outgoing connections, 64 MiB Worker, 100 Workers/account, body up to 100 MB | Past the daily cap → `Error 1027`. Paid: US$5/month (10 M req, 30 s CPU) |
| **Workers Static Assets** | Serving HTML/JS/CSS/images from a Worker | Asset requests **free and unlimited**; 20,000 files per version; 25 MiB per file | With `run_worker_first`, matching requests consume Worker quota |
| **Pages** | Static hosting + Functions from Git | 500 builds/month, 1 build at a time, 20,000 files/site, 100 custom domains per project, 30-day deployment retention | Functions count against the Workers quota. No documented bandwidth limit. Cloudflare today positions Workers+assets as the successor (from my own knowledge, not the fetch) |
| **Workers Builds** | CI/CD for Workers | 3,000 min/month, 1 concurrent build, 20 min timeout, 2 vCPU/8 GB/20 GB | — |
| **Cron Triggers** | Scheduled tasks | 5 per account | — |
| **Workflows** | Durable multi-step processes (sleep, retries, state) | Included in Free: 10 ms CPU per step, 1,024 steps, 100 MB state/instance, sleep up to 1 year | State and logs kept **3 days** (7 in Paid) |
| **Queues** | Async queues (producer/consumer) | **1 M operations/month**, 10,000 queues/account, 128 KB message, 100 retries | Fixed **24 h** retention in Free; messages over 64 KB count double |
| **Durable Objects** | Consistent state, WebSockets, real-time coordination | 100,000 req/day, 13,000 GB-s/day, 5 M rows read/day, 100,000 rows written/day, **5 GB** storage, 100 classes/account | Past a cap, the operation **fails** (not billed). Reset 00:00 UTC |
| **Hyperdrive** | Connection pool + cache toward external Postgres/MySQL | Included in Free: 10 databases per account, ~20 origin connections per config | The database itself is paid outside |
| **Browser Run** (ex Browser Rendering) | Headless browser (scraping, PDFs, screenshots) | **10 min/day** of browser, 3 concurrent, 60 s timeout, Quick Actions 1 req/10 s, 5 crawl jobs/day | Very limited; Paid: 10 h/month included |

## B. Data

| Product | What it is for | Free limits | Caveats |
|---|---|---|---|
| **KV** | Global key-value for fast reads (config, cache, sessions) | 100,000 reads/day, **1,000 writes/day**, 1 write/s same key, 1,000 ops per invocation, 1 GB/account, 1,000 namespaces, 25 MiB value | Writes are the bottleneck: not for frequently changing data |
| **D1** | Managed relational SQLite | 10 databases, **500 MB per database**, 5 GB/account, 50 queries per Worker invocation, 7-day Time Travel, 100 columns/table, 2 MB per row/string | **No more daily row quota** in Free; the real limit is storage + the 50 queries |
| **R2** | S3-compatible object storage (files, images) | 10 GB-month, 1 M Class A ops/month, **free** egress, 100,000 buckets, 100 custom domains per bucket | ⚠️ Class B/month was missing from the extract (historic: 10 M). ⚠️ Requires loading a payment method and activating the R2 plan (from my own knowledge) |
| **Vectorize** | Vectors for semantic search / RAG | 100 indexes/account, 1536 dimensions, 20 M vectors/index, 10 KiB metadata | ⚠️ The Free-included dimension quota exists but the number was not in the extracted pages |

## C. Edge, DNS and security (Free zone plan, for your web)

| Feature | What it is for | Free limits | Caveats |
|---|---|---|---|
| **DNS + CDN + DDoS** | Resolving your domain, caching content, absorbing attacks | Standard L3-7 DDoS **unmetered**; CDN with no documented bandwidth quota | ⚠️ Records per zone not captured (historic: 3,500). ⚠️ Serving video over CDN is restricted by terms without Stream (from my own knowledge) |
| **Universal SSL** | Automatic HTTPS | Free for apex + first-level subdomains | — |
| **WAF** | Application-layer firewall | **5 custom rules**, 3 response rules, **1 rate limiting rule**, only "Free Managed Ruleset", leaked credentials detection (1 field) | No regex in custom rules; attack score and payload logging are Business/Enterprise |
| **Rules** | Redirects, headers, cache, origin | Page Rules **3**; Transform **10**; Origin **10**; Configuration **10**; Compression **10** | ⚠️ Redirects (URL Forwarding) and Cache Rules: count not captured (historic: 10 each) |
| **Cloudflare Tunnel** | Exposing a local server/VPS with no public IP | Included | ⚠️ No explicit plan mention in its index |
| **Access / Zero Trust Free** | Protecting panels/admin with login before your app | 50 custom applications/account, 500 apps, 50 service tokens, 50 IdPs, 500 policies | ⚠️ Seats: 50 users per plans page (not captured). ⚠️ Session: historic 24 h max in Free |
| **Turnstile** | reCAPTCHA alternative | Free: 20 widgets, unlimited challenges, 10 hostnames/widget, 7-day analytics | — |

## D. Platform and extras

| Product | What it is for | Free limits | Caveats |
|---|---|---|---|
| **Workers AI** | LLM/embeddings inference at the edge | **10,000 Neurons/day** | Some models (Kimi K2.x, GLM 5.x…) require a payment method |
| **Email Service** (ex Email Routing + Email Workers) | Receiving and sending email from Workers | Incoming routing **unlimited**; free sending **only to verified addresses of your account** | Dynamic daily quota (starts low, scales up). Paid: 3,000/month included, then US$0.35/1,000 |
| **Workers Logs** | Worker observability | 7-day retention, 5,000 M logs/day/account cap | ⚠️ Specific Free quota unconfirmed (Paid includes 20 M/month) |
| **Zaraz** | Injecting third-party analytics without client scripts | **1 M events/month** per account | Disabled until the next cycle if exceeded |
| **Images** | Optimizing/transforming images | Only transforms: **5,000 unique/month** (images in R2 or other origin) | ⚠️ Storing/delivering in Images is **no longer** free: US$5/month + US$1/100 k delivered. Changed from what circulates on the web |
| **Realtime SFU** (ex Calls) | Audio/video WebRTC | First **1,000 GB/month** of free egress (shared SFU + TURN) | — |
| **Registrar** | Buying domains | Not free, but **no markup**: you pay what registry + ICANN charge | Requires using Cloudflare nameservers |

## E. Not available in Free

- **Containers** → requires Workers Paid (US$5) + usage (25 GiB-h, 375 vCPU-min, 200 GB-h included).
- **Images** (storage/delivery) → Images Paid.
- **Stream** → no free tier: US$5/1,000 min stored + US$1/1,000 min delivered.
- **Argo, Load Balancing, Polish, Advanced Rate Limiting, full WAF Managed Rules, regex in rules** → Pro/Business/add-ons.
- **Pipelines** disappeared as a top-level product (moved to **Basin**, an analytics platform over Iceberg on R2; not researched as it does not apply to basic apps).

## Reliability

- Source: `production` branch of `cloudflare/cloudflare-docs`, fetched today 2026-11-30. Pages do not expose `lastUpdated` in frontmatter, so I cannot date each number.
- What changed most vs old articles: Images, Email (everything is "Email Service" now), Browser Rendering → "Browser Run", Calls → "Realtime", D1 without row quota, and **Durable Objects / Queues / Workflows are in Free**.

## Sources

Paths live under `src/content/docs/` in `cloudflare/cloudflare-docs@production`. The rendered version lives at `https://developers.cloudflare.com/<path>` (without the extension).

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
- WAF and Rules: `waf/index.mdx`, `waf/custom-rules/index.mdx`, `waf/rate-limiting-rules/index.mdx`, `rules/page-rules/index.mdx`, `rules/transform/index.mdx`, `rules/origin-rules/index.mdx`, `rules/configuration-rules/index.mdx`, `rules/compression-rules/index.mdx`, `rules/url-forwarding/index.mdx`
- DDoS, SSL, Zero Trust, Tunnel: `ddos-protection/index.mdx`, `ssl/index.mdx`, `cloudflare-one/account-limits.mdx`, `cloudflare-one/networks/connectors/cloudflare-tunnel/index.mdx`
- Turnstile, Workers AI, Email, Logs, Zaraz: `turnstile/plans.mdx`, `workers-ai/platform/pricing.mdx`, `email-service/index.mdx`, `email-service/platform/limits.mdx`, `email-service/platform/pricing.mdx`, `workers/observability/logs/workers-logs.mdx`, `zaraz/pricing-info.mdx`
- Images, Stream, Realtime, Registrar, Containers, Basin: `images/pricing.mdx`, `stream/pricing.mdx`, `realtime/sfu/platform/pricing.mdx`, `registrar/about.mdx`, `containers/platform/limits.mdx`, `containers/platform/pricing.mdx`, `basin/index.mdx`
