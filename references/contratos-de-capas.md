# Layer contracts (for the agent)

Mirror of `docs/convenciones.md` section 4: what each layer may touch and what is forbidden. If a layer needs something from another, go through the stated interface, not a shortcut.

- `src/routes.js` only maps URLs to controllers; no logic, no SQL, no HTML.
- `src/controllers/` orchestrates: reads the request, calls models/services and picks the view; no direct SQL, no reusable inline HTML, no shared logic.
- `src/models/` only D1, always filtered by `tenant_id`; no `c.req`, no HTML, no reusable logic.
- `src/services/` shared logic (hash, email, PDFs, calculations); no request/response, no SQL, no HTML.
- `src/views/` presentation only with ready data; no queries, no `env`, no logic.
- `src/middleware/` only cross-cutting (tenant, auth, admin); no HTML or business SQL.
- DRY via `services/`; shared layout in `views/layouts/`; shared CSS in `styles.css` showcased in `public/galeria.html`.

Good example (thin controller, 6 lines):

```js
// The controller asks the model for data and the service for sending.
const user = await usuariosModel.porEmail(db, tenantId, email);
await emailService.enviarBienvenida(user.email);
return c.html(VistaOk({ user }));
```

Bad example (unfiltered SQL and inline HTML, 6 lines):

```js
// DON'T: SQL lives in the model, not in the controller.
const user = await db.prepare("SELECT * FROM usuarios WHERE email = ?").bind(email).first();
```

Flow rule: request → middleware → route → controller → model/service → view → HTML response; layers only talk to their neighbors under these contracts.
