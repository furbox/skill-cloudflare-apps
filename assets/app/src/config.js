// App configuration: constants and Worker environment reading.
// Used by index.js and controllers to get values like the name.
// Depends on the bindings defined in wrangler.jsonc (DB) and env vars.

/**
 * Bindings available in the Worker environment.
 * @typedef {object} Bindings
 * @property {D1Database} DB - App D1 database.
 * @property {string} [tenant] - Current tenant identifier.
 */

/**
 * Returns the app configuration from the environment.
 * @param {Bindings} env - Worker environment (bindings and variables).
 * @returns {{ appName: string }} App constants.
 */
export function getConfig(env) {
  return {
    appName: env?.APP_NAME ?? "<nombre>",
  };
}
