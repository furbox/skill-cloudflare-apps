// Punto de entrada de la app: crea la app Hono y monta las rutas.
// Lo usa Wrangler como entrypoint del Worker (main = "src/index.js").
// Depende de ./routes.js para registrar las rutas.
import { Hono } from "hono";
import { registerRoutes } from "./routes.js";

const app = new Hono();

registerRoutes(app);

export default app;
