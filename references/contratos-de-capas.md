# Contratos de capas (para el agente)

Espejo de `docs/convenciones.md` sección 4: qué puede tocar cada capa y qué está prohibido. Si una capa necesita algo de otra, pasa por la interfaz indicada, no por atajo.

- `src/routes.js` solo mapea URLs a controladores; sin lógica, sin SQL, sin HTML.
- `src/controllers/` orquesta: lee el request, llama modelos/servicios y elige la vista; sin SQL directo, sin HTML inline reutilizable, sin lógica compartida.
- `src/models/` solo D1, siempre filtrado por `tenant_id`; sin `c.req`, sin HTML, sin lógica reutilizable.
- `src/services/` lógica compartida (hash, email, PDFs, cálculos); sin request/response, sin SQL, sin HTML.
- `src/views/` solo presentación con datos ya listos; sin queries, sin `env`, sin lógica.
- `src/middleware/` solo transversal (tenant, auth, admin); sin HTML ni SQL de negocio.
- DRY vía `services/`; layout común en `views/layouts/`; CSS compartido en `styles.css` con vitrina en `public/galeria.html`.

Ejemplo bueno (controlador delgado, 6 líneas):

```js
export async function verPanel(c) {
  const db = c.env.DB, t = c.get("tenantId");
  const users = await Users.listByTenant(db, t);
  const roles = await Roles.listByTenant(db, t);
  return c.html(Panel({ users, roles }));
}
```

Ejemplo malo (SQL sin filtrar y HTML inline, 6 líneas):

```js
export async function verPanel(c) {
  const db = c.env.DB;
  const users = await db.prepare("SELECT * FROM usuarios").all();
  const rows = users.results.map((u) => `<li>${u.email}</li>`).join("");
  return c.html("<h2>Usuarios</h2><ul>" + rows + "</ul>");
}
```
