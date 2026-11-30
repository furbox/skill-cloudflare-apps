// Mapa de rutas de la app: asocia cada URL con su respuesta o controlador.
// Lo usa src/index.js al arrancar para registrar las rutas en Hono.
// Las rutas reales viven en controllers/; aquí solo queda el mapa mínimo inicial.
export function registerRoutes(app) {
  app.get("/", (c) => {
    return c.html("<h1>Proyecto <nombre></h1>");
  });

  app.get("/salud", (c) => {
    return c.json({ ok: true });
  });
}
