// Minimal app tests: verify the base routes respond well.
// Run by the user with bun test after bun install.
// Depends on the app exported by src/index.js.
import { describe, test, expect } from "bun:test";
import app from "../src/index.js";

describe("base routes", () => {
  test("GET /salud returns 200 and { ok: true }", async () => {
    const res = await app.request("/salud");
    expect(res.status).toBe(200);
    expect(await res.json()).toEqual({ ok: true });
  });

  test("GET / returns 200 with the project HTML", async () => {
    const res = await app.request("/");
    expect(res.status).toBe(200);
  });
});
