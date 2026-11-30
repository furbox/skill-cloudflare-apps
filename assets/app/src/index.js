// App entry point: creates the Hono app and mounts the routes.
// Used by Wrangler as the Worker entrypoint (main = "src/index.js").
// Depends on ./routes.js to register the routes.
import { Hono } from "hono";
import { registerRoutes } from "./routes.js";

const app = new Hono();

registerRoutes(app);

export default app;
