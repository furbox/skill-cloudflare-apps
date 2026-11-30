// Pruebas mínimas de la app: verifican que las rutas base responden bien.
// Las ejecuta el usuario con bun test después de bun install.
// Depende de la app exportada por src/index.js.
import { describe, test, expect } from "bun:test";
import app from "../src/index.js";

describe("rutas base", () => {
  test("GET /salud devuelve 200 y { ok: true }", async () => {
    const res = await app.request("/salud");
    expect(res.status).toBe(200);
    expect(await res.json()).toEqual({ ok: true });
  });

  test("GET / devuelve 200 con el HTML del proyecto", async () => {
    const res = await app.request("/");
    expect(res.status).toBe(200);
  });
});
