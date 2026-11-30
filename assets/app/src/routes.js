// App route map: associates each URL with its response or controller.
// Used by src/index.js at startup to register the routes in Hono.
// Real routes live in controllers/; only the minimal initial map stays here.
export function registerRoutes(app) {
  app.get("/", (c) => {
    return c.html("<h1>Project <nombre></h1>");
  });

  app.get("/salud", (c) => {
    return c.json({ ok: true });
  });
}
